<?php

namespace Tests\Feature\Admin;

use App\Enums\StaffRole;
use App\Models\AuditLog;
use App\Models\Staff;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class TeamTest extends TestCase
{
    use RefreshDatabase;

    private Staff $admin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->admin = Staff::factory()->create();
        Sanctum::actingAs($this->admin, [], 'staff');
    }

    public function test_an_admin_adds_a_member_with_a_temporary_password(): void
    {
        $response = $this->postJson('/api/v1/admin/staff', [
            'last_name' => 'Koffi', 'first_name' => 'Ama', 'email' => 'Ama@Express.ci', 'role' => 'support',
        ])->assertCreated()->assertJsonPath('data.email', 'ama@express.ci')->assertJsonPath('data.role', 'support');

        $member = Staff::where('email', 'ama@express.ci')->sole();
        $this->assertTrue(Hash::check($response->json('temporary_password'), $member->password));
        $this->assertTrue($member->must_change_password);
        $log = AuditLog::where('action', 'staff.created')->sole();
        $this->assertSame($this->admin->id, $log->actor_id);
        $this->assertStringNotContainsString($response->json('temporary_password'), json_encode($log->properties));

        $this->postJson('/api/v1/admin/staff', ['last_name' => 'K', 'first_name' => 'A', 'email' => 'AMA@express.ci', 'role' => 'support'])
            ->assertJsonValidationErrors(['email' => 'Cette adresse e-mail est déjà utilisée.']);
    }

    public function test_a_role_change_is_audited(): void
    {
        $member = Staff::factory()->role(StaffRole::Support)->create();

        $this->patchJson("/api/v1/admin/staff/{$member->id}", ['role' => 'finance'])->assertOk()->assertJsonPath('data.role', 'finance');

        $this->assertEquals(['role' => ['support', 'finance']], AuditLog::where('action', 'staff.updated')->sole()->properties);
    }

    public function test_disabling_a_member_closes_their_sessions(): void
    {
        $member = Staff::factory()->role(StaffRole::Support)->create();
        $member->createToken('t');

        $this->patchJson("/api/v1/admin/staff/{$member->id}", ['active' => false])->assertOk()->assertJsonPath('data.active', false);
        $this->assertSame(0, $member->tokens()->count());

        $this->patchJson("/api/v1/admin/staff/{$member->id}", ['active' => true])->assertJsonPath('data.active', true);
    }

    public function test_an_admin_cannot_lock_themselves_out(): void
    {
        foreach ([['role' => 'support'], ['active' => false]] as $change) {
            $this->patchJson("/api/v1/admin/staff/{$this->admin->id}", $change)->assertConflict()->assertJsonPath('code', 'own_account');
        }
        $this->postJson("/api/v1/admin/staff/{$this->admin->id}/reset")->assertConflict();
    }

    public function test_access_can_be_reset_when_a_phone_is_lost(): void
    {
        $member = Staff::factory()->create();
        $member->createToken('t');

        $password = $this->postJson("/api/v1/admin/staff/{$member->id}/reset")->assertOk()->json('temporary_password');

        $member->refresh();
        $this->assertTrue(Hash::check($password, $member->password));
        $this->assertNull($member->two_factor_secret);
        $this->assertTrue($member->must_change_password);
        $this->assertSame(0, $member->tokens()->count());
        $this->assertSame(1, AuditLog::where('action', 'staff.access_reset')->count());
    }

    public function test_default_permissions_follow_the_rules(): void
    {
        $roles = collect($this->getJson('/api/v1/admin/roles')->assertOk()->json('data'))->pluck('permissions', 'key');

        $this->assertCount(10, $roles['admin']);
        $this->assertSame(['view_orders', 'resolve_disputes', 'manage_pricing', 'review_drivers', 'recharge_drivers', 'block_clients'], $roles['operations']);
        $this->assertSame(['view_orders', 'resolve_disputes', 'block_clients'], $roles['support']);
        $this->assertSame(['view_orders', 'recharge_drivers', 'export_data'], $roles['finance']);
    }

    public function test_permissions_of_a_role_can_change(): void
    {
        $this->putJson('/api/v1/admin/roles/support', ['permissions' => ['view_orders', 'review_drivers']])->assertOk();

        $this->assertEquals(
            ['role' => 'support', 'old' => ['view_orders', 'resolve_disputes', 'block_clients'], 'new' => ['view_orders', 'review_drivers']],
            AuditLog::where('action', 'role.updated')->sole()->properties,
        );
        Sanctum::actingAs(Staff::factory()->role(StaffRole::Support)->create(), [], 'staff');
        $this->getJson('/api/v1/admin/drivers')->assertOk();
        $this->getJson('/api/v1/admin/clients')->assertForbidden();
    }

    public function test_the_admin_role_is_protected(): void
    {
        $this->putJson('/api/v1/admin/roles/admin', ['permissions' => []])->assertConflict()->assertJsonPath('code', 'role_locked');
        // Gérer l'équipe permettrait de devenir administrateur : cette permission ne se donne pas.
        $this->putJson('/api/v1/admin/roles/support', ['permissions' => ['manage_team']])->assertJsonValidationErrors('permissions.0');
    }

    public function test_only_admins_manage_the_team_and_read_the_log(): void
    {
        foreach ([StaffRole::Operations, StaffRole::Support, StaffRole::Finance] as $role) {
            Sanctum::actingAs(Staff::factory()->role($role)->create(), [], 'staff');
            $this->getJson('/api/v1/admin/staff')->assertForbidden()->assertJsonPath('code', 'permission_denied');
            $this->postJson('/api/v1/admin/staff')->assertForbidden();
            $this->getJson('/api/v1/admin/roles')->assertForbidden();
            $this->getJson('/api/v1/admin/audit-logs')->assertForbidden();
        }
    }

    public function test_the_log_can_be_read_and_filtered(): void
    {
        $member = Staff::factory()->role(StaffRole::Support)->create();
        $this->patchJson("/api/v1/admin/staff/{$member->id}", ['role' => 'finance']);
        $this->postJson("/api/v1/admin/staff/{$member->id}/reset");

        $this->getJson('/api/v1/admin/audit-logs')->assertOk()->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.action', 'staff.access_reset')
            ->assertJsonPath('data.0.actor', $this->admin->fullName());
        $this->getJson('/api/v1/admin/audit-logs?action=staff.updated')->assertJsonCount(1, 'data');
        $this->getJson('/api/v1/admin/audit-logs?from='.now()->addDay()->toDateString())->assertJsonCount(0, 'data');
    }

    public function test_the_first_admin_is_created_from_the_server(): void
    {
        $this->artisan('express:admin', ['email' => 'Chef@express.ci', 'last_name' => 'Tano', 'first_name' => 'Yves'])->assertSuccessful();

        $chief = Staff::where('email', 'chef@express.ci')->sole();
        $this->assertSame(StaffRole::Admin, $chief->role);
        $this->assertTrue($chief->must_change_password);

        $chief->update(['disabled_at' => now()]);
        $this->artisan('express:admin', ['email' => 'chef@express.ci', 'last_name' => 'Tano', 'first_name' => 'Yves'])->assertSuccessful();
        $this->assertNull($chief->refresh()->disabled_at);
        $this->artisan('express:admin', ['email' => 'nope', 'last_name' => 'T', 'first_name' => 'Y'])->assertFailed();
    }

    public function test_the_log_names_the_person_concerned(): void
    {
        $driver = User::factory()->driver()->withDocuments()->create();
        $client = User::factory()->create();
        $member = Staff::factory()->role(StaffRole::Support)->create();
        AuditLog::record('account.blocked', $driver);
        AuditLog::record('account.blocked', $client);
        AuditLog::record('document.opened', $driver->documents()->first());
        AuditLog::record('staff.updated', $member);
        AuditLog::record('role.updated');

        $subjects = collect($this->getJson('/api/v1/admin/audit-logs')->assertOk()->json('data'))->take(5)->pluck('subject')->all();

        $this->assertSame([
            null,
            ['kind' => 'staff', 'id' => $member->id, 'name' => $member->fullName()],
            ['kind' => 'driver', 'id' => $driver->id, 'name' => $driver->shortName()],
            ['kind' => 'client', 'id' => $client->id, 'name' => $client->shortName()],
            ['kind' => 'driver', 'id' => $driver->id, 'name' => $driver->shortName()],
        ], $subjects);
    }

    public function test_the_log_explains_each_action_in_french(): void
    {
        $member = Staff::factory()->role(StaffRole::Support)->create();
        AuditLog::record('credit.recharged', null, ['amount' => 10000, 'bonus' => 1000]);
        AuditLog::record('account.blocked', null, ['reason' => 'non_payment', 'note' => 'Deux courses']);
        AuditLog::record('document.rejected', null, ['type' => 'license', 'reason' => 'Photo floue']);
        AuditLog::record('staff.updated', $member, ['role' => ['support', 'finance'], 'disabled_at' => [null, '2026-12-17 10:00:00']]);
        AuditLog::record('role.updated', null, ['role' => 'support', 'old' => ['view_orders', 'block_clients'], 'new' => ['view_orders', 'export_data']]);
        AuditLog::record('staff.login_failed', null, ['email' => 'x@express.ci', 'step' => 'code']);

        $logs = collect($this->getJson('/api/v1/admin/audit-logs')->assertOk()->json('data'))->reverse()->values();

        $this->assertSame([
            ['Recharge enregistrée', '10 000 F, plus 1 000 F offerts'],
            ['Compte bloqué', 'Non-paiement. Deux courses'],
            ['Document refusé', 'Permis de conduire. Photo floue'],
            ['Membre modifié', 'Rôle : Support → Finance. Compte désactivé'],
            ['Droits d\'un rôle modifiés', 'Support. Ajouté : Exporter les données. Retiré : Bloquer un client'],
            ['Connexion échouée', 'x@express.ci, code incorrect'],
        ], $logs->map(fn (array $log) => [$log['label'], $log['details']])->all());
    }

    public function test_every_recorded_action_has_a_label(): void
    {
        $actions = [];
        foreach (File::allFiles(app_path()) as $file) {
            preg_match_all("/AuditLog::record\\('([a-z_.]+)'/", $file->getContents(), $matches);
            $actions = [...$actions, ...$matches[1]];
        }
        $this->assertNotEmpty($actions);

        $listed = array_column($this->getJson('/api/v1/admin/audit-logs')->json('actions'), 'key');
        $this->assertEqualsCanonicalizing(array_values(array_unique($actions)), $listed);
    }
}
