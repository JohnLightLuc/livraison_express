<?php

namespace App\Services\Routing;

use App\Contracts\RouteProvider;
use App\Services\Settings;
use App\Support\Coordinates;
use App\Support\Polyline;

/** Estimation sans carte : vol d'oiseau × 1,3 à vitesse moyenne. */
class EstimatedRouteProvider implements RouteProvider
{
    private const DETOUR = 1.3;

    public function __construct(private Settings $settings) {}

    public function route(Coordinates $from, Coordinates $to): Route
    {
        $meters = $from->distanceTo($to) * self::DETOUR;
        $seconds = (int) round($meters / 1000 / max(1, $this->settings->get('fallback_speed_kmh')) * 3600);

        return new Route((int) round($meters), $seconds, $seconds, 'estimate', Polyline::encode($from, $to));
    }
}
