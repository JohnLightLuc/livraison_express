<?php

namespace App\Support;

use App\Services\Settings;

/** Coordonnées d'Express, réglées dans le back-office (menu Contacts). */
final class Contacts
{
    public const SUPPORT = ['phone', 'whatsapp', 'email', 'hours', 'agency'];

    /** @return array{phone: ?string, whatsapp: ?string, email: ?string, hours: ?string, agency: ?string} Vide → null */
    public static function support(): array
    {
        $settings = app(Settings::class);

        return array_combine(self::SUPPORT, array_map(
            fn (string $key) => trim((string) $settings->get("contact.{$key}")) ?: null,
            self::SUPPORT,
        ));
    }

    /** @return list<array{label: string, number: string}> Numéros Mobile Money pour une recharge par dépôt */
    public static function depositNumbers(): array
    {
        return collect(explode(',', (string) app(Settings::class)->get('contact.deposit_numbers')))
            ->map(fn (string $entry) => array_map(trim(...), explode(':', $entry, 2)))
            ->filter(fn (array $entry) => count($entry) === 2 && $entry[0] !== '' && $entry[1] !== '')
            ->map(fn (array $entry) => ['label' => $entry[0], 'number' => $entry[1]])
            ->values()->all();
    }
}
