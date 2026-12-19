<?php

namespace App\Support;

final readonly class Coordinates
{
    public function __construct(public float $lat, public float $lng) {}

    /** Distance à vol d'oiseau, en mètres. */
    public function distanceTo(self $other): float
    {
        $latitude = deg2rad($other->lat - $this->lat) / 2;
        $longitude = deg2rad($other->lng - $this->lng) / 2;
        $a = sin($latitude) ** 2 + cos(deg2rad($this->lat)) * cos(deg2rad($other->lat)) * sin($longitude) ** 2;

        return 2 * 6_371_000 * asin(min(1, sqrt($a)));
    }
}
