<?php

namespace Tests\Feature\Negotiation;

use App\Enums\BlockReason;
use App\Enums\Vehicle;
use App\Events\DeliveryRequested;
use App\Jobs\BroadcastDelivery;
use App\Models\Delivery;
use App\Services\AccountBlocking;
use App\Services\Negotiation\Matching;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Queue;
use Laravel\Sanctum\Sanctum;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class MatchingTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
    }

    private function wave(Delivery $delivery, int $wave = 0): void
    {
        app(Matching::class)->broadcast($delivery, $wave);
    }

    /** @return list<int> */
    private function reached(Delivery $delivery): array
    {
        return $delivery->broadcasts()->orderBy('id')->pluck('driver_id')->all();
    }

    public function test_only_eligible_drivers_receive_the_request(): void
    {
        $eligible = $this->onlineDriver();
        $this->onlineDriver(credit: 400);
        $this->onlineDriver(km: 2.5);
        $this->onlineDriver()->driverProfile->update(['is_online' => false]);
        $this->onlineDriver()->driverProfile->update(['located_at' => now()->subMinutes(3)]);
        $this->onlineDriver()->driverProfile->update(['vehicle' => Vehicle::Car]);
        app(AccountBlocking::class)->block($this->onlineDriver(), BlockReason::Fraud);
        $delivery = $this->newDelivery();

        $this->wave($delivery);

        $this->assertSame([$eligible->id], $this->reached($delivery));
    }

    public function test_a_driver_already_on_a_delivery_receives_nothing(): void
    {
        $driver = $this->onlineDriver();
        $this->newDelivery()->forceFill(['driver_id' => $driver->id, 'status' => 'accepted', 'final_price' => 2000])->save();
        $delivery = $this->newDelivery();

        $this->wave($delivery);

        $this->assertSame([], $this->reached($delivery));
    }

    public function test_the_five_nearest_drivers_come_first_then_the_others(): void
    {
        $drivers = collect([1.5, 0.2, 0.8, 1.2, 0.5, 1.0, 1.8])->mapWithKeys(fn ($km) => [(string) $km => $this->onlineDriver($km)->id]);
        $delivery = $this->newDelivery();

        $this->wave($delivery);
        $this->assertSame([$drivers['0.2'], $drivers['0.5'], $drivers['0.8'], $drivers['1'], $drivers['1.2']], $this->reached($delivery));
        Queue::assertPushed(BroadcastDelivery::class, fn ($job) => $job->wave === 1 && $job->delay == 20);

        $this->wave($delivery, 1);
        $this->assertSame([$drivers['1.5'], $drivers['1.8']], array_slice($this->reached($delivery), 5));
    }

    public function test_the_radius_grows_up_to_its_limit(): void
    {
        $far = $this->onlineDriver(km: 3.5);
        $this->onlineDriver(km: 6);
        $delivery = $this->newDelivery();

        $this->wave($delivery, 1);
        $this->assertSame([], $this->reached($delivery));
        $this->wave($delivery, 2);
        $this->wave($delivery, 10);

        $this->assertSame([$far->id], $this->reached($delivery));
    }

    public function test_an_urgent_request_reaches_everyone_nearby_at_once(): void
    {
        foreach (range(1, 7) as $i) {
            $this->onlineDriver($i / 10);
        }
        $delivery = $this->newDelivery(data: ['mode' => 'urgent', 'price' => 2850]);

        $this->wave($delivery);

        $this->assertCount(7, $this->reached($delivery));
    }

    public function test_broadcasting_stops_once_a_driver_answers(): void
    {
        $driver = $this->onlineDriver();
        $delivery = $this->newDelivery();
        $this->wave($delivery);
        $this->offer($driver, $delivery, 2000)->assertCreated();
        $this->onlineDriver();

        $this->wave($delivery->refresh(), 1);

        $this->assertCount(1, $this->reached($delivery));
    }

    public function test_broadcasting_resumes_when_the_only_answer_is_withdrawn(): void
    {
        $driver = $this->onlineDriver();
        $delivery = $this->newDelivery();
        $elsewhere = $this->newDelivery();
        $this->wave($delivery);
        $this->wave($elsewhere);
        $this->offer($driver, $delivery, 2000);
        $this->wave($delivery, 1);
        Queue::assertPushed(BroadcastDelivery::class, fn ($job) => $job->deliveryId === $delivery->id && $job->wave === 2);

        $this->choose($elsewhere, $this->offer($driver, $elsewhere, 2000)->json('data.id'))->assertOk();
        $next = $this->onlineDriver();
        $this->wave($delivery, 2);

        $this->assertSame([$driver->id, $next->id], $this->reached($delivery));
    }

    public function test_each_driver_is_notified_on_their_own_channel(): void
    {
        Event::fake([DeliveryRequested::class]);
        $driver = $this->onlineDriver();
        $delivery = $this->newDelivery();

        $this->wave($delivery);

        Event::assertDispatched(DeliveryRequested::class, fn ($event) => $event->broadcastOn()->name === "private-user.{$driver->id}");
    }

    public function test_the_driver_lists_nearest_requests_without_personal_data(): void
    {
        $driver = $this->onlineDriver();
        $near = $this->newDelivery();
        $far = $this->newDelivery();
        $far->update(['pickup_lat' => 5.31]);
        $this->wave($far);
        $this->wave($near);
        $this->newDelivery(); // jamais diffusée à ce livreur
        Sanctum::actingAs($driver);

        $response = $this->getJson('/api/v1/driver/requests')->assertOk()
            ->assertJsonPath('data.*.id', [$near->id, $far->id])
            ->assertJsonPath('data.0.price', 2000)
            ->assertJsonPath('data.0.recommended_price', 2200)
            ->assertJsonPath('data.0.mode.minutes', 60)
            ->assertJsonPath('data.0.counters_left', 3);

        $this->assertEqualsWithDelta(650, $response->json('data.0.pickup_distance_m'), 10);
        $this->assertStringNotContainsString('0501020304', $response->getContent());
        $this->assertStringNotContainsString('Awa', $response->getContent());

        $this->travel(91)->seconds();
        $this->getJson('/api/v1/driver/requests')->assertJsonCount(0, 'data');
    }
}
