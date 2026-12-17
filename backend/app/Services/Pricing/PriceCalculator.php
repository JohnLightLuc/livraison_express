<?php

namespace App\Services\Pricing;

use App\Enums\Vehicle;
use App\Services\Routing\Route;
use App\Services\Settings;

/** Calcul du prix recommandé (docs/REGLES.md, section 4). */
class PriceCalculator
{
    /** @var array<string, int|float|bool> Paramètres lus pendant le calcul, conservés avec le devis */
    private array $used = [];

    public function __construct(private Settings $settings) {}

    /**
     * @return array{
     *     modes: list<array{key: string, label: string, minutes: int, price: int, min: int, max: int}>,
     *     breakdown: array<string, mixed>
     * }
     */
    public function calculate(Route $route, Vehicle $vehicle, PricingConditions $conditions): array
    {
        $this->used = [];

        $trip = $this->setting('base_fare')
            + $route->distanceMeters / 1000 * $this->setting('per_km')
            + $route->durationSeconds / 60 * $this->setting('per_min');
        $zonePct = $conditions->zone === null ? 100 : $this->setting("zone.{$conditions->zone}.price_pct");
        $vehiclePct = $this->setting("vehicle.{$vehicle->value}.price_pct");
        $base = max($this->setting('min_fare'), $trip * $zonePct / 100 * $vehiclePct / 100);

        $factors = $this->factors($route, $conditions);
        $surge = min($this->setting('surge_cap'), array_sum($factors));

        $modes = [];
        foreach (config('express.modes') as $key) {
            if ($this->setting("mode.{$key}.active")) {
                $modes[] = [
                    'key' => $key,
                    'label' => $this->settings->get("mode.{$key}.label"),
                    'minutes' => $this->setting("mode.{$key}.minutes"),
                    ...$this->priceRange($base * (100 + $surge) / 100 * $this->setting("mode.{$key}.price_pct") / 100),
                ];
            }
        }

        return [
            'modes' => $this->withoutUselessModes($modes),
            'breakdown' => [
                'trip' => round($trip, 2),
                'base' => round($base, 2),
                'factors' => $factors,
                'surge_pct' => $surge,
                'settings' => $this->used,
            ],
        ];
    }

    /**
     * Hausse de chaque facteur, en pourcentage : son poids multiplié par une valeur de 0 à 1.
     *
     * @return array<string, float>
     */
    private function factors(Route $route, PricingConditions $conditions): array
    {
        $hour = (int) $conditions->at->format('G');
        $rush = $this->isBetween($hour, 'rush_morning_start', 'rush_morning_end')
            || $this->isBetween($hour, 'rush_evening_start', 'rush_evening_end');
        $night = $this->isBetween($hour, 'night_start', 'night_end');
        $traffic = $route->staticDurationSeconds > 0 ? $route->durationSeconds / $route->staticDurationSeconds - 1 : 0;

        $values = [
            'demand' => $this->demand($conditions),
            'weather' => $conditions->weather,
            'rush' => (float) $rush,
            'night' => (float) $night,
            'traffic' => $traffic,
        ];

        return collect($values)
            ->map(fn (float $value, string $name) => round($this->setting("weight_{$name}") * max(0, min(1, $value)), 2))
            ->all();
    }

    private function demand(PricingConditions $conditions): float
    {
        // Sur quelques demandes seulement, le rapport n'est pas significatif.
        if ($conditions->requests < $this->setting('demand_min_requests')) {
            return 0;
        }

        return $conditions->drivers === 0 ? 1 : ($conditions->requests / $conditions->drivers - 1) / 2;
    }

    /** Plage horaire, début inclus et fin exclue. Elle peut passer minuit. */
    private function isBetween(int $hour, string $startKey, string $endKey): bool
    {
        $start = $this->setting($startKey);
        $end = $this->setting($endKey);

        return $start <= $end ? $hour >= $start && $hour < $end : $hour >= $start || $hour < $end;
    }

    /**
     * Prix arrondi et fourchette de négociation, jamais sous le prix minimum.
     *
     * @return array{price: int, min: int, max: int}
     */
    private function priceRange(float $amount): array
    {
        $step = max(1, $this->setting('rounding_step'));
        // round(…, 6) efface les imprécisions des nombres à virgule avant l'arrondi au pas de prix.
        $nearest = fn (float $value) => (int) (round(round($value / $step, 6)) * $step);
        $up = fn (float $value) => (int) (ceil(round($value / $step, 6)) * $step);
        $down = fn (float $value) => (int) (floor(round($value / $step, 6)) * $step);

        $floor = $up($this->setting('min_fare'));
        $price = max($floor, $nearest($amount));

        return [
            'price' => $price,
            'min' => min($price, max($floor, $up($price * $this->setting('low_pct') / 100))),
            'max' => max($price, $down($price * $this->setting('high_pct') / 100)),
        ];
    }

    /**
     * Retire un mode plus lent qui n'est pas moins cher (ex. Économique sur une course au prix minimum).
     *
     * @param  list<array<string, mixed>>  $modes
     * @return list<array<string, mixed>>
     */
    private function withoutUselessModes(array $modes): array
    {
        return array_values(array_filter($modes, fn (array $mode) => ! array_any(
            $modes,
            fn (array $other) => $other['minutes'] < $mode['minutes'] && $other['price'] <= $mode['price'],
        )));
    }

    private function setting(string $key): int|float|bool
    {
        return $this->used[$key] = $this->settings->get($key);
    }
}
