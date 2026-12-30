<?php

namespace App\Services\Payments;

use App\Contracts\PaymentGateway;
use App\Enums\PaymentStatus;
use App\Models\Payment;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Support\Facades\Http;
use RuntimeException;

/** Paiement mobile par Jeko (https://api.jeko.africa). Il n'existe pas de bac à sable : tout appel est réel. */
class JekoGateway implements PaymentGateway
{
    public const NAME = 'jeko';

    private const URL = 'https://api.jeko.africa/partner_api';

    public function __construct(private string $key, private string $keyId, private string $storeId) {}

    /** @param array<string, string|null> $config */
    public static function fromConfig(array $config): self
    {
        foreach (['api_key', 'api_key_id', 'store_id', 'webhook_secret'] as $name) {
            if (blank($config[$name] ?? null)) {
                throw new RuntimeException('JEKO_'.strtoupper($name).' est vide');
            }
        }

        return new self($config['api_key'], $config['api_key_id'], $config['store_id']);
    }

    public function name(): string
    {
        return self::NAME;
    }

    public function checkout(Payment $payment): Checkout
    {
        $page = PaymentPage::url($payment);
        $response = $this->http()->post(self::URL.'/payment_requests', [
            'storeId' => $this->storeId,
            'amountCents' => self::cents($payment),
            'currency' => 'XOF',
            'reference' => $payment->id,
            'paymentDetails' => [
                'type' => 'redirect',
                'data' => ['paymentMethod' => $payment->method->value, 'successUrl' => $page, 'errorUrl' => $page],
            ],
        ])->throw();

        return new Checkout(
            $response->json('redirectUrl') ?? throw new RuntimeException('Jeko n\'a pas renvoyé de page de paiement'),
            $response->json('id'),
        );
    }

    public function status(Payment $payment): PaymentStatus
    {
        $request = $this->http()->get(self::URL."/payment_requests/{$payment->provider_id}")->throw()->json();

        return match ($request['status'] ?? null) {
            'success' => self::matches($payment, $request['transaction']['amount'] ?? null)
                ? PaymentStatus::Succeeded
                : throw new RuntimeException("Montant Jeko différent pour le paiement {$payment->id}"),
            'error' => PaymentStatus::Failed,
            default => PaymentStatus::Pending,
        };
    }

    /** @param array{amount?: int, currency?: string}|null $money */
    public static function matches(Payment $payment, ?array $money): bool
    {
        return ($money['amount'] ?? null) === self::cents($payment) && ($money['currency'] ?? null) === 'XOF';
    }

    /** Jeko compte en centimes, même en francs CFA. */
    private static function cents(Payment $payment): int
    {
        return $payment->amount * 100;
    }

    private function http(): PendingRequest
    {
        return Http::withHeaders(['X-API-KEY' => $this->key, 'X-API-KEY-ID' => $this->keyId])
            ->acceptJson()->connectTimeout(3)->timeout(10);
    }
}
