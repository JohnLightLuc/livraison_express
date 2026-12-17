<?php

namespace App\Enums;

enum DisputeParty: string
{
    case Client = 'client';
    case Driver = 'driver';
    case Recipient = 'recipient';

    public function label(): string
    {
        return match ($this) {
            self::Client => 'Client',
            self::Driver => 'Livreur',
            self::Recipient => 'Destinataire',
        };
    }
}
