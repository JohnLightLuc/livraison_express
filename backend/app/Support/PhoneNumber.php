<?php

namespace App\Support;

class PhoneNumber
{
    /** Convertit un mobile ivoirien (01, 05, 07) au format +225XXXXXXXXXX, ou null s'il est invalide. */
    public static function normalize(string $input): ?string
    {
        $digits = preg_replace('/[\s.\-()]/', '', $input);

        return preg_match('/^(?:\+225|00225|225)?(0[157]\d{8})$/D', $digits, $matches)
            ? '+225'.$matches[1]
            : null;
    }
}
