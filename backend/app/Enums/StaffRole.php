<?php

namespace App\Enums;

enum StaffRole: string
{
    case Admin = 'admin';
    case Operations = 'operations';
    case Support = 'support';
    case Finance = 'finance';

    public function label(): string
    {
        return match ($this) {
            self::Admin => 'Administrateur',
            self::Operations => 'Opérations',
            self::Support => 'Support',
            self::Finance => 'Finance',
        };
    }
}
