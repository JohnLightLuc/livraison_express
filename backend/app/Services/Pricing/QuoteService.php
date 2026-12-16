<?php

namespace App\Services\Pricing;

use App\Contracts\RouteProvider;
use App\Enums\Vehicle;
use App\Models\Quote;
use App\Models\User;
use App\Services\Settings;
use App\Services\ZoneLocator;
use App\Support\Coordinates;

class QuoteService
{
    public function __construct(
        private RouteProvider $routes,
        private ZoneLocator $zones,
        private PriceCalculator $calculator,
        private Settings $settings,
    ) {}

    public function create(User $client, Coordinates $pickup, Coordinates $dropoff, Vehicle $vehicle): Quote
    {
        $route = $this->routes->route($pickup, $dropoff);
        $zone = $this->zones->locate($pickup);

        // La demande et la météo restent neutres tant que leurs données n'existent pas.
        $result = $this->calculator->calculate($route, $vehicle, new PricingConditions(now('Africa/Abidjan'), $zone));

        return Quote::create([
            'user_id' => $client->id,
            'pickup_lat' => $pickup->lat,
            'pickup_lng' => $pickup->lng,
            'pickup_zone' => $zone,
            'dropoff_lat' => $dropoff->lat,
            'dropoff_lng' => $dropoff->lng,
            'vehicle' => $vehicle,
            'distance_m' => $route->distanceMeters,
            'duration_s' => $route->durationSeconds,
            'route_source' => $route->source,
            'polyline' => $route->polyline,
            'price_step' => $this->settings->get('rounding_step'),
            'modes' => $result['modes'],
            'breakdown' => $result['breakdown'],
            'expires_at' => now()->addMinutes($this->settings->get('quote_ttl_min')),
        ]);
    }
}
