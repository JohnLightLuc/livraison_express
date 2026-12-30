<?php

namespace Tests\Feature\Client;

use App\Enums\DeliveryStatus;
use App\Models\Delivery;
use App\Models\Quote;
use App\Models\User;
use App\Services\Negotiation\Matching;
use App\Services\Settings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

/** Besoins de l'application client (express-mobile/apps/express_client). */
class ClientAppTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
        Storage::fake('local');
    }

    public function test_the_app_reads_its_configuration_without_an_account(): void
    {
        app(Settings::class)->set('contact.whatsapp', '2250700000000');

        $this->getJson('/api/v1/client/config')->assertOk()
            ->assertJsonPath('support.whatsapp', '2250700000000')
            ->assertJsonPath('price_step', 50)
            ->assertJsonPath('modes.*.key', ['urgent', 'standard', 'economy'])
            ->assertJsonPath('modes.0', ['key' => 'urgent', 'label' => 'Urgent', 'minutes' => 30, 'price_pct' => 130]);
    }

    public function test_a_quote_contains_the_route_to_draw(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $points = ['pickup' => ['lat' => 5.323, 'lng' => -4.018], 'dropoff' => ['lat' => 5.35, 'lng' => -3.98]];

        // Encodage Google de (5.323, -4.018) et (5.35, -3.98)
        $this->postJson('/api/v1/client/quotes', $points)->assertCreated()->assertJsonPath('data.polyline', 'wsn_@nwoWwgDolF');

        config(['express.maps.driver' => 'google', 'express.maps.google_key' => 'k']);
        Http::fake(['routes.googleapis.com/*' => Http::response(['routes' => [
            ['distanceMeters' => 8400, 'duration' => '1320s', 'polyline' => ['encodedPolyline' => 'abc_def']],
        ]])]);
        $this->postJson('/api/v1/client/quotes', $points)->assertJsonPath('data.polyline', 'abc_def');
    }

    public function test_the_route_stays_available_during_the_delivery(): void
    {
        $delivery = $this->newDelivery();
        Quote::whereKey($delivery->quote_id)->update(['polyline' => 'abc_def']);

        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")->assertJsonPath('data.polyline', 'abc_def');
    }

    public function test_the_recipient_name_is_optional(): void
    {
        $client = User::factory()->create();

        $this->requestDelivery($client, $this->quoteFor($client), ['recipient_name' => null])->assertCreated()
            ->assertJsonPath('data.recipient', ['name' => null, 'phone' => '+2250501020304'])
            ->assertJsonPath('data.needs_insulated_bag', false);
    }

    public function test_an_insulated_bag_request_only_reaches_equipped_drivers(): void
    {
        $this->onlineDriver(0.2);
        $equipped = $this->onlineDriver(0.9);
        $equipped->driverProfile->update(['has_insulated_bag' => true]);
        $delivery = $this->newDelivery(data: ['needs_insulated_bag' => true]);
        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")->assertJsonPath('data.needs_insulated_bag', true);

        app(Matching::class)->broadcast($delivery, 0);

        $this->assertSame([$equipped->id], $delivery->broadcasts()->pluck('driver_id')->all());
        Sanctum::actingAs($equipped);
        $this->getJson('/api/v1/driver/requests')->assertJsonPath('data.0.needs_insulated_bag', true);
    }

    public function test_an_equipped_driver_also_receives_ordinary_requests(): void
    {
        $this->onlineDriver()->driverProfile->update(['has_insulated_bag' => true]);
        $delivery = $this->newDelivery();

        app(Matching::class)->broadcast($delivery, 0);

        $this->assertCount(1, $delivery->broadcasts);
    }

    public function test_a_driver_declares_their_insulated_bag(): void
    {
        $driver = $this->onlineDriver();
        Sanctum::actingAs($driver);

        $this->putJson('/api/v1/driver/availability', ['online' => true, 'lat' => 5.33, 'lng' => -4.01, 'insulated_bag' => true])
            ->assertOk()->assertJsonPath('data.driver.has_insulated_bag', true);
        $this->putJson('/api/v1/driver/availability', ['online' => false])->assertJsonPath('data.driver.has_insulated_bag', true);
    }

    public function test_offers_show_the_driver_name_and_rating(): void
    {
        $driver = $this->onlineDriver();
        $driver->update(['first_name' => 'Kouassi', 'last_name' => 'Yao']);
        foreach ([5, 4] as $score) {
            $done = $this->deliveryAt(DeliveryStatus::Delivered, $driver);
            Sanctum::actingAs($done->client);
            $this->postJson("/api/v1/client/deliveries/{$done->id}/rating", ['score' => $score])->assertOk();
        }
        $delivery = $this->newDelivery();
        app(Matching::class)->broadcast($delivery, 0);
        $this->offer($driver, $delivery, 2000)->assertCreated();
        Sanctum::actingAs($delivery->client);

        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")
            ->assertJsonPath('data.offers.0.driver', [
                'name' => 'Kouassi Y.', 'first_name' => 'Kouassi', 'vehicle' => 'moto', 'rating' => 4.5, 'deliveries_count' => 2,
            ]);
    }

    public function test_a_new_driver_has_no_rating(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Accepted);
        Sanctum::actingAs($delivery->client);

        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")
            ->assertJsonPath('data.driver.rating', null)->assertJsonPath('data.driver.deliveries_count', 0);
    }

    public function test_the_client_rates_a_finished_delivery_once(): void
    {
        $ongoing = $this->deliveryAt(DeliveryStatus::Delivering);
        Sanctum::actingAs($ongoing->client);
        $this->postJson("/api/v1/client/deliveries/{$ongoing->id}/rating", ['score' => 5])
            ->assertConflict()->assertJsonPath('code', 'rating_unavailable');

        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        $url = "/api/v1/client/deliveries/{$delivery->id}/rating";
        Sanctum::actingAs($delivery->client);
        foreach ([0, 6, 'x'] as $score) {
            $this->postJson($url, ['score' => $score])->assertJsonValidationErrors('score');
        }
        $this->postJson($url, ['score' => 4, 'comment' => 'Rapide'])->assertOk()->assertJsonPath('data.my_rating', 4);
        $this->postJson($url, ['score' => 1])->assertConflict()->assertJsonPath('code', 'already_rated');

        Sanctum::actingAs(User::factory()->create());
        $this->postJson($url, ['score' => 1])->assertNotFound();
    }

    public function test_the_arrival_time_targets_the_next_stop(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::ToPickup);
        $delivery->driver->driverProfile->update(['lat' => 5.3230, 'lng' => -4.0180]);
        $url = "/api/v1/client/deliveries/{$delivery->id}";
        Sanctum::actingAs($delivery->client);
        $this->getJson($url)->assertJsonPath('data.driver.eta_s', 0);

        $this->act($delivery, 'pickup')->assertOk();
        Sanctum::actingAs($delivery->client);
        $this->assertGreaterThan(600, $this->getJson($url)->json('data.driver.eta_s'));
    }

    public function test_deliveries_are_filtered_by_state(): void
    {
        $client = User::factory()->create();
        $done = $this->newDelivery($client);
        $done->update(['status' => DeliveryStatus::Cancelled, 'cancelled_by' => 'client']);
        $expired = $this->newDelivery($client);
        $this->travel(5)->minutes();
        $open = $this->newDelivery($client);

        $this->getJson('/api/v1/client/deliveries?state=ongoing')->assertJsonPath('data.*.id', [$open->id]);
        $this->getJson('/api/v1/client/deliveries?state=finished')->assertJsonPath('data.*.id', [$expired->id, $done->id]);
        $this->getJson('/api/v1/client/deliveries')->assertJsonCount(3, 'data');
        $this->getJson('/api/v1/client/deliveries?state=nope')->assertJsonValidationErrors('state');
        $this->assertSame(DeliveryStatus::Requested, Delivery::find($expired->id)->status);
    }

    public function test_a_delivery_is_confirmed_without_a_photo(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);

        $this->act($delivery, 'deliver', $this->proof(['photo' => null]))->assertOk()->assertJsonPath('data.photos.delivery', false);
    }
}
