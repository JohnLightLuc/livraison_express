<?php

namespace App\Enums;

enum Vehicle: string
{
    case Motorcycle = 'motorcycle';
    case Tricycle = 'tricycle';
    case Car = 'car';

    public function label(): string
    {
        return match ($this) {
            self::Motorcycle => 'Moto',
            self::Tricycle => 'Tricycle',
            self::Car => 'Voiture',
        };
    }
}
