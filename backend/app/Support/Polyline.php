<?php

namespace App\Support;

/** Format « encoded polyline » de Google, lu par les applications pour dessiner un trajet. */
final class Polyline
{
    public static function encode(Coordinates ...$points): string
    {
        $encoded = '';
        $previous = [0, 0];

        foreach ($points as $point) {
            $current = [(int) round($point->lat * 1e5), (int) round($point->lng * 1e5)];
            $encoded .= self::encodeNumber($current[0] - $previous[0]).self::encodeNumber($current[1] - $previous[1]);
            $previous = $current;
        }

        return $encoded;
    }

    private static function encodeNumber(int $number): string
    {
        $number = $number < 0 ? ~($number << 1) : $number << 1;
        $encoded = '';

        while ($number >= 32) {
            $encoded .= chr((32 | ($number & 31)) + 63);
            $number >>= 5;
        }

        return $encoded.chr($number + 63);
    }
}
