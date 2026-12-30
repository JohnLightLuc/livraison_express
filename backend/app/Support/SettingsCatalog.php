<?php

namespace App\Support;

use App\Enums\Vehicle;

/** Paramètres modifiables dans le back-office : noms, unités et limites (docs/REGLES.md, section 11). */
class SettingsCatalog
{
    /** Groupe réservé aux membres qui gèrent la sécurité. */
    public const SECURITY = 'security';

    /** Groupe affiché dans le menu Contacts, et non avec les tarifs. */
    public const CONTACTS = 'contacts';

    private const MAX_CONTACT = 100;

    private const MAX_DEPOSITS = 500;

    private const PHONE = '/^\+?[0-9][0-9 ]{7,19}$/';

    private const MAX_LABEL = 50;

    /** @return array<string, array{label: string, settings: array<string, array{label: string, unit?: string, min?: int, max?: int, help?: string, format?: string}>}> */
    public static function groups(): array
    {
        $pct = fn (string $label, int $min, int $max, ?string $help = null) => ['label' => $label, 'unit' => '%', 'min' => $min, 'max' => $max, 'help' => $help];
        $money = fn (string $label, int $max, int $min = 0) => ['label' => $label, 'unit' => 'F', 'min' => $min, 'max' => $max];
        $hour = fn (string $label) => ['label' => $label, 'unit' => 'h', 'min' => 0, 'max' => 23];
        $number = fn (string $label, ?string $unit, int $min, int $max, ?string $help = null) => ['label' => $label, 'unit' => $unit, 'min' => $min, 'max' => $max, 'help' => $help];

        $groups = [
            'base' => ['label' => 'Prix de base', 'settings' => [
                'base_fare' => $money('Prix de base', 10000),
                'per_km' => $money('Prix au km', 5000),
                'per_min' => $money('Prix à la minute', 1000),
                'min_fare' => $money('Prix minimum d\'une course', 10000),
                'rounding_step' => $money('Pas de prix (arrondi)', 500, 5),
                'quote_ttl_min' => $number('Durée d\'un devis', 'min', 1, 60),
                'fallback_speed_kmh' => $number('Vitesse estimée sans carte', 'km/h', 5, 80, 'Utilisée quand le service de carte ne répond pas.'),
            ]],
            'surge' => ['label' => 'Hausses', 'settings' => [
                'surge_cap' => $pct('Hausse maximale', 0, 200),
                'weight_rush' => $pct('Heure de pointe', 0, 100),
                'weight_night' => $pct('Nuit', 0, 100),
                'weight_traffic' => $pct('Trafic', 0, 100, 'La durée facturée tient déjà compte du trafic.'),
                'weight_demand' => $pct('Forte demande', 0, 100, 'Sans effet pour le moment : la demande n\'est pas encore mesurée.'),
                'weight_weather' => $pct('Météo', 0, 100, 'Sans effet pour le moment : aucun service météo n\'est branché.'),
                'demand_min_requests' => $number('Demandes minimum pour la hausse', null, 1, 100),
            ]],
            'hours' => ['label' => 'Plages horaires', 'settings' => [
                'rush_morning_start' => $hour('Pointe du matin, début'),
                'rush_morning_end' => $hour('Pointe du matin, fin'),
                'rush_evening_start' => $hour('Pointe du soir, début'),
                'rush_evening_end' => $hour('Pointe du soir, fin'),
                'night_start' => $hour('Nuit, début'),
                'night_end' => $hour('Nuit, fin'),
            ]],
            'fees' => ['label' => 'Frais et crédit des livreurs', 'settings' => [
                'fee_pct' => $pct('Frais Express', 0, 50),
                'min_credit' => $money('Crédit minimum pour travailler', 50000),
                'bonus_pct' => $pct('Bonus de recharge', 0, 100),
                'bonus_threshold' => $money('Recharge minimum pour le bonus', 1000000),
            ]],
            'negotiation' => ['label' => 'Négociation', 'settings' => [
                'low_pct' => $pct('Seuil bas', 10, 100, 'En pourcentage du prix recommandé.'),
                'high_pct' => $pct('Seuil haut', 100, 500, 'En pourcentage du prix recommandé.'),
                'offer_duration_s' => $number('Durée d\'une offre', 's', 20, 600),
                'choice_duration_s' => $number('Délai de choix du client', 's', 0, 600),
                'max_counters' => $number('Contre-offres par livreur', null, 0, 10),
                'max_active_orders' => $number('Commandes en cours par client', null, 1, 10, 'Une nouvelle commande est refusée tant que le client en a autant en cours.'),
            ]],
            'broadcast' => ['label' => 'Recherche de livreurs', 'settings' => [
                'radius_km' => $number('Rayon de départ', 'km', 1, 50),
                'radius_step_km' => $number('Élargissement par vague', 'km', 0, 20),
                'radius_max_km' => $number('Rayon maximal', 'km', 1, 50),
                'wave_size' => $number('Livreurs par vague', null, 1, 50),
                'wave_interval_s' => $number('Temps entre deux vagues', 's', 5, 300),
                'location_ttl_s' => $number('Position du livreur valable', 's', 30, 900),
            ]],
            'delivery' => ['label' => 'Remise et litiges', 'settings' => [
                'geofence_m' => $number('Distance maximale à la remise', 'm', 20, 100000, 'Au-delà, le livreur ne peut pas confirmer la livraison. 100 000 m = 100 km.'),
                'dispute_window_h' => $number('Délai pour ouvrir un litige', 'h', 1, 720),
                'proof_code' => ['label' => 'Demander un code de remise'],
            ]],
        ];

        foreach (config('express.modes') as $mode) {
            $groups["mode_{$mode}"] = ['label' => 'Mode '.mb_strtolower(config('express.settings')["mode.{$mode}.label"]), 'settings' => [
                "mode.{$mode}.active" => ['label' => 'Proposé aux clients'],
                "mode.{$mode}.label" => ['label' => 'Nom affiché'],
                "mode.{$mode}.minutes" => $number('Délai annoncé', 'min', 5, 1440),
                "mode.{$mode}.price_pct" => $pct('Prix par rapport au trajet', 10, 500),
            ]];
        }

        $groups['vehicles'] = ['label' => 'Véhicules', 'settings' => []];
        foreach (Vehicle::cases() as $vehicle) {
            $groups['vehicles']['settings']["vehicle.{$vehicle->value}.price_pct"] = $pct($vehicle->label(), 10, 500);
        }
        $groups['zones'] = ['label' => 'Communes de retrait', 'settings' => []];
        foreach (config('express.zones') as $zone => $label) {
            $groups['zones']['settings']["zone.{$zone}.price_pct"] = $pct($label, 10, 500);
        }
        $groups[self::CONTACTS] = ['label' => 'Contacts Express', 'settings' => [
            'contact.phone' => ['label' => 'Téléphone du support', 'format' => 'phone', 'help' => 'Format international, par exemple +225 07 00 00 00 00.'],
            'contact.whatsapp' => ['label' => 'WhatsApp du support', 'format' => 'whatsapp', 'help' => 'Indicatif compris, sans « + » ni espaces : 2250700000000.'],
            'contact.email' => ['label' => 'Adresse e-mail du support', 'format' => 'email'],
            'contact.hours' => ['label' => 'Horaires du support', 'format' => 'text', 'help' => 'Par exemple : tous les jours, de 8 h à 20 h.'],
            'contact.agency' => ['label' => 'Agence (recharges au guichet)', 'format' => 'text', 'help' => 'Adresse affichée aux livreurs pour recharger leur crédit.'],
            'contact.deposit_numbers' => ['label' => 'Numéros de dépôt Mobile Money', 'format' => 'deposits', 'help' => 'Séparés par des virgules : « Wave: +2250700000000, Orange Money: +2250700000001 ».'],
        ]];
        $groups[self::SECURITY] = ['label' => 'Sécurité', 'settings' => [
            'staff_session_min' => $number('Durée d\'une session sans activité', 'min', 5, 480),
        ]];

        return $groups;
    }

    /** @return array<string, array{label: string, unit?: string|null, min?: int, max?: int, help?: string|null}> */
    public static function all(): array
    {
        return array_merge(...array_values(array_column(self::groups(), 'settings')));
    }

    /** Message si la valeur est refusée. */
    public static function error(string $key, mixed $value): ?string
    {
        $setting = self::all()[$key] ?? null;
        if ($setting === null) {
            return 'Ce paramètre n\'existe pas.';
        }

        if (isset($setting['format'])) {
            return is_string($value) ? self::contactError($setting['format'], trim($value)) : 'Entrez un texte.';
        }

        $default = config('express.settings')[$key];

        return match (true) {
            is_bool($default) => is_bool($value) ? null : 'Choisissez oui ou non.',
            is_string($default) => is_string($value) && trim($value) !== '' && mb_strlen($value) <= self::MAX_LABEL
                ? null : 'Entrez un nom de '.self::MAX_LABEL.' caractères au plus.',
            default => is_int($value) && $value >= $setting['min'] && $value <= $setting['max']
                ? null : "Entrez un nombre entier entre {$setting['min']} et {$setting['max']}.",
        };
    }

    /** Un contact peut rester vide : l'application masque alors le bouton correspondant. */
    private static function contactError(string $format, string $value): ?string
    {
        if ($value === '') {
            return null;
        }

        return match ($format) {
            'phone' => preg_match(self::PHONE, $value) ? null : 'Entrez un numéro de téléphone, par exemple +225 07 00 00 00 00.',
            'whatsapp' => preg_match('/^[0-9]{8,15}$/', $value) ? null : 'Entrez le numéro avec son indicatif, sans « + » ni espaces.',
            'email' => filter_var($value, FILTER_VALIDATE_EMAIL) && mb_strlen($value) <= self::MAX_CONTACT ? null : 'Entrez une adresse e-mail valide.',
            'deposits' => mb_strlen($value) <= self::MAX_DEPOSITS && array_all(
                explode(',', $value),
                fn (string $entry) => preg_match('/^\s*[^:,]{1,40}:\s*(\+?[0-9][0-9 ]{7,19})\s*$/', $entry) === 1,
            ) ? null : 'Écrivez « Nom: numéro », séparés par des virgules.',
            default => mb_strlen($value) <= self::MAX_CONTACT ? null : 'Entrez '.self::MAX_CONTACT.' caractères au plus.',
        };
    }

    /**
     * Incohérences entre plusieurs paramètres.
     *
     * @param  array<string, int|float|bool|string>  $all  Tous les paramètres, modifications comprises
     * @return array<string, string>
     */
    public static function conflicts(array $all): array
    {
        $errors = [];
        if ($all['radius_km'] > $all['radius_max_km']) {
            $errors['radius_km'] = $errors['radius_max_km'] = 'Le rayon de départ ne peut pas dépasser le rayon maximal.';
        }
        if (! array_any(config('express.modes'), fn (string $mode) => $all["mode.{$mode}.active"])) {
            foreach (config('express.modes') as $mode) {
                $errors["mode.{$mode}.active"] = 'Au moins un mode doit rester proposé.';
            }
        }

        return $errors;
    }

    /** Nom complet, pour le journal : « Nuit » ou « Mode urgent, délai annoncé ». */
    public static function name(string $key): string
    {
        foreach (self::groups() as $group) {
            if (isset($group['settings'][$key])) {
                $label = $group['settings'][$key]['label'];

                return str_contains($key, '.') ? "{$group['label']}, {$label}" : $label;
            }
        }

        return $key;
    }

    /** Valeur avec son unité, pour le journal. */
    public static function format(string $key, mixed $value): string
    {
        $unit = self::all()[$key]['unit'] ?? null;

        return is_bool($value) ? ($value ? 'oui' : 'non') : $value.($unit === null ? '' : " {$unit}");
    }
}
