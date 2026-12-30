<?php

namespace App\Services\Payments;

/** Page de paiement ouverte chez le prestataire. */
readonly class Checkout
{
    public function __construct(public string $url, public ?string $providerId = null) {}
}
