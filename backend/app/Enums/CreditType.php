<?php

namespace App\Enums;

enum CreditType: string
{
    case Recharge = 'recharge';
    case Bonus = 'bonus';
    /** Frais Express d'une course, montant négatif. */
    case Fee = 'fee';

    public function label(): string
    {
        return match ($this) {
            self::Recharge => 'Recharge',
            self::Bonus => 'Bonus de recharge',
            self::Fee => 'Frais de course',
        };
    }
}
