<?php

namespace Tests\Feature\Admin;

use App\Enums\AccountStatus;
use App\Enums\DocumentStatus;
use App\Enums\StaffRole;
use App\Models\AuditLog;
use App\Models\Staff;
use App\Models\User;
use App\Services\DriverCredit;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class BackOfficeTest extends TestCase
{
    use RefreshDatabase;

    private function actAs(StaffRole $role): Staff
    {
        $staff = Staff::factory()->role($role)->create();
        Sanctum::actingAs($staff, [], 'staff');

        return $staff;
    }

    private function recharge(array $data)
    {
        return $this->postJson('/api/v1/admin/recharges', ['reference' => (string) Str::uuid(), ...$data]);
    }

    public function test_driver_files_are_listed_and_searched(): void
    {
        $waiting = User::factory()->driver()->withDocuments()->pendingReview()->create(['last_name' => 'Diabaté']);
        $active = User::factory()->driver()->withDocuments(DocumentStatus::Approved)->create(['last_name' => 'Yao']);
        User::factory()->create();
        $this->actAs(StaffRole::Operations);

        $this->getJson('/api/v1/admin/drivers')->assertOk()->assertJsonCount(2, 'data');
        $this->getJson('/api/v1/admin/drivers?status=pending_review')->assertJsonPath('data.*.id', [$waiting->id]);
        $this->getJson("/api/v1/admin/drivers/{$active->id}")
            ->assertJsonPath('data.zone_label', config('express.zones')[$active->driverProfile->zone])
            ->assertJsonPath('data.vehicle_label', $active->driverProfile->vehicle->label());
        foreach (['yao', $active->driverProfile->code, substr($active->phone, -8)] as $search) {
            $this->getJson('/api/v1/admin/drivers?q='.urlencode($search))->assertJsonPath('data.*.id', [$active->id]);
        }
        $this->getJson('/api/v1/admin/drivers?q=%25')->assertJsonCount(0, 'data');
        $this->getJson('/api/v1/admin/drivers?status=nope')->assertJsonValidationErrors('status');
    }

    public function test_a_document_is_opened_then_approved(): void
    {
        Storage::fake('local');
        $driver = User::factory()->driver()->withDocuments(DocumentStatus::Approved)->pendingReview()->create();
        $document = $driver->documents()->first();
        $document->update(['status' => DocumentStatus::Pending, 'opened_at' => null]);
        Storage::disk('local')->put($document->path, 'image');
        $staff = $this->actAs(StaffRole::Operations);
        $url = "/api/v1/admin/drivers/{$driver->id}/documents/{$document->type->value}";

        $this->getJson("/api/v1/admin/drivers/{$driver->id}")->assertOk()
            ->assertJsonCount(5, 'data.documents')->assertJsonPath('data.documents.0.opened_at', null);
        $this->postJson("{$url}/approve")->assertConflict()->assertJsonPath('code', 'document_not_opened');

        $this->get($url)->assertOk()->assertHeader('X-Content-Type-Options', 'nosniff')->assertStreamedContent('image');
        $this->postJson("{$url}/approve")->assertOk()->assertJsonPath('data.status', 'active');

        $this->assertSame(AccountStatus::Active, $driver->refresh()->status);
        $this->assertSame($staff->id, AuditLog::where('action', 'document.approved')->sole()->actor_id);
        $this->assertSame($staff->id, AuditLog::where('action', 'document.opened')->sole()->actor_id);
    }

    public function test_a_document_is_rejected_with_a_reason(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $driver->documents()->update(['opened_at' => now()]);
        $this->actAs(StaffRole::Operations);
        $url = "/api/v1/admin/drivers/{$driver->id}/documents/insurance/reject";

        $this->postJson($url)->assertJsonValidationErrors('reason');
        $this->postJson($url, ['reason' => 'Photo floue'])->assertOk();

        $this->assertSame('Photo floue', $driver->documents()->where('type', 'insurance')->value('rejection_reason'));
    }

    public function test_identity_documents_are_reserved_to_reviewers(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();

        foreach ([StaffRole::Support, StaffRole::Finance] as $role) {
            $this->actAs($role);
            $this->getJson("/api/v1/admin/drivers/{$driver->id}")->assertForbidden();
            $this->getJson("/api/v1/admin/drivers/{$driver->id}/documents/identity")->assertForbidden();
            $this->postJson("/api/v1/admin/drivers/{$driver->id}/documents/identity/approve")->assertForbidden();
            $this->postJson("/api/v1/admin/drivers/{$driver->id}/block", ['reason' => 'fraud'])->assertForbidden();
        }
    }

    public function test_a_recharge_is_saved_once_even_if_sent_twice(): void
    {
        $driver = User::factory()->driver()->create();
        $code = $driver->driverProfile->code;
        $staff = $this->actAs(StaffRole::Finance);

        $this->getJson("/api/v1/admin/recharges/driver/{$code}")->assertOk()
            ->assertExactJson(['data' => ['code' => $code, 'name' => $driver->shortName(), 'status' => 'active', 'balance' => 0]]);

        $data = ['code' => strtolower($code), 'amount' => 10000, 'reference' => (string) Str::uuid()];
        $this->recharge($data)->assertCreated()->assertJsonPath('data.amount', 10000)
            ->assertJsonPath('data.bonus', 1000)->assertJsonPath('data.balance', 11000);
        $this->recharge($data)->assertOk()->assertJsonPath('data.amount', 10000)
            ->assertJsonPath('data.bonus', 1000)->assertJsonPath('data.balance', 11000);

        $this->assertSame(11000, app(DriverCredit::class)->balance($driver));
        $this->assertSame([$staff->id, $staff->id], $driver->creditTransactions()->pluck('staff_id')->all());
        $this->assertSame($staff->id, AuditLog::where('action', 'credit.recharged')->sole()->actor_id);

        $this->recharge([...$data, 'amount' => 5000])->assertConflict()->assertJsonPath('code', 'reference_reused');
    }

    public function test_an_invalid_recharge_is_refused(): void
    {
        $code = User::factory()->driver()->create()->driverProfile->code;
        $this->actAs(StaffRole::Finance);

        foreach ([0, -500, 'abc', 12.5, 2000000] as $amount) {
            $this->recharge(['code' => $code, 'amount' => $amount])->assertJsonValidationErrors('amount');
        }
        $this->recharge(['code' => 'ZZ-0000', 'amount' => 500])->assertNotFound();
        $this->postJson('/api/v1/admin/recharges', ['code' => $code, 'amount' => 500])->assertJsonValidationErrors('reference');

        $this->actAs(StaffRole::Support);
        $this->recharge(['code' => $code, 'amount' => 500])->assertForbidden();
        $this->assertDatabaseCount('credit_transactions', 0);
    }

    public function test_recharges_are_listed_with_their_author(): void
    {
        $driver = User::factory()->driver()->create();
        $staff = $this->actAs(StaffRole::Finance);
        $this->recharge(['code' => $driver->driverProfile->code, 'amount' => 10000]);

        $this->getJson('/api/v1/admin/recharges')->assertOk()->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.amount', 10000)
            ->assertJsonPath('data.0.driver.code', $driver->driverProfile->code)
            ->assertJsonPath('data.0.staff', $staff->fullName());
    }

    public function test_support_blocks_and_unblocks_a_client(): void
    {
        $client = User::factory()->create();
        $driver = User::factory()->driver()->create();
        $staff = $this->actAs(StaffRole::Support);

        $this->postJson("/api/v1/admin/clients/{$client->id}/block", ['note' => 'x'])->assertJsonValidationErrors('reason');
        $this->postJson("/api/v1/admin/clients/{$client->id}/block", ['reason' => 'non_payment', 'note' => 'Deux courses'])
            ->assertOk()->assertJsonPath('data.status', 'blocked')->assertJsonPath('data.block.note', 'Deux courses');
        $this->assertSame($staff->id, AuditLog::where('action', 'account.blocked')->sole()->actor_id);
        $this->getJson('/api/v1/admin/clients?status=blocked')->assertJsonPath('data.*.id', [$client->id]);

        $this->postJson("/api/v1/admin/clients/{$client->id}/unblock")->assertOk()->assertJsonPath('data.status', 'active');
        $this->postJson("/api/v1/admin/clients/{$client->id}/unblock")->assertConflict()->assertJsonPath('code', 'not_blocked');

        // Un livreur ne se bloque pas par la route des clients.
        $this->postJson("/api/v1/admin/clients/{$driver->id}/block", ['reason' => 'fraud'])->assertNotFound();
    }

    public function test_operations_block_a_driver(): void
    {
        $driver = User::factory()->driver()->withDocuments(DocumentStatus::Approved)->create();
        $this->actAs(StaffRole::Operations);

        $this->postJson("/api/v1/admin/drivers/{$driver->id}/block", ['reason' => 'fraud'])->assertOk()->assertJsonPath('data.status', 'blocked');
        $this->postJson("/api/v1/admin/drivers/{$driver->id}/unblock")->assertOk()->assertJsonPath('data.status', 'active');
    }

    public function test_every_route_requires_a_staff_session(): void
    {
        foreach (['me', 'staff', 'roles', 'drivers', 'clients', 'recharges', 'audit-logs'] as $path) {
            $this->getJson("/api/v1/admin/{$path}")->assertUnauthorized();
        }
    }
}
