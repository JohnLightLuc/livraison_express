<?php

namespace App\Services\Payments;

use App\Contracts\PaymentGateway;
use App\Enums\PaymentMethod;
use App\Enums\PaymentStatus;
use App\Exceptions\DomainException;
use App\Jobs\CheckPayment;
use App\Models\Payment;
use App\Models\User;
use App\Services\DriverCredit;
use App\Services\Push\AccountNotifier;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use RuntimeException;
use Throwable;

/** Recharges payées en ligne (docs/REGLES.md, section 3.1). */
class Payments
{
    /** Le téléphone relit l'état toutes les quelques secondes : le prestataire est interrogé moins souvent. */
    private const CHECK_EVERY_S = 10;

    public function __construct(private DriverCredit $credit, private AccountNotifier $notifier) {}

    /** Vrai seulement si le prestataire configuré est utilisable (pilote connu et configuration complète). */
    public static function available(): bool
    {
        try {
            self::gateway((string) config('express.payments.driver'));

            return true;
        } catch (Throwable) {
            return false;
        }
    }

    /**
     * Prestataire désigné par son nom. Un paiement en attente est toujours vérifié auprès du
     * prestataire qui l'a créé, même si le pilote configuré a changé depuis.
     */
    public static function gateway(string $name): PaymentGateway
    {
        return match ($name) {
            JekoGateway::NAME => JekoGateway::fromConfig((array) config('express.payments.jeko')),
            SimulatorGateway::NAME => app()->isProduction()
                ? throw new RuntimeException('Le simulateur de paiement est interdit en production')
                : new SimulatorGateway,
            default => throw new RuntimeException("Pilote de paiement inconnu : {$name}"),
        };
    }

    /** @return array{Payment, string} Le paiement et l'adresse de la page où payer */
    public function start(User $driver, int $amount, PaymentMethod $method): array
    {
        try {
            $gateway = self::gateway((string) config('express.payments.driver'));
        } catch (Throwable $e) {
            Log::error('Paiement mobile mal configuré', ['error' => $e->getMessage()]);

            throw $this->unavailable();
        }

        $payment = new Payment(['amount' => $amount, 'method' => $method, 'provider' => $gateway->name(), 'status' => PaymentStatus::Pending]);
        $payment->driver()->associate($driver)->save();

        try {
            $checkout = $gateway->checkout($payment);
        } catch (Throwable $e) {
            // Ni l'adresse ni la réponse complète : le journal ne doit rien contenir de confidentiel.
            Log::error('Paiement impossible à créer', ['payment' => $payment->id, 'error' => $e->getMessage()]);
            $payment->update(['status' => PaymentStatus::Failed]);

            throw $this->unavailable();
        }

        $payment->update(['provider_id' => $checkout->providerId]);
        if ($checkout->providerId !== null) {
            CheckPayment::later($payment);
        }

        return [$payment, $checkout->url];
    }

    /** Demande l'état au prestataire : il ne prévient pas des échecs, et son message de succès peut se perdre. */
    public function refresh(Payment $payment): Payment
    {
        if ($payment->status !== PaymentStatus::Pending || $payment->provider_id === null
            || ! Cache::add("payment-check:{$payment->id}", true, self::CHECK_EVERY_S)) {
            return $payment;
        }

        try {
            return $this->settle($payment, self::gateway($payment->provider)->status($payment));
        } catch (Throwable $e) {
            Log::warning('État du paiement inconnu', ['payment' => $payment->id, 'error' => $e->getMessage()]);

            return $payment;
        }
    }

    /**
     * Enregistre le résultat et ajoute le crédit, une seule fois.
     * Un paiement réussi le reste. Un paiement échoué peut encore réussir : l'argent reçu doit être crédité.
     */
    public function settle(Payment $payment, PaymentStatus $status): Payment
    {
        return DB::transaction(function () use ($payment, $status) {
            $payment = Payment::whereKey($payment->id)->lockForUpdate()->sole();
            if ($status === PaymentStatus::Pending || $payment->status === PaymentStatus::Succeeded) {
                return $payment;
            }

            $failedNow = $status === PaymentStatus::Failed && $payment->status === PaymentStatus::Pending;
            $payment->update(['status' => $status]);
            if ($status === PaymentStatus::Succeeded) {
                $this->credit->recharge($payment->driver, $payment->amount, reference: $payment->id);
            } elseif ($failedNow) {
                $this->notifier->rechargeFailed($payment->driver, $payment->amount);
            }

            return $payment;
        });
    }

    private function unavailable(): DomainException
    {
        return new DomainException('payment_unavailable', 'Le paiement mobile est indisponible pour le moment. Essayez un autre moyen ou appelez Express.', 503);
    }
}
