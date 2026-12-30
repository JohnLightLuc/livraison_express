<?php

namespace App\Support;

use App\Enums\PaymentMethod;
use App\Services\Payments\Payments;

/** Moyens de recharger le crédit, affichés par l'application livreur. */
final class RechargeOptions
{
    /** @return array{deposit_numbers: list<array{label: string, number: string}>, online: array<string, mixed>|null} */
    public static function describe(): array
    {
        return [
            'deposit_numbers' => Contacts::depositNumbers(),
            'online' => Payments::available() ? [
                'min' => config('express.payments.min'),
                'max' => config('express.payments.max'),
                'methods' => array_map(fn (PaymentMethod $method) => [
                    'value' => $method->value,
                    'label' => $method->label(),
                ], PaymentMethod::cases()),
            ] : null,
        ];
    }
}
