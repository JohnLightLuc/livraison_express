<?php

namespace Tests\Feature\Admin;

use App\Enums\DeliveryStatus;
use App\Enums\DisputeCategory;
use App\Enums\DisputeParty;
use App\Enums\StaffRole;
use App\Models\AuditLog;
use App\Models\Delivery;
use App\Models\Dispute;
use App\Models\Staff;
use App\Services\PrivateFiles;
use App\Services\Tracking\Disputes;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use PHPUnit\Framework\Attributes\TestWith;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class OrdersTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');
    }

    private function actAs(StaffRole $role = StaffRole::Support): void
    {
        Sanctum::actingAs(Staff::factory()->role($role)->create(), [], 'staff');
    }

    private function dispute(): Delivery
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);

        return app(Disputes::class)->open($delivery, DisputeParty::Client, $delivery->client, DisputeCategory::Damaged, 'Carton ouvert');
    }

    public function test_deliveries_are_listed_and_filtered(): void
    {
        $delivered = $this->deliveryAt(DeliveryStatus::Delivered);
        $delivered->client->update(['first_name' => 'Fatou', 'last_name' => 'Bamba']);
        $ongoing = $this->deliveryAt(DeliveryStatus::PickedUp);
        $ongoing->update(['dropoff_address' => 'Riviera Golf']);
        $old = $this->deliveryAt(DeliveryStatus::Delivered);
        $old->forceFill(['created_at' => now()->subDays(10)])->save();
        $this->actAs();

        $ids = fn (string $query) => $this->getJson("/api/v1/admin/deliveries?{$query}")->assertOk()->json('data.*.id');

        $this->assertEqualsCanonicalizing([$ongoing->id, $delivered->id, $old->id], $ids(''));
        $this->assertSame([$ongoing->id], $ids('state=ongoing'));
        $this->assertEqualsCanonicalizing([$delivered->id, $old->id], $ids('state=delivered'));
        $this->assertSame([], $ids('state=disputed'));
        $this->assertSame([$delivered->id], $ids('q=bamba'));
        $this->assertSame([$ongoing->id], $ids('q=golf'));
        $this->assertSame([$delivered->id], $ids('q='.urlencode(substr($delivered->client->phone, 4))));
        $this->assertSame([$ongoing->id], $ids('q='.$ongoing->driver->driverProfile->code));
        $this->assertSame([$old->id], $ids('to='.now()->subDays(9)->toDateString()));
        $this->assertNotContains($old->id, $ids('from='.now()->toDateString()));
        $this->getJson('/api/v1/admin/deliveries?state=nope')->assertUnprocessable();
    }

    public function test_the_order_file_shows_everything_needed_to_help(): void
    {
        $delivery = $this->dispute();
        $delivery->quote->update(['breakdown' => ['trip' => 1560, 'surge_pct' => 15, 'settings' => ['fee_pct' => 12]]]);
        $this->actAs();

        $file = $this->getJson("/api/v1/admin/deliveries/{$delivery->id}")->assertOk()
            ->assertJsonPath('data.client.phone', $delivery->client->phone)
            ->assertJsonPath('data.driver.phone', $delivery->driver->phone)
            ->assertJsonPath('data.recipient.phone', $delivery->recipient_phone)
            ->assertJsonPath('data.recommended_price', $delivery->recommended_price)
            ->assertJsonPath('data.photos', ['pickup' => false, 'delivery' => true])
            ->assertJsonPath('data.disputes.0.category_label', 'Colis abîmé')
            ->assertJsonPath('data.disputes.0.opened_by_label', 'Client')
            ->assertJsonPath('data.disputes.0.resolved_at', null);

        $this->assertSame('En litige', collect($file->json('data.timeline'))->last()['label']);
        $this->assertSame($delivery->final_price, $file->json('data.offers.0.price'));
        $this->assertArrayHasKey('surge_pct', $file->json('data.price_details'));
        $this->assertArrayNotHasKey('settings', $file->json('data.price_details'));
        $this->assertStringNotContainsString('tracking_token', $file->content());
        $this->getJson('/api/v1/admin/deliveries/01ARZ3NDEKTSV4RRFFQ69G5FAV')->assertNotFound();
    }

    public function test_a_proof_photo_is_shown(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        app(PrivateFiles::class)->disk()->put('preuve.jpg', 'image');
        $delivery->update(['delivery_photo_path' => 'preuve.jpg']);
        $this->actAs();

        $this->get("/api/v1/admin/deliveries/{$delivery->id}/photos/delivery")->assertOk()->assertHeader('Content-Type', 'image/jpeg');
        $this->get("/api/v1/admin/deliveries/{$delivery->id}/photos/pickup", ['Accept' => 'application/json'])->assertNotFound();
    }

    public function test_support_resolves_a_dispute(): void
    {
        $delivery = $this->dispute();
        $this->actAs();

        $this->getJson('/api/v1/admin/disputes?status=open')->assertOk()->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.description', 'Carton ouvert')->assertJsonPath('data.0.delivery.id', $delivery->id);
        $this->getJson('/api/v1/admin/disputes?status=resolved')->assertJsonCount(0, 'data');

        $id = Dispute::sole()->id;
        $this->postJson("/api/v1/admin/disputes/{$id}/resolve")->assertJsonValidationErrors('resolution');
        $this->postJson("/api/v1/admin/disputes/{$id}/resolve", ['resolution' => 'Colis remplacé'])->assertOk()
            ->assertJsonPath('data.resolution', 'Colis remplacé');

        $this->assertSame(DeliveryStatus::Delivered, $delivery->refresh()->status);
        $this->assertNotNull(AuditLog::where('action', 'dispute.resolved')->sole()->actor_id);
        $this->postJson("/api/v1/admin/disputes/{$id}/resolve", ['resolution' => 'Encore'])->assertConflict()->assertJsonPath('code', 'already_resolved');
        $this->getJson('/api/v1/admin/disputes?status=resolved')->assertJsonCount(1, 'data');
    }

    #[TestWith([StaffRole::Operations, true])]
    #[TestWith([StaffRole::Support, true])]
    #[TestWith([StaffRole::Finance, false])]
    public function test_finance_reads_orders_but_does_not_resolve_disputes(StaffRole $role, bool $allowed): void
    {
        $delivery = $this->dispute();
        $this->actAs($role);

        $this->getJson("/api/v1/admin/deliveries/{$delivery->id}")->assertOk();
        $this->getJson('/api/v1/admin/disputes')->assertStatus($allowed ? 200 : 403);
        $this->postJson('/api/v1/admin/disputes/'.Dispute::sole()->id.'/resolve', ['resolution' => 'Non'])->assertStatus($allowed ? 200 : 403);
    }
}
