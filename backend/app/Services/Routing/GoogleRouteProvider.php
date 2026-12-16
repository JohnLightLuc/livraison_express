<?php

namespace App\Services\Routing;

use App\Contracts\RouteProvider;
use App\Support\Coordinates;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use RuntimeException;
use Throwable;

/** Google Routes API avec trafic. Une panne de Google ne doit jamais empêcher de donner un prix. */
class GoogleRouteProvider implements RouteProvider
{
    private const URL = 'https://routes.googleapis.com/directions/v2:computeRoutes';

    public function __construct(private string $key, private RouteProvider $fallback) {}

    public function route(Coordinates $from, Coordinates $to): Route
    {
        try {
            $route = Http::withHeaders([
                'X-Goog-Api-Key' => $this->key,
                'X-Goog-FieldMask' => 'routes.distanceMeters,routes.duration,routes.staticDuration,routes.polyline.encodedPolyline',
            ])->connectTimeout(2)->timeout(4)->post(self::URL, [
                'origin' => $this->waypoint($from),
                'destination' => $this->waypoint($to),
                'travelMode' => 'DRIVE',
                'routingPreference' => 'TRAFFIC_AWARE',
            ])->throw()->json('routes.0');

            if (! isset($route['duration'])) {
                throw new RuntimeException('Aucun itinéraire trouvé');
            }

            // Google omet distanceMeters quand elle vaut 0. Les durées ont la forme "1320s".
            return new Route(
                (int) ($route['distanceMeters'] ?? 0),
                (int) $route['duration'],
                (int) ($route['staticDuration'] ?? $route['duration']),
                'google',
                $route['polyline']['encodedPolyline'] ?? null,
            );
        } catch (Throwable $e) {
            Log::warning('Google Routes indisponible, distance estimée', ['error' => $e->getMessage()]);

            return $this->fallback->route($from, $to);
        }
    }

    /** @return array<string, mixed> */
    private function waypoint(Coordinates $point): array
    {
        return ['location' => ['latLng' => ['latitude' => $point->lat, 'longitude' => $point->lng]]];
    }
}
