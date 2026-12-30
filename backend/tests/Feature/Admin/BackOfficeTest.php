<?php

namespace Tests\Feature\Admin;

use App\Enums\AccountStatus;
use App\Enums\DocumentStatus;
use App\Enums\PaymentStatus;
use App\Enums\StaffRole;
use App\Jobs\SendSms;
use App\Models\AuditLog;
use App\Models\Payment;
use App\Models\Staff;
use App\Models\User;
use App\Services\DriverCredit;
use App\Services\Payments\Payments;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Queue;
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
        return $this->postJson('/api/v1/admin/recharges', ['reference' => (string) Str::uuid(), 'deposit_reference' => Str::random(12), ...$data]);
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

        $data = ['code' => strtolower($code), 'amount' => 10000, 'reference' => (string) Str::uuid(), 'deposit_reference' => 'mp 2612.1030-a7'];
        $this->recharge($data)->assertCreated()->assertJsonPath('data.amount', 10000)
            ->assertJsonPath('data.bonus', 1000)->assertJsonPath('data.balance', 11000);
        $this->recharge($data)->assertOk()->assertJsonPath('data.amount', 10000)
            ->assertJsonPath('data.bonus', 1000)->assertJsonPath('data.balance', 11000);

        $this->assertSame(11000, app(DriverCredit::class)->balance($driver));
        $this->assertSame([$staff->id, $staff->id], $driver->creditTransactions()->pluck('staff_id')->all());
        $this->assertSame($staff->id, AuditLog::where('action', 'credit.recharged')->sole()->actor_id);

        $this->recharge([...$data, 'amount' => 5000])->assertConflict()->assertJsonPath('code', 'reference_reused');
    }

    public function test_a_deposit_is_credited_only_once(): void
    {
        [$driver, $other] = User::factory()->driver()->count(2)->create();
        $this->actAs(StaffRole::Admin);
        $deposit = ['amount' => 5000, 'deposit_reference' => 'mp 2612.1030'];

        $id = $this->recharge(['code' => $driver->driverProfile->code, ...$deposit])->assertCreated()
            ->assertJsonPath('data.deposit_reference', 'MP2612.1030')->json('data.id');
        foreach ([$driver, $other] as $target) {
            $this->recharge(['code' => $target->driverProfile->code, ...$deposit, 'deposit_reference' => 'MP2612.1030'])
                ->assertConflict()->assertJsonPath('code', 'deposit_reused')
                ->assertJsonPath('message', fn (string $message) => str_contains($message, $driver->driverProfile->code));
        }
        $this->assertSame('MP2612.1030', AuditLog::where('action', 'credit.recharged')->sole()->properties['deposit']);

        // Crédité au mauvais livreur : une fois la recharge annulée, le même dépôt se ressaisit.
        $this->postJson("/api/v1/admin/recharges/{$id}/correct", ['reason' => 'Mauvais livreur'])->assertOk();
        $this->recharge(['code' => $other->driverProfile->code, ...$deposit])->assertCreated();
        $this->assertSame([0, 5000], [app(DriverCredit::class)->balance($driver), app(DriverCredit::class)->balance($other)]);
    }

    public function test_a_deposit_reference_is_required(): void
    {
        $code = User::factory()->driver()->create()->driverProfile->code;
        $this->actAs(StaffRole::Finance);

        foreach ([null, '', '   ', '--', 'é€', str_repeat('A', 51)] as $deposit) {
            $this->recharge(['code' => $code, 'amount' => 500, 'deposit_reference' => $deposit])->assertJsonValidationErrors('deposit_reference');
        }
    }

    public function test_an_online_recharge_shows_its_payment_method(): void
    {
        $driver = User::factory()->driver()->create();
        $payment = new Payment(['amount' => 5000, 'method' => 'orange', 'provider' => 'jeko', 'status' => 'pending']);
        $payment->driver()->associate($driver)->save();
        app(Payments::class)->settle($payment, PaymentStatus::Succeeded);
        $this->actAs(StaffRole::Finance);

        $this->getJson('/api/v1/admin/recharges')->assertJsonPath('data.0.payment_method', 'Orange Money')
            ->assertJsonPath('data.0.staff', null)->assertJsonPath('data.0.deposit_reference', null);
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
            ->assertJsonPath('data.0.driver.id', $driver->id)->assertJsonPath('data.0.driver.code', $driver->driverProfile->code)
            ->assertJsonPath('data.0.staff', $staff->fullName());
    }

    public function test_an_admin_corrects_a_wrong_recharge_once(): void
    {
        Queue::fake([SendSms::class]);
        $driver = User::factory()->driver()->create();
        $driver->driverProfile->update(['is_online' => true]);
        $staff = $this->actAs(StaffRole::Admin);
        $id = $this->recharge(['code' => $driver->driverProfile->code, 'amount' => 10000])->json('data.id');
        $url = "/api/v1/admin/recharges/{$id}/correct";

        $this->postJson($url)->assertJsonValidationErrors('reason');
        $this->postJson($url, ['reason' => 'Un zéro de trop'])->assertOk()
            ->assertJsonPath('data.amount', 10000)->assertJsonPath('data.balance', 0)
            ->assertJsonPath('data.correction.reason', 'Un zéro de trop')->assertJsonPath('data.correction.staff', $staff->fullName());
        $this->postJson($url, ['reason' => 'Encore'])->assertConflict()->assertJsonPath('code', 'already_corrected');

        $this->assertSame([10000, 1000, -11000], $driver->creditTransactions()->orderBy('id')->pluck('amount')->all());
        $this->assertFalse($driver->driverProfile->refresh()->is_online);
        $this->getJson('/api/v1/admin/recharges')->assertJsonCount(1, 'data')->assertJsonPath('data.0.correction.reason', 'Un zéro de trop');
        $log = AuditLog::where('action', 'credit.corrected')->sole();
        $this->assertSame($staff->id, $log->actor_id);
        $this->assertEquals(['recharge_id' => $id, 'amount' => -11000, 'reason' => 'Un zéro de trop'], $log->properties);
        Queue::assertPushed(fn (SendSms $sms) => str_contains($sms->message, 'annulée') && str_contains($sms->message, 'crédit : 0 F'));
    }

    public function test_a_correction_can_make_the_credit_negative(): void
    {
        $driver = User::factory()->driver()->create();
        $recharge = app(DriverCredit::class)->recharge($driver, 10000);
        $driver->creditTransactions()->create(['type' => 'bonus', 'amount' => -4000]);
        $this->actAs(StaffRole::Admin);

        // Une recharge faite depuis le serveur reprend aussi son bonus.
        $this->postJson("/api/v1/admin/recharges/{$recharge->id}/correct", ['reason' => 'Mauvais livreur'])
            ->assertOk()->assertJsonPath('data.balance', -4000);
    }

    public function test_only_an_admin_corrects_and_only_a_recharge(): void
    {
        $driver = User::factory()->driver()->create();
        $recharge = app(DriverCredit::class)->recharge($driver, 10000);

        foreach ([StaffRole::Finance, StaffRole::Operations, StaffRole::Support] as $role) {
            $this->actAs($role);
            $this->postJson("/api/v1/admin/recharges/{$recharge->id}/correct", ['reason' => 'x'])->assertForbidden();
        }
        $this->actAs(StaffRole::Admin);
        $bonus = $driver->creditTransactions()->where('type', 'bonus')->sole();
        $this->postJson("/api/v1/admin/recharges/{$bonus->id}/correct", ['reason' => 'x'])->assertNotFound();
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
