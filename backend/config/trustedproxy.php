<?php

return [

    /*
     * Serveurs autorisés à transmettre l'adresse réelle du visiteur (X-Forwarded-For) : le back-office et
     * l'éventuel proxy, séparés par des virgules. Toute autre adresse annoncée est ignorée.
     */
    'proxies' => env('TRUSTED_PROXIES'),

];
