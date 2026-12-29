<?php

namespace Tests\Feature\Negotiation;

use App\Jobs\BroadcastDelivery;
use App\Jobs\ExpireDelivery;
use App\Models\Delivery;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Queue;
use Laravel\Sanctum\Sanctum;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class DeliveryRequestTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
    }

    public function test_a_client_proposes_a_price(): void
    {
        $this->freezeSecond();
        $client = User::factory()->create();

        $this->requestDelivery($client, $this->quoteFor($client))->assertCreated()
            ->assertJsonPath('data.status', 'requested')
            ->assertJsonPath('data.mode', 'standard')
            ->assertJsonPath('data.recommended_price', 2200)
            ->assertJsonPath('data.proposed_price', 2000)
            ->assertJsonPath('data.final_price', null)
            ->assertJsonPath('data.recipient.phone', '+2250501020304')
            ->assertJsonPath('data.offers', [])
            ->assertJsonPath('data.expires_at', now()->addSeconds(90)->toIso8601String());

        $this->assertSame(['requested'], Delivery::sole()->statusChanges()->pluck('status')->map->value->all());
        Queue::assertPushed(BroadcastDelivery::class);
        Queue::assertPushed(ExpireDelivery::class);
    }

    public function test_the_price_must_stay_in_the_range_and_follow_the_step(): void
    {
        $client = User::factory()->create();
        $quote = $this->quoteFor($client);

        foreach ([1500, 3350, 2010] as $price) {
            $this->requestDelivery($client, $quote, ['price' => $price])->assertUnprocessable()
                ->assertJsonPath('code', 'invalid_price')->assertJsonPath('min', 1550)->assertJsonPath('max', 3300);
        }
        $this->requestDelivery($client, $quote, ['price' => 1550])->assertCreated();
    }

    public function test_an_expired_quote_is_refused(): void
    {
        $client = User::factory()->create();

        $this->requestDelivery($client, $this->quoteFor($client, ['expires_at' => now()->subSecond()]))
            ->assertConflict()->assertJsonPath('code', 'quote_expired');
    }

    public function test_a_quote_of_another_client_is_not_found(): void
    {
        $this->requestDelivery(User::factory()->create(), $this->quoteFor(User::factory()->create()))->assertNotFound();
    }

    public function test_a_mode_missing_from_the_quote_is_refused(): void
    {
        $client = User::factory()->create();

        $this->requestDelivery($client, $this->quoteFor($client), ['mode' => 'economy'])
            ->assertUnprocessable()->assertJsonPath('code', 'mode_unavailable');
    }

    public function test_a_quote_cannot_open_two_requests_at_once(): void
    {
        $client = User::factory()->create();
        $quote = $this->quoteFor($client);
        $this->requestDelivery($client, $quote);

        $this->requestDelivery($client, $quote)->assertConflict()->assertJsonPath('code', 'already_requested');
    }

    public function test_the_client_can_try_again_with_a_better_price_after_expiry(): void
    {
        $client = User::factory()->create();
        $quote = $this->quoteFor($client);
        $first = $this->requestDelivery($client, $quote)->json('data.id');
        $this->travel(91)->seconds();

        $this->requestDelivery($client, $quote, ['price' => 2500])->assertCreated();

        $this->assertSame('expiration', Delivery::find($first)->cancelled_by->value);
    }

    public function test_only_the_client_sees_the_delivery(): void
    {
        $delivery = $this->newDelivery();

        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")->assertOk();
        $this->getJson('/api/v1/client/deliveries')->assertOk()->assertJsonCount(1, 'data')
            ->assertJsonStructure(['data' => [['id', 'status', 'created_at']], 'meta' => ['current_page', 'last_page']]);

        Sanctum::actingAs(User::factory()->create());
        $this->getJson("/api/v1/client/deliveries/{$delivery->id}")->assertNotFound();
        $this->getJson('/api/v1/client/deliveries')->assertJsonCount(0, 'data');
    }

    public function test_a_client_cannot_order_again_while_a_ride_is_ongoing(): void
    {
        $client = User::factory()->create();
        $this->requestDelivery($client, $this->quoteFor($client))->assertCreated();

        $this->getJson('/api/v1/client/deliveries')->assertJsonPath('can_order', false);
        $this->requestDelivery($client, $this->quoteFor($client))->assertConflict()
            ->assertJsonPath('code', 'too_many_active_orders');
    }

    public function test_the_limit_of_ongoing_orders_is_a_setting(): void
    {
        app(\App\Services\Settings::class)->set('max_active_orders', 2);
        $client = User::factory()->create();

        $this->requestDelivery($client, $this->quoteFor($client))->assertCreated();
        $this->getJson('/api/v1/client/deliveries')->assertJsonPath('can_order', true);
        $this->requestDelivery($client, $this->quoteFor($client))->assertCreated();
        $this->requestDelivery($client, $this->quoteFor($client))->assertConflict();
    }

    public function test_an_expired_request_no_longer_blocks_a_new_order(): void
    {
        $client = User::factory()->create();
        $this->requestDelivery($client, $this->quoteFor($client))->assertCreated();

        $this->travel(10)->minutes();
        $this->requestDelivery($client, $this->quoteFor($client))->assertCreated();
    }
}
