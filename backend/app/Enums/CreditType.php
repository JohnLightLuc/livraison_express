<?php

namespace App\Enums;

enum CreditType: string
{
    case Recharge = 'recharge';
    case Bonus = 'bonus';
    /** Frais Express d'une course, montant négatif. */
    case Fee = 'fee';
}
