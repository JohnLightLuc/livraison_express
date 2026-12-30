<?php

namespace App\Enums;

/** Moyens de paiement mobile. Les valeurs sont celles attendues par Jeko. */
enum PaymentMethod: string
{
    case Wave = 'wave';
    case Orange = 'orange';
    case Mtn = 'mtn';
    case Moov = 'moov';
    case Djamo = 'djamo';

    public function label(): string
    {
        return match ($this) {
            self::Wave => 'Wave',
            self::Orange => 'Orange Money',
            self::Mtn => 'MTN MoMo',
            self::Moov => 'Moov Money',
            self::Djamo => 'Djamo',
        };
    }
}
