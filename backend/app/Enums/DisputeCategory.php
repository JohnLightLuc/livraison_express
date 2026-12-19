<?php

namespace App\Enums;

enum DisputeCategory: string
{
    case NotReceived = 'not_received';
    case Damaged = 'damaged';
    case ExtraCharge = 'extra_charge';
    case Unpaid = 'unpaid';
    case Other = 'other';

    public function label(): string
    {
        return match ($this) {
            self::NotReceived => 'Colis non reçu',
            self::Damaged => 'Colis abîmé',
            self::ExtraCharge => 'Supplément demandé',
            self::Unpaid => 'Espèces non remises',
            self::Other => 'Autre problème',
        };
    }
}
