<?php

return [

    'sms' => [
        'driver' => env('SMS_DRIVER', 'log'),
    ],

    'otp' => [
        'ttl_seconds' => 300,
        'resend_seconds' => 60,
        'max_attempts' => 5,
        'max_per_hour' => 5,
        'max_per_day' => 10,
    ],

    'documents_disk' => env('DOCUMENTS_DISK', 'local'),

    'support' => [
        'phone' => env('SUPPORT_PHONE'),
        'email' => env('SUPPORT_EMAIL'),
        'hours' => env('SUPPORT_HOURS'),
        'agency' => env('SUPPORT_AGENCY'),
    ],

    // Zones de travail proposées aux livreurs [à valider]
    'zones' => [
        'abobo' => 'Abobo',
        'adjame' => 'Adjamé',
        'anyama' => 'Anyama',
        'attecoube' => 'Attécoubé',
        'bingerville' => 'Bingerville',
        'cocody' => 'Cocody',
        'koumassi' => 'Koumassi',
        'marcory' => 'Marcory',
        'plateau' => 'Plateau',
        'port_bouet' => 'Port-Bouët',
        'songon' => 'Songon',
        'treichville' => 'Treichville',
        'yopougon' => 'Yopougon',
    ],

    // Valeurs par défaut des paramètres réglables (docs/REGLES.md, section 11).
    // Les valeurs modifiées sont enregistrées dans la table "settings".
    'settings' => [
        'base_fare' => 500,
        'per_km' => 100,
        'per_min' => 10,
        'min_fare' => 700,
        'rounding_step' => 50,
        'surge_cap' => 60,
        'weight_demand' => 30,
        'weight_weather' => 20,
        'weight_rush' => 15,
        'weight_night' => 20,
        'weight_traffic' => 15,
        'low_pct' => 70,
        'high_pct' => 150,
        'offer_duration_s' => 90,
        'max_counters' => 3,
        'radius_km' => 2,
        'fee_pct' => 12,
        'min_credit' => 500,
        'bonus_pct' => 10,
        'bonus_threshold' => 10000,
        'mode.urgent.minutes' => 30,
        'mode.urgent.price_pct' => 130,
        'mode.urgent.batch' => false,
        'mode.urgent.active' => true,
        'mode.standard.minutes' => 60,
        'mode.standard.price_pct' => 100,
        'mode.standard.batch' => true,
        'mode.standard.active' => true,
        'mode.economique.minutes' => 120,
        'mode.economique.price_pct' => 80,
        'mode.economique.batch' => true,
        'mode.economique.active' => true,
        'max_batch' => 2,
        'max_detour_min' => 10,
        'max_detour_pct' => 30,
        'max_client_delay_min' => 10,
        'proof_photo' => true,
        'proof_code' => false,
        'geofence_m' => 150,
    ],

];
