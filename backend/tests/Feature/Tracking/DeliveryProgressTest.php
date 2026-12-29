<?php

namespace Tests\Feature\Tracking;

use App\Enums\BlockReason;
use App\Enums\DeliveryStatus;
use App\Events\DriverMoved;
use App\Jobs\SendSms;
use App\Models\User;
use App\Services\AccountBlocking;
use App\Services\DriverCredit;
use App\Services\Negotiation\Matching;
use App\Services\Settings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class DeliveryProgressTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
        Storage::fake('local');
    }

    private function balance(User $driver): int
    {
        return app(DriverCredit::class)->balance($driver);
    }

    public function test_the_driver_goes_through_each_step(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);

        $this->assertSame(
            ['requested', 'negotiating', 'accepted', 'to_pickup', 'picked_up', 'delivering', 'delivered'],
            $delivery->statusChanges()->pluck('status')->map->value->all(),
        );
        $this->assertNotNull($delivery->delivered_at);
    }

    public function test_steps_cannot_be_skipped(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Accepted);

        $this->act($delivery, 'pickup')->assertConflict()->assertJsonPath('code', 'invalid_step');
        $this->act($delivery, 'deliver', $this->proof())->assertConflict()->assertJsonPath('code', 'invalid_step');
    }

    public function test_another_driver_cannot_act(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Accepted);
        Sanctum::actingAs($this->onlineDriver());

        $this->postJson("/api/v1/driver/deliveries/{$delivery->id}/start")->assertNotFound();
    }

    public function test_the_fee_is_deducted_once_on_delivery(): void
    {
        $driver = $this->onlineDriver(credit: 5000);
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering, $driver);
        $this->assertSame(5000, $this->balance($driver));

        $this->act($delivery, 'deliver', $this->proof())->assertOk()->assertJsonPath('data.fee', 240);
        $this->assertSame(4760, $this->balance($driver)); // 12 % de 2 000 F

        $this->act($delivery, 'deliver', $this->proof())->assertOk(); // Nouvel envoi après une coupure
        $this->assertSame(4760, $this->balance($driver));
    }

    public function test_the_fee_rate_is_fixed_when_the_client_chooses(): void
    {
        $driver = $this->onlineDriver(credit: 5000);
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering, $driver);
        app(Settings::class)->set('fee_pct', 50);

        $this->act($delivery, 'deliver', $this->proof())->assertOk();

        $this->assertSame(4760, $this->balance($driver));
    }

    public function test_the_client_does_not_see_the_fee(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        Sanctum::actingAs($delivery->client);

        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")->assertOk()->assertJsonMissingPath('data.fee');
    }

    public function test_a_driver_under_the_minimum_credit_goes_offline(): void
    {
        $driver = $this->onlineDriver(credit: 600);

        $this->deliveryAt(DeliveryStatus::Delivered, $driver);

        $this->assertSame(360, $this->balance($driver));
        $this->assertFalse($driver->driverProfile->refresh()->is_online);
        Queue::assertPushed(SendSms::class, fn ($job) => $job->phone === $driver->phone && str_contains($job->message, 'Rechargez'));
    }

    public function test_delivery_must_be_confirmed_near_the_destination(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);

        $this->act($delivery, 'deliver', $this->proof(['lat' => 5.3520]))->assertUnprocessable()
            ->assertJsonPath('code', 'too_far')->assertJsonPath('maximum_m', 150);

        $this->assertSame(DeliveryStatus::Delivering, $delivery->refresh()->status);
        $this->assertSame([], Storage::disk('local')->allFiles("deliveries/{$delivery->id}"));
    }

    public function test_the_photo_can_be_made_mandatory(): void
    {
        app(Settings::class)->set('proof_photo', true);
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);
        // L'application du livreur sait à l'avance qu'elle doit demander la photo.
        Sanctum::actingAs($delivery->driver);
        $this->getJson("/api/v1/driver/deliveries/{$delivery->id}")->assertJsonPath('data.requires_photo', true);
        $this->act($delivery, 'deliver', $this->proof(['photo' => null]))->assertJsonValidationErrors('photo');

        $this->act($delivery, 'deliver', $this->proof())->assertOk();
    }

    public function test_only_the_client_can_see_the_photos(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::ToPickup);
        $this->act($delivery, 'pickup', ['photo' => UploadedFile::fake()->image('retrait.jpg')])->assertOk();
        $this->act($delivery, 'depart');
        $this->act($delivery, 'deliver', $this->proof())->assertOk();
        Sanctum::actingAs($delivery->client);

        foreach (['pickup', 'delivery'] as $photo) {
            $this->get("/api/v1/client/deliveries/{$delivery->id}/photos/{$photo}")->assertOk()->assertHeader('Content-Type', 'image/jpeg');
        }

        Sanctum::actingAs(User::factory()->create());
        $this->getJson("/api/v1/client/deliveries/{$delivery->id}/photos/delivery")->assertNotFound();
    }

    public function test_a_missing_photo_is_not_found(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::PickedUp);
        Sanctum::actingAs($delivery->client);

        $this->getJson("/api/v1/client/deliveries/{$delivery->id}/photos/pickup")->assertNotFound();
    }

    public function test_the_optional_code_is_required_when_enabled(): void
    {
        app(Settings::class)->set('proof_code', true);
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);
        $code = $delivery->delivery_code;
        $this->assertMatchesRegularExpression('/^\d{4}$/', $code);
        Queue::assertPushed(SendSms::class, fn ($job) => $job->phone === '+2250501020304' && str_contains($job->message, $code));
        $wrong = $code === '0000' ? '1111' : '0000';

        $response = $this->act($delivery, 'deliver', $this->proof())->assertUnprocessable()->assertJsonPath('code', 'wrong_code');
        $this->assertStringNotContainsString($code, $response->getContent());
        $this->assertStringNotContainsString($code, $this->getJson('/api/v1/driver/deliveries')->getContent());

        Sanctum::actingAs($delivery->client);
        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")->assertJsonPath('data.delivery_code', $code);

        for ($i = 0; $i < 4; $i++) {
            $this->act($delivery, 'deliver', $this->proof(['code' => $wrong]))->assertUnprocessable();
        }
        $this->act($delivery, 'deliver', $this->proof(['code' => $code]))->assertTooManyRequests();
        $this->travel(11)->minutes();
        $this->act($delivery, 'deliver', $this->proof(['code' => $code]))->assertOk();
    }

    public function test_a_driver_stays_busy_until_delivery(): void
    {
        $driver = $this->onlineDriver();
        $this->deliveryAt(DeliveryStatus::Delivering, $driver);
        $next = $this->newDelivery();
        app(Matching::class)->broadcast($next, 0);
        $this->assertDatabaseMissing('delivery_broadcasts', ['delivery_id' => $next->id]);
    }

    public function test_a_driver_blocked_during_a_delivery_can_finish_it_but_not_take_another(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);
        app(AccountBlocking::class)->block($delivery->driver, BlockReason::DocumentsExpired);

        $this->act($delivery, 'deliver', $this->proof())->assertOk();
        $this->getJson('/api/v1/driver/deliveries')->assertOk();

        $this->getJson('/api/v1/driver/requests')->assertForbidden();
        $this->putJson('/api/v1/driver/availability', ['online' => true, 'lat' => 5.3, 'lng' => -4.0])->assertForbidden();
    }

    public function test_a_client_blocked_during_a_delivery_can_still_follow_it(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);
        app(AccountBlocking::class)->block($delivery->client, BlockReason::Behaviour);
        Sanctum::actingAs($delivery->client->refresh());

        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")->assertOk();
        $this->requestDelivery($delivery->client, $this->quoteFor($delivery->client))->assertForbidden();
    }

    public function test_cancelling_is_free_at_every_step(): void
    {
        foreach ([DeliveryStatus::Accepted, DeliveryStatus::ToPickup, DeliveryStatus::PickedUp, DeliveryStatus::Delivering] as $status) {
            foreach (['client', 'driver'] as $side) {
                $driver = $this->onlineDriver();
                $delivery = $this->deliveryAt($status, $driver);
                Sanctum::actingAs($delivery->{$side});
                $url = "/api/v1/{$side}/deliveries/{$delivery->id}/cancel";

                $this->postJson($url)->assertJsonValidationErrors('reason');
                $this->postJson($url, ['reason' => 'Imprévu'])->assertOk()->assertJsonPath('data.status', 'cancelled');

                $this->assertSame(5000, $this->balance($driver), "{$side} à l'étape {$status->value}");
                $driver->driverProfile->update(['is_online' => false]);
            }
        }
    }

    public function test_a_finished_delivery_cannot_be_cancelled(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);

        $this->act($delivery, 'cancel', ['reason' => 'x'])->assertConflict()->assertJsonPath('code', 'already_delivered');
    }

    public function test_the_client_follows_the_driver_during_the_delivery_only(): void
    {
        Event::fake([DriverMoved::class]);
        $delivery = $this->deliveryAt(DeliveryStatus::ToPickup);
        Sanctum::actingAs($delivery->driver);
        $this->putJson('/api/v1/driver/location', ['lat' => 5.34, 'lng' => -4.0])->assertNoContent();

        Event::assertDispatched(DriverMoved::class, fn ($event) => $event->broadcastOn()->name === "private-user.{$delivery->client_id}"
            && Arr::except($event->broadcastWith(), 'eta_s') === ['id' => $delivery->id, 'lat' => 5.34, 'lng' => -4.0]
            && $event->broadcastWith()['eta_s'] > 0);
        Sanctum::actingAs($delivery->client);
        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")
            ->assertJsonPath('data.driver.position.lat', 5.34)->assertJsonPath('data.driver.phone', $delivery->driver->phone);

        $this->act($delivery, 'cancel', ['reason' => 'Panne']);
        $this->putJson('/api/v1/driver/location', ['lat' => 5.35, 'lng' => -4.0]);
        Event::assertDispatchedTimes(DriverMoved::class, 1);
        Sanctum::actingAs($delivery->client);
        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")
            ->assertJsonPath('data.driver.position', null)->assertJsonPath('data.driver.phone', null);
    }

    public function test_the_driver_loses_access_to_contacts_after_delivery(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        Sanctum::actingAs($delivery->driver);

        $this->getJson('/api/v1/driver/deliveries')->assertJsonPath('data.0.recipient', null)->assertJsonPath('data.0.client.phone', null);
    }
}
