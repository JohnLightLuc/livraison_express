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
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Throwable;

/** Recharges payées en ligne (docs/REGLES.md, section 3.1). */
class Payments
{
    /** Le téléphone relit l'état toutes les quelques secondes : le prestataire est interrogé moins souvent. */
    private const CHECK_EVERY_S = 10;

    public function __construct(private DriverCredit $credit) {}

    public static function available(): bool
    {
        return match (config('express.payments.driver')) {
            JekoGateway::NAME => true,
            SimulatorGateway::NAME => ! app()->isProduction(),
            default => false,
        };
    }

    /** @return array{Payment, string} Le paiement et l'adresse de la page où payer */
    public function start(User $driver, int $amount, PaymentMethod $method): array
    {
        if (! self::available()) {
            throw $this->unavailable();
        }

        $gateway = app(PaymentGateway::class);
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
            return $this->settle($payment, app(PaymentGateway::class)->status($payment));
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

            $payment->update(['status' => $status]);
            if ($status === PaymentStatus::Succeeded) {
                $this->credit->recharge($payment->driver, $payment->amount, reference: $payment->id);
            }

            return $payment;
        });
    }

    private function unavailable(): DomainException
    {
        return new DomainException('payment_unavailable', 'Le paiement mobile est indisponible pour le moment. Essayez un autre moyen ou appelez Express.', 503);
    }
}
