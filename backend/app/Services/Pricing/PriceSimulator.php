<?php

namespace App\Services\Pricing;

use App\Enums\Vehicle;
use App\Services\Routing\Route;
use App\Services\Settings;

/** Prix d'un trajet inventé, pour mesurer l'effet d'un réglage avant de l'enregistrer. */
class PriceSimulator
{
    /**
     * @param  array{distance_km: float, duration_min: float, hour: int, vehicle: string, zone: string|null, weather: float, requests: int, drivers: int}  $trip
     * @return array{modes: list<array<string, int|string>>, base: float, surge_pct: float}
     */
    public function simulate(Settings $settings, array $trip): array
    {
        $seconds = (int) round($trip['duration_min'] * 60);
        $result = (new PriceCalculator($settings))->calculate(
            new Route((int) round($trip['distance_km'] * 1000), $seconds, $seconds, 'simulation'),
            Vehicle::from($trip['vehicle']),
            new PricingConditions(
                now('Africa/Abidjan')->setTime((int) $trip['hour'], 0),
                $trip['zone'],
                (int) $trip['requests'],
                (int) $trip['drivers'],
                (float) $trip['weather'],
            ),
        );

        return [
            'modes' => array_map(fn (array $mode) => [...$mode, 'fee' => (int) round($mode['price'] * $settings->get('fee_pct') / 100)], $result['modes']),
            'base' => $result['breakdown']['base'],
            'surge_pct' => $result['breakdown']['surge_pct'],
        ];
    }
}
