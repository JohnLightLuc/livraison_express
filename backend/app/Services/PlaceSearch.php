<?php

namespace App\Services;

use App\Exceptions\DomainException;
use App\Support\Coordinates;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use Throwable;

/**
 * Recherche de lieux : Google Places si la carte est « google », sinon les lieux populaires de config/express.php.
 *
 * La clé Google reste sur le serveur. Elle ne doit jamais apparaître dans les journaux.
 */
class PlaceSearch
{
    private const PLACES_URL = 'https://places.googleapis.com/v1';

    private const GEOCODE_URL = 'https://maps.googleapis.com/maps/api/geocode/json';

    private const MIN_QUERY_LENGTH = 3;

    private const LOCAL_PREFIX = 'static:';

    /** Priorité aux résultats proches d'Abidjan, sans exclure le reste du pays. */
    private const BIAS = ['circle' => ['center' => ['latitude' => 5.345, 'longitude' => -4.024], 'radius' => 40000.0]];

    /** Types Google de chaque catégorie connue des applications. La première qui correspond l'emporte. */
    private const KINDS = [
        'health' => ['pharmacy', 'hospital', 'doctor', 'drugstore', 'health'],
        'shop' => ['store', 'supermarket', 'shopping_mall', 'grocery_store', 'clothing_store', 'department_store', 'convenience_store', 'market'],
        'food' => ['restaurant', 'cafe', 'bar', 'meal_takeaway', 'bakery', 'night_club', 'food'],
        'transport' => ['bus_station', 'transit_station', 'train_station', 'airport', 'taxi_stand'],
        'area' => ['route', 'locality', 'sublocality', 'neighborhood', 'political'],
    ];

    public function __construct(private ZoneLocator $zones) {}

    /** @return list<array<string, mixed>> */
    public function search(string $query, ?Coordinates $origin, ?string $session): array
    {
        $query = Str::squish($query);

        if (! $this->usesGoogle() || mb_strlen($query) < self::MIN_QUERY_LENGTH) {
            return $this->searchLocally($query, $origin);
        }

        try {
            $suggestions = $this->google()->post(self::PLACES_URL.'/places:autocomplete', array_filter([
                'input' => $query,
                'languageCode' => 'fr',
                'includedRegionCodes' => ['ci'],
                'locationBias' => self::BIAS,
                'origin' => $origin === null ? null : ['latitude' => $origin->lat, 'longitude' => $origin->lng],
                'sessionToken' => $session,
            ]))->throw()->json('suggestions', []);
        } catch (Throwable $e) {
            $this->logFailure($e);

            return $this->searchLocally($query, $origin);
        }

        return collect($suggestions)->pluck('placePrediction')->filter()->map(fn (array $place) => [
            'id' => $place['placeId'],
            'title' => $place['structuredFormat']['mainText']['text'] ?? $place['text']['text'] ?? '',
            'subtitle' => $place['structuredFormat']['secondaryText']['text'] ?? '',
            'distance_m' => $place['distanceMeters'] ?? null,
            'kind' => $this->kind($place['types'] ?? []),
            // Google omet startOffset quand il vaut 0.
            'matches' => array_map(fn (array $match) => [
                'offset' => $match['startOffset'] ?? 0,
                'length' => $match['endOffset'] - ($match['startOffset'] ?? 0),
            ], $place['structuredFormat']['mainText']['matches'] ?? []),
        ])->values()->all();
    }

    /** @return array{id: string, name: string, area: string, lat: float, lng: float}|null */
    public function find(string $id, ?string $session): ?array
    {
        if (str_starts_with($id, self::LOCAL_PREFIX) || ! $this->usesGoogle()) {
            $key = Str::after($id, self::LOCAL_PREFIX);
            $place = str_starts_with($id, self::LOCAL_PREFIX) ? config('express.places')[$key] ?? null : null;

            return $place === null ? null : ['id' => $id, ...$place];
        }

        try {
            $response = $this->google()
                ->withHeaders(['X-Goog-FieldMask' => 'displayName,shortFormattedAddress,location'])
                ->get(self::PLACES_URL.'/places/'.rawurlencode($id), array_filter(['languageCode' => 'fr', 'sessionToken' => $session]));
            if ($response->notFound()) {
                return null;
            }
            $place = $response->throw()->json();
        } catch (Throwable $e) {
            $this->logFailure($e);

            throw new DomainException('places_unavailable', 'La recherche de lieux est indisponible. Réessayez dans un instant.', 503);
        }

        return [
            'id' => $id,
            'name' => $place['displayName']['text'] ?? '',
            'area' => $place['shortFormattedAddress'] ?? '',
            'lat' => (float) $place['location']['latitude'],
            'lng' => (float) $place['location']['longitude'],
        ];
    }

    /** @return array{id: string, name: string, area: string, lat: float, lng: float} */
    public function at(Coordinates $position): array
    {
        $zone = $this->zones->locate($position);

        return [
            'id' => 'current',
            'name' => $this->addressOf($position) ?? 'Position actuelle',
            'area' => $zone === null ? '' : config("express.zones.{$zone}"),
            'lat' => $position->lat,
            'lng' => $position->lng,
        ];
    }

    private function addressOf(Coordinates $position): ?string
    {
        if (! $this->usesGoogle()) {
            return null;
        }

        try {
            $address = Http::connectTimeout(2)->timeout(4)->get(self::GEOCODE_URL, [
                'latlng' => "{$position->lat},{$position->lng}",
                'language' => 'fr',
                'result_type' => 'street_address|route|neighborhood|sublocality',
                'key' => config('express.maps.google_key'),
            ])->throw()->json('results.0.formatted_address');
        } catch (Throwable $e) {
            $this->logFailure($e);

            return null;
        }

        return $address === null ? null : implode(',', array_slice(explode(',', $address), 0, 2));
    }

    /** @return list<array<string, mixed>> */
    private function searchLocally(string $query, ?Coordinates $origin): array
    {
        $needle = $this->simplify($query);

        $places = collect(config('express.places'))
            ->filter(fn (array $place) => $needle === ''
                || str_contains($this->simplify($place['name']), $needle)
                || str_contains($this->simplify($place['area']), $needle))
            ->map(function (array $place, string $key) use ($needle, $origin) {
                $offset = $needle === '' ? false : mb_strpos($this->simplify($place['name']), $needle);

                return [
                    'id' => self::LOCAL_PREFIX.$key,
                    'title' => $place['name'],
                    'subtitle' => $place['area'],
                    'distance_m' => $origin === null ? null : (int) round($origin->distanceTo(new Coordinates($place['lat'], $place['lng']))),
                    'kind' => 'area',
                    'matches' => $offset === false ? [] : [['offset' => $offset, 'length' => mb_strlen($needle)]],
                ];
            });

        return ($origin === null ? $places : $places->sortBy('distance_m'))->values()->all();
    }

    private function simplify(string $text): string
    {
        return Str::lower(Str::ascii($text));
    }

    /** @param list<string> $types */
    private function kind(array $types): string
    {
        foreach (self::KINDS as $kind => $known) {
            if (array_intersect($types, $known) !== []) {
                return $kind;
            }
        }

        return 'place';
    }

    private function usesGoogle(): bool
    {
        return config('express.maps.driver') === 'google';
    }

    private function google(): PendingRequest
    {
        return Http::withHeaders(['X-Goog-Api-Key' => config('express.maps.google_key')])->connectTimeout(2)->timeout(4);
    }

    /** Le message d'une erreur réseau contient l'adresse appelée, donc la clé : seul le type est journalisé. */
    private function logFailure(Throwable $e): void
    {
        Log::warning('Google Places indisponible', ['error' => $e::class, 'status' => $e->getCode()]);
    }
}
