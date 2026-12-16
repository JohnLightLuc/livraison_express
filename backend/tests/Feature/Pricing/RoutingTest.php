<?php

namespace Tests\Feature\Pricing;

use App\Contracts\RouteProvider;
use App\Support\Coordinates;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class RoutingTest extends TestCase
{
    use RefreshDatabase;

    private function between(): array
    {
        return [new Coordinates(5.35, -3.98), new Coordinates(5.32, -4.02)];
    }

    private function useGoogle(): void
    {
        config(['express.maps.driver' => 'google', 'express.maps.google_key' => 'secret-key']);
    }

    public function test_the_estimate_uses_the_straight_line_distance(): void
    {
        $route = app(RouteProvider::class)->route(...$this->between());

        // 5,54 km à vol d'oiseau × 1,3 = 7,2 km, à 23 km/h
        $this->assertEqualsWithDelta(7200, $route->distanceMeters, 50);
        $this->assertEqualsWithDelta(1127, $route->durationSeconds, 10);
        $this->assertSame('estimate', $route->source);
    }

    public function test_google_gives_the_duration_with_traffic(): void
    {
        $this->useGoogle();
        Http::fake(['routes.googleapis.com/*' => Http::response(['routes' => [
            ['distanceMeters' => 8400, 'duration' => '1320s', 'staticDuration' => '900s'],
        ]])]);

        $route = app(RouteProvider::class)->route(...$this->between());

        $this->assertSame([8400, 1320, 900, 'google'], [$route->distanceMeters, $route->durationSeconds, $route->staticDurationSeconds, $route->source]);
        Http::assertSent(fn ($request) => $request->hasHeader('X-Goog-Api-Key', 'secret-key')
            && $request['routingPreference'] === 'TRAFFIC_AWARE'
            && $request['origin']['location']['latLng'] === ['latitude' => 5.35, 'longitude' => -3.98]);
    }

    public function test_the_estimate_takes_over_when_google_fails(): void
    {
        $this->useGoogle();
        Http::fake(['routes.googleapis.com/*' => Http::response([], 500)]);

        $this->assertSame('estimate', app(RouteProvider::class)->route(...$this->between())->source);
    }

    public function test_the_estimate_takes_over_when_google_finds_no_route(): void
    {
        $this->useGoogle();
        Http::fake(['routes.googleapis.com/*' => Http::response([])]);

        $this->assertSame('estimate', app(RouteProvider::class)->route(...$this->between())->source);
    }
}
