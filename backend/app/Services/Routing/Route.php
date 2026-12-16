<?php

namespace App\Services\Routing;

final readonly class Route
{
    /**
     * @param  int  $durationSeconds  Durée avec le trafic du moment
     * @param  int  $staticDurationSeconds  Durée sans trafic
     * @param  string  $source  Fournisseur du calcul, conservé avec le devis
     */
    public function __construct(
        public int $distanceMeters,
        public int $durationSeconds,
        public int $staticDurationSeconds,
        public string $source,
    ) {}
}
