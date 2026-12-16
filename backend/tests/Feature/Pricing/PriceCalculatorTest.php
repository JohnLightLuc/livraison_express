<?php

namespace Tests\Feature\Pricing;

use App\Enums\Vehicle;
use App\Services\Pricing\PriceCalculator;
use App\Services\Pricing\PricingConditions;
use App\Services\Routing\Route;
use App\Services\Settings;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class PriceCalculatorTest extends TestCase
{
    use RefreshDatabase;

    /** @return array<string, array{price: int, min: int, max: int}> */
    private function modes(
        int $meters = 8400,
        int $seconds = 1320,
        string $time = '12:00',
        float $weather = 0,
        int $requests = 0,
        int $drivers = 0,
        ?string $zone = null,
        Vehicle $vehicle = Vehicle::Motorcycle,
        ?int $staticSeconds = null,
    ): array {
        $result = app(PriceCalculator::class)->calculate(
            new Route($meters, $seconds, $staticSeconds ?? $seconds, 'test'),
            $vehicle,
            new PricingConditions(CarbonImmutable::parse("2026-12-16 {$time}", 'Africa/Abidjan'), $zone, $requests, $drivers, $weather),
        );

        return array_column($result['modes'], null, 'key');
    }

    private function price(mixed ...$arguments): int
    {
        return $this->modes(...$arguments)['standard']['price'];
    }

    private function set(string $key, int|float|bool $value): void
    {
        app(Settings::class)->set($key, $value);
    }

    public function test_the_documented_example(): void
    {
        $modes = $this->modes(time: '08:00', weather: 0.5, requests: 10, drivers: 5);

        $this->assertSame([2850, 2200, 1750], [$modes['urgent']['price'], $modes['standard']['price'], $modes['economique']['price']]);
        $this->assertSame([1550, 3300], [$modes['standard']['min'], $modes['standard']['max']]);
    }

    public function test_a_calm_trip_has_no_surge(): void
    {
        $this->assertSame(1550, $this->price()); // 1 560 F
    }

    public function test_surge_is_capped(): void
    {
        $this->set('surge_cap', 30);

        $this->assertSame(2050, $this->price(time: '08:00', weather: 1, requests: 30, drivers: 5)); // 1 560 × 1,30 = 2 028
    }

    public function test_the_minimum_fare_applies_after_the_mode_and_to_the_negotiation_range(): void
    {
        $this->set('mode.standard.active', false);

        $economy = $this->modes(meters: 1000, seconds: 240)['economique'];

        $this->assertSame([700, 700, 1050], [$economy['price'], $economy['min'], $economy['max']]);
    }

    public function test_no_price_falls_below_a_minimum_that_is_not_a_multiple_of_the_step(): void
    {
        $this->set('min_fare', 710);

        $standard = $this->modes(meters: 100, seconds: 30)['standard'];

        $this->assertSame([750, 750], [$standard['price'], $standard['min']]);
    }

    public function test_the_range_is_rounded_inwards(): void
    {
        $standard = $this->modes()['standard']; // 70 % de 1 550 = 1 085 ; 150 % = 2 325

        $this->assertSame([1100, 2300], [$standard['min'], $standard['max']]);
    }

    public function test_a_slower_mode_that_is_not_cheaper_is_hidden(): void
    {
        $this->assertSame(['urgent', 'standard'], array_keys($this->modes(meters: 1000, seconds: 240)));
        $this->assertSame(['urgent', 'standard', 'economique'], array_keys($this->modes()));
    }

    public function test_an_inactive_mode_is_hidden(): void
    {
        $this->set('mode.urgent.active', false);

        $this->assertSame(['standard', 'economique'], array_keys($this->modes()));
    }

    #[DataProvider('hours')]
    public function test_rush_and_night_hours(string $time, int $expected): void
    {
        $this->assertSame($expected, $this->price(time: $time));
    }

    public static function hours(): array
    {
        return [
            'before morning rush' => ['06:59', 1550],
            'morning rush starts' => ['07:00', 1800], // + 15 % = 1 794
            'morning rush ends' => ['09:00', 1550],
            'evening rush' => ['18:30', 1800],
            'night starts' => ['21:00', 1850], // + 20 % = 1 872
            'after midnight' => ['02:00', 1850],
            'night ends' => ['05:00', 1550],
        ];
    }

    #[DataProvider('demand')]
    public function test_demand_factor(int $requests, int $drivers, int $expected): void
    {
        $this->assertSame($expected, $this->price(requests: $requests, drivers: $drivers));
    }

    public static function demand(): array
    {
        return [
            'too few requests to conclude' => [4, 0, 1550],
            'no driver' => [5, 0, 2050], // + 30 % = 2 028
            'balanced' => [10, 10, 1550],
            'two for one' => [10, 5, 1800], // + 15 %
            'never more than the weight' => [100, 5, 2050],
        ];
    }

    public function test_zone_and_vehicle_coefficients(): void
    {
        $this->set('zone.plateau.price_pct', 110);
        $this->set('vehicle.tricycle.price_pct', 150);

        $this->assertSame(1700, $this->price(zone: 'plateau')); // 1 716
        $this->assertSame(1550, $this->price(zone: 'cocody'));
        $this->assertSame(2350, $this->price(vehicle: Vehicle::Tricycle)); // 2 340
    }

    public function test_traffic_only_counts_through_duration_by_default(): void
    {
        $this->assertSame(1550, $this->price(staticSeconds: 660));

        $this->set('weight_traffic', 15);
        $this->assertSame(1800, $this->price(staticSeconds: 660));
    }

    public function test_the_breakdown_explains_the_price(): void
    {
        $result = app(PriceCalculator::class)->calculate(
            new Route(8400, 1320, 1320, 'test'),
            Vehicle::Motorcycle,
            new PricingConditions(CarbonImmutable::parse('2026-12-16 08:00', 'Africa/Abidjan')),
        );

        $this->assertEquals(1560, $result['breakdown']['base']);
        $this->assertEquals(15, $result['breakdown']['surge_pct']);
        $this->assertEquals(15, $result['breakdown']['factors']['rush']);
        $this->assertSame(500, $result['breakdown']['settings']['base_fare']);
    }
}
