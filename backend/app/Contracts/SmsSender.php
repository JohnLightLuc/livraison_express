<?php

namespace App\Contracts;

interface SmsSender
{
    /** @param string $phone Numéro au format E.164 */
    public function send(string $phone, string $message): void;
}
