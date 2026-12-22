<?php

namespace Tests\Feature\Negotiation;

use App\Enums\DeliveryStatus;
use App\Events\DeliveryUpdated;
use App\Models\Delivery;
use App\Models\User;
use App\Services\Negotiation\Matching;
use App\Services\Negotiation\Negotiation;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Queue;
use Laravel\Sanctum\Sanctum;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class NegotiationTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    private User $driver;

    private Delivery $delivery;

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
        $this->driver = $this->onlineDriver();
        $this->delivery = $this->broadcasted();
    }

    private function broadcasted(): Delivery
    {
        $delivery = $this->newDelivery();
        app(Matching::class)->broadcast($delivery, 0);

        return $delivery;
    }

    public function test_a_driver_accepts_the_proposed_price(): void
    {
        $this->offer($this->driver, $this->delivery, 2000)->assertCreated()
            ->assertJsonPath('data.price', 2000)->assertJsonPath('data.is_counter', false);

        Sanctum::actingAs($this->delivery->client);
        $this->getJson("/api/v1/client/deliveries/{$this->delivery->id}")
            ->assertJsonPath('data.status', 'negotiating')
            ->assertJsonPath('data.offers.0.price', 2000)
            ->assertJsonPath('data.offers.0.driver.first_name', $this->driver->first_name)
            ->assertJsonPath('data.offers.0.driver.vehicle', 'moto')
            ->assertJsonStructure(['data' => ['offers' => [['id', 'pickup_distance_m', 'pickup_eta_s']]]])
            ->assertJsonMissingPath('data.offers.0.driver.phone');
    }

    public function test_the_offer_tells_the_driver_how_long_the_client_may_choose(): void
    {
        $response = $this->offer($this->driver, $this->delivery, 2000)->assertCreated();

        // Au moins la durée de choix réglée, puisque le délai de réponse n'est pas écoulé.
        $this->assertGreaterThanOrEqual(60, $response->json('data.choose_in_s'));
    }

    public function test_a_new_counter_offer_replaces_the_previous_one(): void
    {
        $this->offer($this->driver, $this->delivery, 2500)->assertJsonPath('data.is_counter', true)->assertJsonPath('data.counters_left', 2);
        $this->offer($this->driver, $this->delivery, 2400)->assertJsonPath('data.counters_left', 1);

        Sanctum::actingAs($this->delivery->client);
        $this->getJson("/api/v1/client/deliveries/{$this->delivery->id}")->assertJsonPath('data.offers.*.price', [2400]);
    }

    public function test_a_driver_has_three_counter_offers_but_can_still_accept(): void
    {
        foreach ([2600, 2500, 2400] as $price) {
            $this->offer($this->driver, $this->delivery, $price)->assertCreated();
        }

        $this->offer($this->driver, $this->delivery, 2300)->assertConflict()->assertJsonPath('code', 'no_counters_left');
        $this->offer($this->driver, $this->delivery, 2000)->assertCreated();
    }

    public function test_a_counter_offer_outside_the_range_is_refused(): void
    {
        foreach ([1500, 3350, 2210] as $price) {
            $this->offer($this->driver, $this->delivery, $price)->assertUnprocessable()->assertJsonPath('code', 'invalid_price');
        }
    }

    public function test_a_driver_who_did_not_receive_the_request_cannot_answer(): void
    {
        $this->offer($this->onlineDriver(), $this->delivery, 2000)->assertNotFound();
    }

    public function test_a_driver_who_went_offline_cannot_answer(): void
    {
        $this->driver->driverProfile->update(['is_online' => false]);

        $this->offer($this->driver, $this->delivery, 2000)->assertConflict()->assertJsonPath('code', 'driver_unavailable');
    }

    public function test_answers_close_after_90_seconds_but_the_client_can_still_choose(): void
    {
        $offer = $this->offer($this->driver, $this->delivery, 2000)->json('data.id');
        $this->travel(91)->seconds();

        $this->offer($this->driver, $this->delivery, 2400)->assertConflict()->assertJsonPath('code', 'request_closed');
        $this->choose($this->delivery, $offer)->assertOk()->assertJsonPath('data.status', 'accepted');
    }

    public function test_the_client_cannot_choose_after_the_choice_period(): void
    {
        $offer = $this->offer($this->driver, $this->delivery, 2000)->json('data.id');
        $this->travel(151)->seconds();

        $this->choose($this->delivery, $offer)->assertConflict()->assertJsonPath('code', 'request_closed');
    }

    public function test_choosing_an_offer_fixes_the_price_and_shares_contacts(): void
    {
        $other = $this->onlineDriver(0.6);
        $this->delivery = $this->broadcasted();
        $this->offer($other, $this->delivery, 2500);
        $offer = $this->offer($this->driver, $this->delivery, 2400)->json('data.id');

        $this->choose($this->delivery, $offer)->assertOk()
            ->assertJsonPath('data.final_price', 2400)
            ->assertJsonPath('data.driver.phone', $this->driver->phone)
            ->assertJsonPath('data.offers', []);

        $this->assertEqualsCanonicalizing(['rejected', 'accepted'], $this->delivery->offers()->pluck('status')->map->value->all());
        $this->assertSame(['requested', 'negotiating', 'accepted'], $this->delivery->statusChanges()->pluck('status')->map->value->all());

        Sanctum::actingAs($this->driver);
        $this->getJson('/api/v1/driver/deliveries')->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.final_price', 2400)
            ->assertJsonPath('data.0.recipient.phone', '+2250501020304')
            ->assertJsonPath('data.0.client.phone', $this->delivery->client->phone);
        Sanctum::actingAs($other);
        $this->getJson('/api/v1/driver/deliveries')->assertJsonCount(0, 'data');
    }

    public function test_a_replaced_offer_cannot_be_chosen(): void
    {
        $old = $this->offer($this->driver, $this->delivery, 2500)->json('data.id');
        $this->offer($this->driver, $this->delivery, 2400);

        $this->choose($this->delivery, $old)->assertConflict()->assertJsonPath('code', 'offer_unavailable');
    }

    public function test_a_chosen_driver_leaves_the_other_negotiations(): void
    {
        $second = $this->broadcasted();
        $first = $this->offer($this->driver, $this->delivery, 2000)->json('data.id');
        $other = $this->offer($this->driver, $second, 2000)->json('data.id');

        $this->choose($this->delivery, $first)->assertOk();

        $this->choose($second, $other)->assertConflict()->assertJsonPath('code', 'offer_unavailable');
        $this->offer($this->driver, $second, 2400)->assertConflict()->assertJsonPath('code', 'driver_unavailable');
    }

    public function test_another_client_cannot_choose(): void
    {
        $offer = $this->offer($this->driver, $this->delivery, 2000)->json('data.id');
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/v1/client/deliveries/{$this->delivery->id}/offers/{$offer}/accept")->assertNotFound();
    }

    public function test_an_offer_of_another_delivery_cannot_be_chosen(): void
    {
        $offer = $this->offer($this->driver, $this->broadcasted(), 2000)->json('data.id');

        $this->choose($this->delivery, $offer)->assertNotFound();
    }

    public function test_a_request_without_answer_expires(): void
    {
        app(Negotiation::class)->expire($this->delivery);
        $this->assertSame(DeliveryStatus::Requested, $this->delivery->refresh()->status);
        $this->travel(90)->seconds();

        app(Negotiation::class)->expire($this->delivery);

        $this->assertSame(DeliveryStatus::Cancelled, $this->delivery->refresh()->status);
        $this->assertSame('expiration', $this->delivery->cancelled_by->value);
    }

    public function test_the_client_cancels_freely_before_choosing(): void
    {
        $this->offer($this->driver, $this->delivery, 2000);
        Sanctum::actingAs($this->delivery->client);

        $this->postJson("/api/v1/client/deliveries/{$this->delivery->id}/cancel")->assertOk()
            ->assertJsonPath('data.status', 'cancelled')->assertJsonPath('data.cancelled_by', 'client');

        $this->offer($this->driver, $this->delivery, 2400)->assertConflict()->assertJsonPath('code', 'request_closed');
    }

    public function test_a_reason_is_required_after_the_choice(): void
    {
        $offer = $this->offer($this->driver, $this->delivery, 2000)->json('data.id');
        $this->choose($this->delivery, $offer);

        $this->postJson("/api/v1/client/deliveries/{$this->delivery->id}/cancel")->assertJsonValidationErrors('reason');
        $this->postJson("/api/v1/client/deliveries/{$this->delivery->id}/cancel", ['reason' => 'Colis pas prêt'])
            ->assertOk()->assertJsonPath('data.cancel_reason', 'Colis pas prêt');
        $this->postJson("/api/v1/client/deliveries/{$this->delivery->id}/cancel", ['reason' => 'Encore'])
            ->assertConflict()->assertJsonPath('code', 'already_cancelled');
    }

    public function test_the_driver_cancels_with_a_reason_and_becomes_available(): void
    {
        $offer = $this->offer($this->driver, $this->delivery, 2000)->json('data.id');
        $this->choose($this->delivery, $offer);
        $url = "/api/v1/driver/deliveries/{$this->delivery->id}/cancel";
        Sanctum::actingAs($this->onlineDriver());
        $this->postJson($url, ['reason' => 'x'])->assertNotFound();
        Sanctum::actingAs($this->driver);

        $this->postJson($url)->assertJsonValidationErrors('reason');
        $this->postJson($url, ['reason' => 'Panne'])->assertOk();

        $this->assertSame('driver', $this->delivery->refresh()->cancelled_by->value);
        $this->offer($this->driver, $this->broadcasted(), 2000)->assertCreated();
    }

    public function test_both_sides_are_notified_in_real_time(): void
    {
        Event::fake([DeliveryUpdated::class]);
        $offer = $this->offer($this->driver, $this->delivery, 2000)->json('data.id');
        $client = "private-user.{$this->delivery->client_id}";
        $driver = "private-user.{$this->driver->id}";
        Event::assertDispatched(DeliveryUpdated::class, fn ($event) => array_column($event->broadcastOn(), 'name') === [$client]);

        $this->choose($this->delivery, $offer);

        Event::assertDispatched(DeliveryUpdated::class, fn ($event) => array_column($event->broadcastOn(), 'name') === [$client, $driver]
            && $event->broadcastWith() === ['id' => $this->delivery->id, 'status' => 'accepted']);
    }

    public function test_a_user_only_listens_to_their_own_channel(): void
    {
        config(['broadcasting.default' => 'reverb', 'broadcasting.connections.reverb.key' => 'k',
            'broadcasting.connections.reverb.secret' => 's', 'broadcasting.connections.reverb.app_id' => 'i']);
        require base_path('routes/channels.php');
        Sanctum::actingAs($this->driver);

        $this->postJson('/api/v1/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "private-user.{$this->driver->id}"])->assertOk();
        $this->postJson('/api/v1/broadcasting/auth', ['socket_id' => '1.1', 'channel_name' => "private-user.{$this->delivery->client_id}"])->assertForbidden();
    }
}
