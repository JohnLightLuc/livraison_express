<?php

return [

    /** Adresse du projet backend/, qui détient la base de données et les règles métier. */
    'url' => env('API_URL', 'http://localhost:8000'),

    'timeout_s' => (int) env('API_TIMEOUT_S', 15),

];
