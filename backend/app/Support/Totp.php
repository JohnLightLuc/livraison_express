<?php

namespace App\Support;

/** Codes à 6 chiffres des applications d'authentification (RFC 6238 : SHA-1, 30 secondes). */
final class Totp
{
    private const ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

    private const PERIOD = 30;

    /** Clé de 160 bits, en base 32. */
    public static function newSecret(): string
    {
        $secret = '';
        for ($i = 0; $i < 32; $i++) {
            $secret .= self::ALPHABET[random_int(0, 31)];
        }

        return $secret;
    }

    public static function code(string $secret, int $step): string
    {
        $hash = hash_hmac('sha1', pack('J', $step), self::decode($secret), true);
        $offset = ord($hash[19]) & 0x0F;
        $number = unpack('N', substr($hash, $offset, 4))[1] & 0x7FFFFFFF;

        return str_pad((string) ($number % 1_000_000), 6, '0', STR_PAD_LEFT);
    }

    /** Période du code s'il est juste, avec 30 secondes de tolérance. Le conserver empêche de réutiliser le code. */
    public static function matchingStep(string $secret, string $code, int $time): ?int
    {
        $current = intdiv($time, self::PERIOD);

        foreach ([$current, $current - 1, $current + 1] as $step) {
            if (hash_equals(self::code($secret, $step), $code)) {
                return $step;
            }
        }

        return null;
    }

    /** Contenu du QR code à scanner. */
    public static function url(string $secret, string $account): string
    {
        return 'otpauth://totp/'.rawurlencode("Express:{$account}").'?'.http_build_query(['secret' => $secret, 'issuer' => 'Express']);
    }

    private static function decode(string $secret): string
    {
        $bits = '';
        foreach (str_split($secret) as $character) {
            $bits .= str_pad(decbin(strpos(self::ALPHABET, $character)), 5, '0', STR_PAD_LEFT);
        }

        return implode('', array_map(
            fn (string $byte) => chr(bindec($byte)),
            array_filter(str_split($bits, 8), fn (string $byte) => strlen($byte) === 8),
        ));
    }
}
