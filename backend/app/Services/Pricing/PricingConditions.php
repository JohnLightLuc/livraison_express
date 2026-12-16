<?php

namespace App\Services\Pricing;

use Carbon\CarbonInterface;

/** Conditions du moment. Les valeurs par défaut sont neutres : elles n'ajoutent aucune hausse. */
final readonly class PricingConditions
{
    /**
     * @param  int  $requests  Demandes en attente dans la zone, sur 10 minutes
     * @param  int  $drivers  Livreurs en ligne et libres dans la zone
     * @param  float  $weather  0 temps sec, 0,5 pluie, 1 forte pluie
     */
    public function __construct(
        public CarbonInterface $at,
        public ?string $zone = null,
        public int $requests = 0,
        public int $drivers = 0,
        public float $weather = 0,
    ) {}
}
