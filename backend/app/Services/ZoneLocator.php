<?php

namespace App\Services;

use App\Support\Coordinates;
use Illuminate\Support\Facades\File;

/** Trouve la commune d'une position avec les contours OpenStreetMap de resources/geo/communes.json. */
class ZoneLocator
{
    /** @var array<string, list<list<array{float, float}>>>|null */
    private ?array $communes = null;

    public function locate(Coordinates $point): ?string
    {
        $this->communes ??= File::json(resource_path('geo/communes.json'))['communes'];

        foreach ($this->communes as $zone => $rings) {
            foreach ($rings as $ring) {
                if ($this->contains($ring, $point)) {
                    return $zone;
                }
            }
        }

        return null;
    }

    /**
     * Lancer de rayon : un point est à l'intérieur si une demi-droite coupe le contour un nombre impair de fois.
     *
     * @param  list<array{float, float}>  $ring
     */
    private function contains(array $ring, Coordinates $point): bool
    {
        $inside = false;
        $previous = end($ring);

        foreach ($ring as $current) {
            [$lat1, $lng1] = $previous;
            [$lat2, $lng2] = $current;

            if (($lng1 > $point->lng) !== ($lng2 > $point->lng)
                && $point->lat < ($lat2 - $lat1) * ($point->lng - $lng1) / ($lng2 - $lng1) + $lat1) {
                $inside = ! $inside;
            }

            $previous = $current;
        }

        return $inside;
    }
}
