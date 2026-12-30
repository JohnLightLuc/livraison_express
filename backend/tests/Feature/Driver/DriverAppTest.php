<?php

namespace Tests\Feature\Driver;

use App\Enums\DeliveryStatus;
use App\Events\CreditUpdated;
use App\Models\User;
use App\Services\DriverCredit;
use App\Services\Negotiation\Matching;
use App\Services\Settings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

/** Besoins de l'application livreur (express-mobile/apps/express_driver). */
class DriverAppTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo(now()->setTime(12, 0));
        Queue::fake();
        Storage::fake('local');
    }

    public function test_the_app_reads_its_configuration_without_an_account(): void
    {
        app(Settings::class)->set('contact.phone', '+2250700000000');
        app(Settings::class)->set('contact.agency', 'Agence Adjamé');

        $this->getJson('/api/v1/driver/config')->assertOk()
            ->assertJsonPath('support.agency', 'Agence Adjamé')
            ->assertJsonPath('fee_pct', 12)
            ->assertJsonPath('min_credit', 500)
            ->assertJsonPath('recharge_bonus', ['pct' => 10, 'threshold' => 10000])
            ->assertJsonPath('geofence_m', 150);
    }

    public function test_document_types_match_the_app(): void
    {
        $this->getJson('/api/v1/driver/options')
            ->assertJsonPath('documents.*.value', ['identity', 'license', 'registration', 'insurance', 'photo']);
    }

    public function test_the_wallet_shows_the_credit_and_the_earnings_of_the_day(): void
    {
        $driver = $this->onlineDriver();
        $this->travel(-1)->days();
        $driver->driverProfile->update(['located_at' => now()]);
        $this->deliveryAt(DeliveryStatus::Delivered, $driver);
        $this->travel(1)->days();
        $driver->driverProfile->update(['located_at' => now()]);
        $today = $this->deliveryAt(DeliveryStatus::Delivered, $driver);
        Sanctum::actingAs($driver);

        $this->getJson('/api/v1/driver/wallet')->assertOk()
            ->assertJsonPath('data.balance', 5000 - 2 * 240)
            ->assertJsonPath('data.min_credit', 500)
            ->assertJsonPath('data.can_receive_requests', true)
            ->assertJsonPath('data.today', ['deliveries' => 1, 'cash' => 2000, 'fees' => 240, 'net' => 1760])
            ->assertJsonCount(3, 'data.transactions')
            ->assertJsonPath('data.transactions.0.type', 'fee')
            ->assertJsonPath('data.transactions.0.label', 'Frais de course')
            ->assertJsonPath('data.transactions.0.amount', -240)
            ->assertJsonPath('data.transactions.0.delivery_id', $today->id);
    }

    public function test_a_new_wallet_is_empty(): void
    {
        Sanctum::actingAs(User::factory()->driver()->create());

        $this->getJson('/api/v1/driver/wallet')->assertOk()
            ->assertJsonPath('data.balance', 0)
            ->assertJsonPath('data.can_receive_requests', false)
            ->assertJsonPath('data.today', ['deliveries' => 0, 'cash' => 0, 'fees' => 0, 'net' => 0])
            ->assertJsonPath('data.transactions', []);
    }

    public function test_the_history_is_paginated_and_private(): void
    {
        $driver = User::factory()->driver()->create();
        foreach (range(1, 25) as $i) {
            app(DriverCredit::class)->recharge($driver, 100 * $i);
        }
        app(DriverCredit::class)->recharge(User::factory()->driver()->create(), 9000);
        Sanctum::actingAs($driver);

        $this->getJson('/api/v1/driver/wallet')->assertJsonCount(8, 'data.transactions');
        $this->getJson('/api/v1/driver/wallet/transactions')->assertOk()
            ->assertJsonCount(20, 'data')->assertJsonPath('data.0.amount', 2500)->assertJsonPath('meta.total', 25);

        Sanctum::actingAs(User::factory()->create());
        $this->getJson('/api/v1/driver/wallet')->assertForbidden();
    }

    public function test_the_app_is_told_when_the_credit_changes(): void
    {
        $driver = $this->onlineDriver();
        Event::fake([CreditUpdated::class]);

        app(DriverCredit::class)->recharge($driver, 10000);
        Event::assertDispatched(CreditUpdated::class, fn ($event) => $event->broadcastOn()->name === "private-user.{$driver->id}"
            && $event->broadcastAs() === 'credit.updated' && $event->broadcastWith() === ['balance' => 16000]);

        $this->deliveryAt(DeliveryStatus::Delivered, $driver);
        Event::assertDispatched(CreditUpdated::class, fn ($event) => $event->broadcastWith() === ['balance' => 15760]);
    }

    public function test_a_request_contains_the_route_and_the_time_left(): void
    {
        $driver = $this->onlineDriver();
        $delivery = $this->newDelivery();
        $delivery->quote->update(['polyline' => 'abc_def']);
        app(Matching::class)->broadcast($delivery, 0);
        $this->travelTo($delivery->respond_until->subSeconds(30));
        Sanctum::actingAs($driver);

        $this->getJson('/api/v1/driver/requests')
            ->assertJsonPath('data.0.polyline', 'abc_def')
            ->assertJsonPath('data.0.respond_in_s', 30);
    }

    public function test_the_fee_is_shown_before_answering(): void
    {
        $driver = $this->onlineDriver();
        app(Settings::class)->set('fee_pct', 10);
        $delivery = $this->newDelivery();
        app(Matching::class)->broadcast($delivery, 0);
        Sanctum::actingAs($driver);

        $this->getJson('/api/v1/driver/requests')->assertJsonPath('data.0.fee_pct', 10);
    }

    public function test_the_settlement_appears_at_the_end_of_the_delivery(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);
        $url = "/api/v1/driver/deliveries/{$delivery->id}";
        Sanctum::actingAs($delivery->driver);
        $this->getJson($url)->assertOk()->assertJsonPath('data.settlement', null);

        $this->act($delivery, 'deliver', $this->proof())
            ->assertJsonPath('data.settlement', ['cash' => 2000, 'fee' => 240, 'net' => 1760]);

        Sanctum::actingAs($delivery->client);
        $this->assertArrayNotHasKey('settlement', $this->getJson("/api/v1/client/deliveries/{$delivery->id}")->json('data'));
    }

    public function test_the_driver_only_opens_their_own_deliveries(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Accepted);

        Sanctum::actingAs($this->onlineDriver());
        $this->getJson("/api/v1/driver/deliveries/{$delivery->id}")->assertNotFound();
    }

    public function test_the_app_finds_the_ongoing_delivery_after_a_restart(): void
    {
        $driver = $this->onlineDriver();
        $done = $this->deliveryAt(DeliveryStatus::Delivered, $driver);
        $ongoing = $this->deliveryAt(DeliveryStatus::PickedUp, $driver);
        Sanctum::actingAs($driver);

        $this->getJson('/api/v1/driver/deliveries?state=ongoing')->assertJsonPath('data.*.id', [$ongoing->id]);
        $this->getJson('/api/v1/driver/deliveries?state=finished')->assertJsonPath('data.*.id', [$done->id]);
        $this->getJson('/api/v1/driver/deliveries?state=nope')->assertJsonValidationErrors('state');
    }

    public function test_the_driver_rates_the_client_once(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);
        $this->act($delivery, 'rating', ['score' => 5])->assertConflict()->assertJsonPath('code', 'rating_unavailable');

        $this->act($delivery, 'deliver', $this->proof())->assertOk();
        $this->act($delivery, 'rating', ['score' => 6])->assertJsonValidationErrors('score');
        $this->act($delivery, 'rating', ['score' => 3, 'comment' => 'Absent'])->assertOk()->assertJsonPath('data.my_rating', 3);
        $this->act($delivery, 'rating', ['score' => 5])->assertConflict()->assertJsonPath('code', 'already_rated');

        // Les deux notes sont indépendantes, et le client ne voit pas celle du livreur.
        Sanctum::actingAs($delivery->client);
        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")
            ->assertJsonPath('data.my_rating', null)->assertJsonPath('data.driver.rating', null);
        $this->postJson("/api/v1/client/deliveries/{$delivery->id}/rating", ['score' => 4])->assertJsonPath('data.my_rating', 4);
    }
}
