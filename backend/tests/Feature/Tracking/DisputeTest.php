<?php

namespace Tests\Feature\Tracking;

use App\Enums\DeliveryStatus;
use App\Models\AuditLog;
use App\Models\Dispute;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class DisputeTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    private const DATA = ['category' => 'extra_charge', 'description' => 'Il a demandé 500 F de plus'];

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
        Storage::fake('local');
    }

    public function test_the_client_opens_a_dispute(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        Sanctum::actingAs($delivery->client);

        $this->postJson("/api/v1/client/deliveries/{$delivery->id}/dispute", self::DATA)->assertOk()
            ->assertJsonPath('data.status', 'disputed')->assertJsonPath('data.dispute.category', 'extra_charge');
        $this->postJson("/api/v1/client/deliveries/{$delivery->id}/dispute", self::DATA)
            ->assertConflict()->assertJsonPath('code', 'dispute_unavailable');

        $this->assertSame($delivery->client_id, Dispute::sole()->user_id);
    }

    public function test_the_driver_opens_a_dispute(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);

        $this->act($delivery, 'dispute', ['category' => 'unpaid', 'description' => 'Pas payé'])->assertOk();

        $this->assertSame('driver', Dispute::sole()->opened_by->value);
    }

    public function test_the_category_and_description_are_required(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);

        $this->act($delivery, 'dispute', ['category' => 'nope'])->assertJsonValidationErrors(['category', 'description']);
    }

    public function test_a_dispute_needs_a_recent_delivery(): void
    {
        $this->act($this->deliveryAt(DeliveryStatus::Delivering), 'dispute', self::DATA)->assertConflict();

        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        $this->travel(73)->hours();
        $this->act($delivery, 'dispute', self::DATA)->assertConflict()->assertJsonPath('code', 'dispute_unavailable');
    }

    public function test_a_stranger_cannot_open_a_dispute(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/v1/client/deliveries/{$delivery->id}/dispute", self::DATA)->assertNotFound();
    }

    public function test_the_support_resolves_a_dispute(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        $this->act($delivery, 'dispute', self::DATA);
        $dispute = Dispute::sole();

        $this->artisan('express:resolve-dispute', ['dispute' => $dispute->id, 'resolution' => 'Remboursé par le livreur'])->assertSuccessful();
        $this->artisan('express:resolve-dispute', ['dispute' => $dispute->id, 'resolution' => 'Encore'])->assertFailed();

        $this->assertSame(DeliveryStatus::Delivered, $delivery->refresh()->status);
        $this->assertSame('Remboursé par le livreur', $dispute->refresh()->resolution);
        $this->assertSame(1, AuditLog::where('action', 'dispute.resolved')->count());
    }
}
