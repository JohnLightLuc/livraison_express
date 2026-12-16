<?php

return [
    'after_or_equal' => 'Le champ :attribute doit être une date à partir du :date.',
    'between' => [
        'numeric' => 'Le champ :attribute doit être compris entre :min et :max.',
    ],
    'date_format' => 'Le champ :attribute doit être au format :format.',
    'digits' => 'Le champ :attribute doit contenir :digits chiffres.',
    'enum' => 'La valeur choisie pour :attribute est invalide.',
    'image' => 'Le champ :attribute doit être une image.',
    'in' => 'La valeur choisie pour :attribute est invalide.',
    'max' => [
        'file' => 'Le fichier ne doit pas dépasser :max Ko.',
        'string' => 'Le champ :attribute ne doit pas dépasser :max caractères.',
    ],
    'mimes' => 'Le fichier doit être au format :values.',
    'numeric' => 'Le champ :attribute doit être un nombre.',
    'required' => 'Le champ :attribute est obligatoire.',
    'string' => 'Le champ :attribute doit être un texte.',
    'uploaded' => "Le fichier n'a pas pu être envoyé. Vérifiez sa taille.",

    'attributes' => [
        'account_type' => 'type de compte',
        'code' => 'code',
        'device_name' => "nom de l'appareil",
        'dropoff.lat' => 'latitude de livraison',
        'dropoff.lng' => 'longitude de livraison',
        'pickup.lat' => 'latitude de retrait',
        'pickup.lng' => 'longitude de retrait',
        'expires_at' => "date d'expiration",
        'file' => 'photo',
        'first_name' => 'prénom',
        'last_name' => 'nom',
        'phone' => 'téléphone',
        'vehicle' => 'véhicule',
        'zone' => 'zone',
    ],
    'values' => ['expires_at' => ['today' => 'jour même']],
];
