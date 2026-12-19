<?php

namespace Tests\Feature\Client;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PlacesTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Http::preventStrayRequests();
        Sanctum::actingAs(User::factory()->create());
    }

    private function useGoogle(): void
    {
        config(['express.maps.driver' => 'google', 'express.maps.google_key' => 'secret-key']);
    }

    public function test_popular_places_come_by_default_with_their_distance(): void
    {
        $response = $this->getJson('/api/v1/client/places?lat=5.3239&lng=-4.0194')->assertOk()
            ->assertJsonCount(9, 'data')
            ->assertJsonPath('data.0.id', 'static:plateau') // le plus proche d'abord
            ->assertJsonPath('data.0.title', 'Plateau Cathédrale')
            ->assertJsonPath('data.0.subtitle', 'Plateau')
            ->assertJsonPath('data.0.distance_m', 0)
            ->assertJsonPath('data.0.kind', 'area');

        $this->assertGreaterThan(1000, $response->json('data.8.distance_m'));
    }

    public function test_the_local_search_ignores_case_and_accents(): void
    {
        $this->getJson('/api/v1/client/places?q=ANGRE')->assertOk()
            ->assertJsonPath('data.*.id', ['static:angre'])
            ->assertJsonPath('data.0.distance_m', null)
            ->assertJsonPath('data.0.matches', [['offset' => 0, 'length' => 5]]);
    }

    public function test_google_suggestions_are_converted(): void
    {
        $this->useGoogle();
        Http::fake(['places.googleapis.com/v1/places:autocomplete' => Http::response(['suggestions' => [['placePrediction' => [
            'placeId' => 'ChIJabc', 'distanceMeters' => 850, 'types' => ['pharmacy', 'store'],
            'structuredFormat' => [
                'mainText' => ['text' => 'Pharmacie du Vallon', 'matches' => [['endOffset' => 5], ['startOffset' => 13, 'endOffset' => 19]]],
                'secondaryText' => ['text' => 'Cocody, Abidjan'],
            ],
        ]]]])]);

        $this->getJson('/api/v1/client/places?q=pharm&lat=5.35&lng=-4.0&session=abc123')->assertOk()
            ->assertExactJson(['data' => [[
                'id' => 'ChIJabc', 'title' => 'Pharmacie du Vallon', 'subtitle' => 'Cocody, Abidjan', 'distance_m' => 850, 'kind' => 'health',
                'matches' => [['offset' => 0, 'length' => 5], ['offset' => 13, 'length' => 6]],
            ]]]);
        Http::assertSent(fn ($request) => $request->hasHeader('X-Goog-Api-Key', 'secret-key')
            && $request['includedRegionCodes'] === ['ci'] && $request['sessionToken'] === 'abc123'
            && $request['origin'] === ['latitude' => 5.35, 'longitude' => -4.0]);
    }

    public function test_two_letters_do_not_call_google(): void
    {
        $this->useGoogle();
        Http::fake();

        $this->getJson('/api/v1/client/places?q=ab')->assertOk()->assertJsonPath('data.0.id', 'static:abobo');

        Http::assertNothingSent();
    }

    public function test_the_local_search_takes_over_when_google_fails(): void
    {
        $this->useGoogle();
        Http::fake(['places.googleapis.com/*' => Http::response([], 500)]);

        $this->getJson('/api/v1/client/places?q=yopougon')->assertOk()->assertJsonPath('data.0.id', 'static:yopougon');
    }

    public function test_a_local_place_is_resolved(): void
    {
        $this->getJson('/api/v1/client/places/static:marcory')->assertOk()->assertExactJson(['data' => [
            'id' => 'static:marcory', 'name' => 'Marcory Zone 4', 'area' => 'Marcory', 'lat' => 5.2933, 'lng' => -3.9833,
        ]]);
        $this->getJson('/api/v1/client/places/static:nope')->assertNotFound();
        $this->getJson('/api/v1/client/places/ChIJabc')->assertNotFound();
    }

    public function test_a_google_place_is_resolved(): void
    {
        $this->useGoogle();
        Http::fake(['places.googleapis.com/v1/places/ChIJabc*' => Http::response([
            'displayName' => ['text' => 'Pharmacie du Vallon'], 'shortFormattedAddress' => 'Rue des Jardins, Abidjan',
            'location' => ['latitude' => 5.36, 'longitude' => -3.99],
        ])]);

        $this->getJson('/api/v1/client/places/ChIJabc?session=abc123')->assertOk()->assertExactJson(['data' => [
            'id' => 'ChIJabc', 'name' => 'Pharmacie du Vallon', 'area' => 'Rue des Jardins, Abidjan', 'lat' => 5.36, 'lng' => -3.99,
        ]]);
    }

    public function test_a_google_failure_on_a_place_is_reported(): void
    {
        $this->useGoogle();
        Http::fake(['places.googleapis.com/*' => Http::response([], 500)]);

        $this->getJson('/api/v1/client/places/ChIJabc')->assertServiceUnavailable()->assertJsonPath('code', 'places_unavailable');
    }

    public function test_the_current_position_is_named(): void
    {
        $this->getJson('/api/v1/client/places/reverse?lat=5.3230&lng=-4.0180')->assertOk()
            ->assertJsonPath('data.name', 'Position actuelle')->assertJsonPath('data.area', 'Plateau')->assertJsonPath('data.lat', 5.323);

        $this->useGoogle();
        Http::fake(['maps.googleapis.com/maps/api/geocode/*' => Http::response(['results' => [['formatted_address' => 'Avenue Chardy, Abidjan, Côte d’Ivoire']]])]);
        $this->getJson('/api/v1/client/places/reverse?lat=5.3230&lng=-4.0180')->assertJsonPath('data.name', 'Avenue Chardy, Abidjan');
    }

    public function test_the_position_is_validated(): void
    {
        $this->getJson('/api/v1/client/places/reverse')->assertJsonValidationErrors(['lat', 'lng']);
        $this->getJson('/api/v1/client/places?lat=5.3')->assertJsonValidationErrors('lng');
    }
}
