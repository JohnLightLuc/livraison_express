<?php

namespace App\Enums;

enum BlockReason: string
{
    case DocumentsExpired = 'documents_expired';
    case Behaviour = 'behaviour';
    case Fraud = 'fraud';
    case NonPayment = 'non_payment';
    case Other = 'other';

    public function label(): string
    {
        return match ($this) {
            self::DocumentsExpired => 'Documents expirés',
            self::Behaviour => 'Comportement',
            self::Fraud => 'Fraude suspectée',
            self::NonPayment => 'Non-paiement',
            self::Other => 'Autre',
        };
    }
}
