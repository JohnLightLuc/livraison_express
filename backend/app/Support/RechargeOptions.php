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
            'deposit_numbers' => self::depositNumbers(),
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

    /** @return list<array{label: string, number: string}> */
    private static function depositNumbers(): array
    {
        return collect(explode(',', (string) config('express.deposit_numbers')))
            ->map(fn (string $entry) => array_map(trim(...), explode(':', $entry, 2)))
            ->filter(fn (array $entry) => count($entry) === 2 && $entry[0] !== '' && $entry[1] !== '')
            ->map(fn (array $entry) => ['label' => $entry[0], 'number' => $entry[1]])
            ->values()->all();
    }
}
