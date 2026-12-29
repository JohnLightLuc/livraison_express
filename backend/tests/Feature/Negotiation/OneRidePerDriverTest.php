<?php

namespace Tests\Feature\Negotiation;

use App\Enums\DeliveryStatus;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

/** Une course ne peut jamais être donnée à un livreur qui en a déjà une. */
class OneRidePerDriverTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
        Storage::fake('local');
    }

    public function test_the_database_refuses_a_second_ongoing_ride_for_the_same_driver(): void
    {
        $first = $this->deliveryAt(DeliveryStatus::ToPickup);
        $second = $this->deliveryAt(DeliveryStatus::Accepted);

        // Écriture qui contournerait les verrous du code : la base la refuse.
        $this->expectException(QueryException::class);
        $second->forceFill(['driver_id' => $first->driver_id])->save();
    }

    public function test_a_delivered_ride_frees_the_driver_for_the_next_one(): void
    {
        $done = $this->deliveryAt(DeliveryStatus::Delivered);
        $next = $this->deliveryAt(DeliveryStatus::ToPickup, $done->driver);

        $this->assertSame($done->driver_id, $next->driver_id);
    }
}
