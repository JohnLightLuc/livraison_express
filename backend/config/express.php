<?php

return [

    'sms' => [
        'driver' => env('SMS_DRIVER', 'log'),
    ],

    'otp' => [
        'default_code' => env('OTP_DEFAULT_CODE'), // Code fixe, pris en compte seulement en local et en staging
        'ttl_seconds' => 300,
        'resend_seconds' => 60,
        'max_attempts' => 5,
        'max_per_hour' => 5,
        'max_per_day' => 10,
    ],

    'documents_disk' => env('DOCUMENTS_DISK', 'local'),

    'maps' => [
        'driver' => env('MAPS_DRIVER', 'estimate'), // "estimate" ou "google"
        'google_key' => env('GOOGLE_MAPS_KEY'),
    ],

    'push' => [
        'driver' => env('PUSH_DRIVER', 'log'), // "log" (journaux) ou "fcm" (Firebase)
        'firebase_credentials' => env('FIREBASE_CREDENTIALS'), // Compte de service : chemin, JSON ou JSON en base64
    ],

    // Recharge du crédit payée en ligne par le livreur
    'payments' => [
        'driver' => env('PAYMENT_DRIVER'), // "jeko", "simulator" (refusé en production) ou vide : pas de paiement en ligne
        'min' => 500,
        'max' => 500000,
        'jeko' => [
            'api_key' => env('JEKO_API_KEY'),
            'api_key_id' => env('JEKO_API_KEY_ID'),
            'store_id' => env('JEKO_STORE_ID'),
            'webhook_secret' => env('JEKO_WEBHOOK_SECRET'),
        ],
    ],

    'modes' => ['urgent', 'standard', 'economy'],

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

    // Lieux proposés sans recherche, ou quand Google n'est pas disponible (les mêmes que dans l'application client)
    'places' => [
        'angre' => ['name' => 'Angré 8e tranche', 'area' => 'Cocody', 'lat' => 5.4067, 'lng' => -3.9936],
        'riviera' => ['name' => 'Riviera Palmeraie', 'area' => 'Cocody', 'lat' => 5.3834, 'lng' => -3.9786],
        'deux-plateaux' => ['name' => 'Deux-Plateaux Vallon', 'area' => 'Cocody', 'lat' => 5.3697, 'lng' => -4.0034],
        'plateau' => ['name' => 'Plateau Cathédrale', 'area' => 'Plateau', 'lat' => 5.3239, 'lng' => -4.0194],
        'treichville' => ['name' => 'Treichville Arras', 'area' => 'Treichville', 'lat' => 5.2979, 'lng' => -4.0095],
        'marcory' => ['name' => 'Marcory Zone 4', 'area' => 'Marcory', 'lat' => 5.2933, 'lng' => -3.9833],
        'yopougon' => ['name' => 'Yopougon Siporex', 'area' => 'Yopougon', 'lat' => 5.3417, 'lng' => -4.0889],
        'abobo' => ['name' => 'Abobo Gare', 'area' => 'Abobo', 'lat' => 5.4167, 'lng' => -4.0167],
        'bingerville' => ['name' => 'Bingerville Centre', 'area' => 'Bingerville', 'lat' => 5.3556, 'lng' => -3.8886],
    ],

    // Valeurs par défaut des paramètres réglables (docs/REGLES.md, section 11).
    // Les valeurs modifiées sont enregistrées dans la table "settings".
    'settings' => [
        // Coordonnées d'Express (menu Contacts du back-office). Le .env donne la valeur de départ.
        'contact.phone' => (string) env('SUPPORT_PHONE', ''),
        'contact.whatsapp' => (string) env('SUPPORT_WHATSAPP', ''), // Indicatif compris, sans « + » ni espaces
        'contact.email' => (string) env('SUPPORT_EMAIL', ''),
        'contact.hours' => (string) env('SUPPORT_HOURS', ''),
        'contact.agency' => (string) env('SUPPORT_AGENCY', ''),
        'contact.deposit_numbers' => (string) env('RECHARGE_DEPOSIT_NUMBERS', ''), // « Wave: +225…, Orange Money: +225… »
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
        'weight_traffic' => 0, // Le trafic compte déjà dans la durée facturée
        'demand_min_requests' => 5,
        // Heures pleines (0 à 23), début inclus et fin exclue
        'rush_morning_start' => 7,
        'rush_morning_end' => 9,
        'rush_evening_start' => 17,
        'rush_evening_end' => 19,
        'night_start' => 21,
        'night_end' => 5,
        'quote_ttl_min' => 10,
        'fallback_speed_kmh' => 23,
        'low_pct' => 70,
        'high_pct' => 150,
        'offer_duration_s' => 90,
        'max_counters' => 3,
        'max_active_orders' => 1,
        'radius_km' => 2,
        'radius_step_km' => 1,
        'radius_max_km' => 5,
        'wave_size' => 5,
        'wave_interval_s' => 20,
        'choice_duration_s' => 60,
        'location_ttl_s' => 120,
        'fee_pct' => 12,
        'min_credit' => 500,
        'bonus_pct' => 10,
        'bonus_threshold' => 10000,
        'mode.urgent.label' => 'Urgent',
        'mode.urgent.minutes' => 30,
        'mode.urgent.price_pct' => 130,
        'mode.urgent.batch' => false,
        'mode.urgent.active' => true,
        'mode.standard.label' => 'Standard',
        'mode.standard.minutes' => 60,
        'mode.standard.price_pct' => 100,
        'mode.standard.batch' => true,
        'mode.standard.active' => true,
        'mode.economy.label' => 'Économique',
        'mode.economy.minutes' => 120,
        'mode.economy.price_pct' => 80,
        'mode.economy.batch' => true,
        'mode.economy.active' => true,
        'zone.abobo.price_pct' => 100,
        'zone.adjame.price_pct' => 100,
        'zone.anyama.price_pct' => 100,
        'zone.attecoube.price_pct' => 100,
        'zone.bingerville.price_pct' => 100,
        'zone.cocody.price_pct' => 100,
        'zone.koumassi.price_pct' => 100,
        'zone.marcory.price_pct' => 100,
        'zone.plateau.price_pct' => 100,
        'zone.port_bouet.price_pct' => 100,
        'zone.songon.price_pct' => 100,
        'zone.treichville.price_pct' => 100,
        'zone.yopougon.price_pct' => 100,
        'vehicle.moto.price_pct' => 100,
        'vehicle.tricycle.price_pct' => 100,
        'vehicle.car.price_pct' => 100,
        'max_batch' => 2,
        'max_detour_min' => 10,
        'max_detour_pct' => 30,
        'max_client_delay_min' => 10,
        'proof_photo' => false,
        'proof_code' => false,
        'geofence_m' => 150,
        'dispute_window_h' => 72,
        'staff_session_min' => 30,
    ],

];
