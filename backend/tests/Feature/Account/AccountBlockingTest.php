<?php

namespace Tests\Feature\Account;

use App\Enums\AccountStatus;
use App\Enums\BlockReason;
use App\Enums\DocumentStatus;
use App\Models\AuditLog;
use App\Models\User;
use App\Services\AccountBlocking;
use App\Services\Settings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AccountBlockingTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_blocked_user_sees_the_reason_and_the_support_contact(): void
    {
        app(Settings::class)->set('contact.phone', '+2250700000000');
        $user = User::factory()->create();
        app(AccountBlocking::class)->block($user, BlockReason::Behaviour, 'Plaintes répétées');
        Sanctum::actingAs($user);

        $this->getJson('/api/v1/me')->assertOk()
            ->assertJsonPath('data.status', 'blocked')
            ->assertJsonPath('data.block.reason', 'behaviour')
            ->assertJsonPath('data.block.label', 'Comportement')
            ->assertJsonPath('data.block.note', 'Plaintes répétées')
            ->assertJsonPath('data.block.support.phone', '+2250700000000');
        $this->assertSame('behaviour', AuditLog::where('action', 'account.blocked')->sole()->properties['reason']);
    }

    public function test_an_active_user_has_no_block_information(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->getJson('/api/v1/me')->assertJsonPath('data.block', null);
    }

    public function test_unblocking_a_client_makes_them_active(): void
    {
        $user = User::factory()->blocked()->create();

        app(AccountBlocking::class)->unblock($user);

        $this->assertSame(AccountStatus::Active, $user->refresh()->status);
        $this->assertSame(1, AuditLog::where('action', 'account.unblocked')->count());
    }

    public function test_unblocking_never_activates_an_unverified_driver(): void
    {
        $driver = User::factory()->driver()->withDocuments()->blocked()->create();

        app(AccountBlocking::class)->unblock($driver);

        $this->assertSame(AccountStatus::PendingReview, $driver->refresh()->status);
    }

    public function test_an_active_driver_with_an_expired_document_is_blocked_daily(): void
    {
        $expired = User::factory()->driver()->withDocuments(DocumentStatus::Approved)->create();
        $expired->documents()->where('type', 'license')->sole()->update(['expires_at' => today()->subDay()]);
        $lastDay = User::factory()->driver()->withDocuments(DocumentStatus::Approved)->create();
        $lastDay->documents()->where('type', 'insurance')->sole()->update(['expires_at' => today()]);

        $this->artisan('express:block-expired-drivers')->assertSuccessful();

        $this->assertSame(BlockReason::DocumentsExpired, $expired->refresh()->block_reason);
        $this->assertSame(AccountStatus::Active, $lastDay->refresh()->status);
    }

    public function test_the_block_command_requires_a_known_reason(): void
    {
        $user = User::factory()->create();

        $this->artisan('express:block', ['user' => $user->id, 'reason' => 'nope'])->assertFailed();
        $this->artisan('express:block', ['user' => $user->id, 'reason' => 'fraud'])->assertSuccessful();
        $this->assertSame(AccountStatus::Blocked, $user->refresh()->status);

        $this->artisan('express:unblock', ['user' => $user->id])->assertSuccessful();
        $this->assertSame(AccountStatus::Active, $user->refresh()->status);
    }
}
