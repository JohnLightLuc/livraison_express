<?php

namespace Tests\Feature\Admin;

use App\Enums\DeliveryStatus;
use App\Enums\Permission;
use App\Enums\StaffRole;
use App\Models\Staff;
use App\Models\User;
use App\Services\DriverCredit;
use App\Services\Staff\RolePermissions;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class AccountActivityTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');
    }

    private function actAs(StaffRole $role): Staff
    {
        $staff = Staff::factory()->role($role)->create();
        Sanctum::actingAs($staff, [], 'staff');

        return $staff;
    }

    public function test_the_driver_file_sums_up_the_activity(): void
    {
        $driver = $this->onlineDriver();
        $this->deliveryAt(DeliveryStatus::Delivered, $driver)->update(['rating' => 4, 'rated_at' => now()]);
        $this->deliveryAt(DeliveryStatus::Delivered, $driver)->update(['rating' => 5, 'rated_at' => now()]);
        $this->deliveryAt(DeliveryStatus::Delivered, $driver)->update(['delivered_at' => now()->subDays(40)]);
        $this->act($this->deliveryAt(DeliveryStatus::Accepted, $driver), 'cancel', ['reason' => 'Panne'])->assertOk();
        $this->actAs(StaffRole::Operations);

        $this->getJson("/api/v1/admin/drivers/{$driver->id}")->assertOk()->assertJsonPath('data.activity', [
            'credit' => 5000 - 3 * 240,
            'min_credit' => 500,
            'is_online' => true,
            'rating' => 4.5,
            'ratings_count' => 2,
            'deliveries_count' => 3,
            'last_30_days' => ['deliveries' => 2, 'cash' => 4000, 'fees' => 480, 'net' => 3520, 'cancelled' => 1],
        ]);
        // La liste reste légère.
        $this->getJson('/api/v1/admin/drivers')->assertJsonMissingPath('data.0.activity');
    }

    public function test_a_new_driver_has_an_empty_activity(): void
    {
        $driver = User::factory()->driver()->create();
        $this->actAs(StaffRole::Operations);

        $this->getJson("/api/v1/admin/drivers/{$driver->id}")->assertOk()
            ->assertJsonPath('data.activity.credit', 0)->assertJsonPath('data.activity.rating', null)
            ->assertJsonPath('data.activity.last_30_days', ['deliveries' => 0, 'cash' => 0, 'fees' => 0, 'net' => 0, 'cancelled' => 0]);
    }

    public function test_credit_movements_show_their_author_and_reason(): void
    {
        $driver = User::factory()->driver()->create();
        app(DriverCredit::class)->recharge(User::factory()->driver()->create(), 500);
        $staff = $this->actAs(StaffRole::Admin);
        $recharge = app(DriverCredit::class)->recharge($driver, 2000, $staff);
        app(DriverCredit::class)->correct($recharge, 'Mauvais livreur', $staff);

        $this->getJson("/api/v1/admin/drivers/{$driver->id}/transactions")->assertOk()->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.type', 'correction')->assertJsonPath('data.0.label', 'Recharge annulée')
            ->assertJsonPath('data.0.amount', -2000)->assertJsonPath('data.0.reason', 'Mauvais livreur')
            ->assertJsonPath('data.0.staff', $staff->fullName())
            ->assertJsonPath('data.1.amount', 2000)->assertJsonPath('meta.total', 2);
    }

    public function test_deliveries_are_listed_without_phone_numbers(): void
    {
        $driver = $this->onlineDriver();
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered, $driver);
        $delivery->update(['rating' => 2, 'rating_comment' => 'En retard', 'rated_at' => now()]);
        $this->deliveryAt(DeliveryStatus::Accepted);
        $this->actAs(StaffRole::Operations);

        $response = $this->getJson("/api/v1/admin/drivers/{$driver->id}/deliveries")->assertOk()->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $delivery->id)->assertJsonPath('data.0.status_label', 'Livrée')
            ->assertJsonPath('data.0.client', ['id' => $delivery->client_id, 'name' => $delivery->client->shortName()])
            ->assertJsonPath('data.0.price', 2000)->assertJsonPath('data.0.fee', 240)
            ->assertJsonPath('data.0.rating', 2)->assertJsonPath('data.0.rating_comment', 'En retard');

        $this->assertStringNotContainsString(substr($delivery->recipient_phone, 4), $response->getContent());
        $this->assertStringNotContainsString(substr($delivery->client->phone, 4), $response->getContent());
    }

    public function test_the_client_file_sums_up_the_activity(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        $delivery->update(['client_rating' => 4, 'client_rating_comment' => 'Aimable', 'client_rated_at' => now()]);
        $client = $delivery->client;
        $cancelled = $this->newDelivery($client);
        $this->postJson("/api/v1/client/deliveries/{$cancelled->id}/cancel")->assertOk();
        $this->actAs(StaffRole::Support);

        $this->getJson("/api/v1/admin/clients/{$client->id}")->assertOk()
            ->assertJsonPath('data.id', $client->id)->assertJsonPath('data.phone', $client->phone)
            ->assertJsonPath('data.activity', [
                'rating' => 4,
                'ratings_count' => 1,
                'deliveries_count' => 1,
                'last_30_days' => ['requests' => 2, 'deliveries' => 1, 'spent' => 2000, 'cancelled' => 1],
            ]);

        $response = $this->getJson("/api/v1/admin/clients/{$client->id}/deliveries")->assertOk()->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.driver', null)->assertJsonPath('data.0.price', null)->assertJsonPath('data.0.cancelled_by', 'client')
            ->assertJsonPath('data.1.driver', ['id' => $delivery->driver_id, 'name' => $delivery->driver->shortName()])
            ->assertJsonPath('data.1.client_rating', 4)->assertJsonPath('data.1.client_rating_comment', 'Aimable');
        $this->assertStringNotContainsString(substr($delivery->recipient_phone, 4), $response->getContent());
    }

    public function test_the_client_file_is_protected(): void
    {
        $client = User::factory()->create();
        $driver = User::factory()->driver()->create();

        $this->actAs(StaffRole::Finance);
        $this->getJson("/api/v1/admin/clients/{$client->id}")->assertForbidden();

        app(RolePermissions::class)->update(StaffRole::Support, [Permission::BlockClients]);
        $this->actAs(StaffRole::Support);
        $this->getJson("/api/v1/admin/clients/{$client->id}")->assertOk()
            ->assertJsonPath('data.activity.rating', null)->assertJsonPath('data.activity.last_30_days.spent', 0);
        $this->getJson("/api/v1/admin/clients/{$client->id}/deliveries")->assertForbidden();
        $this->getJson("/api/v1/admin/clients/{$driver->id}")->assertNotFound();
    }

    public function test_access_follows_the_permissions(): void
    {
        $driver = User::factory()->driver()->create();
        $client = User::factory()->create();

        $this->actAs(StaffRole::Support);
        foreach (['transactions', 'deliveries'] as $list) {
            $this->getJson("/api/v1/admin/drivers/{$driver->id}/{$list}")->assertForbidden();
        }

        app(RolePermissions::class)->update(StaffRole::Operations, [Permission::ReviewDrivers]);
        $this->actAs(StaffRole::Operations);
        $this->getJson("/api/v1/admin/drivers/{$driver->id}/transactions")->assertOk();
        $this->getJson("/api/v1/admin/drivers/{$driver->id}/deliveries")->assertForbidden();
        $this->getJson("/api/v1/admin/drivers/{$client->id}/transactions")->assertNotFound();
    }
}
