<?php

namespace Tests\Feature\Admin;

use App\Enums\StaffRole;
use App\Models\AuditLog;
use App\Models\Staff;
use App\Models\User;
use App\Support\Totp;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

class StaffLoginTest extends TestCase
{
    use RefreshDatabase;

    private const LOGIN = '/api/v1/admin/auth/login';

    private const VERIFY = '/api/v1/admin/auth/verify';

    private function login(Staff $staff, string $password = 'password')
    {
        return $this->postJson(self::LOGIN, ['email' => $staff->email, 'password' => $password]);
    }

    private function code(Staff $staff): string
    {
        return Totp::code($staff->two_factor_secret, intdiv(now()->timestamp, 30));
    }

    private function token(Staff $staff): string
    {
        $challenge = $this->login($staff)->assertOk()->json('challenge');

        return $this->postJson(self::VERIFY, ['challenge' => $challenge, 'code' => $this->code($staff)])->assertOk()->json('token');
    }

    /** Requête avec un vrai jeton, sans garder l'utilisateur de la requête précédente. */
    private function asToken(string $token): static
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token);
    }

    public function test_the_first_login_sets_up_two_factor_authentication(): void
    {
        $staff = Staff::factory()->withoutTwoFactor()->create();

        $setup = $this->login($staff)->assertOk()->assertJsonPath('step', 'setup')->json();
        $this->assertStringContainsString($setup['secret'], $setup['otpauth_url']);
        $this->assertNull($staff->refresh()->two_factor_secret);

        $this->postJson(self::VERIFY, ['challenge' => $setup['challenge'], 'code' => Totp::code($setup['secret'], intdiv(now()->timestamp, 30))])
            ->assertOk()->assertJsonPath('staff.email', $staff->email);

        $this->assertSame($setup['secret'], $staff->refresh()->two_factor_secret);
        $this->assertStringNotContainsString($setup['secret'], DB::table('staff')->value('two_factor_secret')); // Chiffré en base
    }

    public function test_the_password_alone_gives_no_access(): void
    {
        $staff = Staff::factory()->create();

        $response = $this->login($staff)->assertOk()->assertJsonPath('step', 'code');

        $this->assertArrayNotHasKey('token', $response->json());
        $this->assertArrayNotHasKey('secret', $response->json());
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_a_complete_login_opens_a_session_and_is_audited(): void
    {
        $staff = Staff::factory()->role(StaffRole::Finance)->create();

        $this->asToken($this->token($staff))->getJson('/api/v1/admin/me')->assertOk()
            ->assertJsonPath('data.role', 'finance')
            ->assertJsonPath('data.permissions', ['view_orders', 'recharge_drivers', 'export_data']);

        $log = AuditLog::where('action', 'staff.login')->sole();
        $this->assertSame(['staff', $staff->id], [$log->actor_type, $log->actor_id]);
        $this->assertNotNull($log->created_at);
    }

    public function test_failures_give_the_same_answer_and_are_audited(): void
    {
        $staff = Staff::factory()->create();
        $disabled = Staff::factory()->disabled()->create();

        $messages = [
            $this->login($staff, 'nope')->assertUnprocessable()->json('message'),
            $this->login($disabled)->assertUnprocessable()->json('message'),
            $this->postJson(self::LOGIN, ['email' => 'nobody@express.ci', 'password' => 'x'])->assertUnprocessable()->json('message'),
        ];

        $this->assertCount(1, array_unique($messages));
        $this->assertSame(3, AuditLog::where('action', 'staff.login_failed')->count());
    }

    public function test_passwords_cannot_be_guessed_without_limit(): void
    {
        $staff = Staff::factory()->create();
        foreach (range(1, 5) as $i) {
            $this->login($staff, "nope{$i}")->assertUnprocessable();
        }

        $this->login($staff)->assertTooManyRequests()->assertJsonPath('code', 'login_throttled');
        $this->travel(11)->minutes();
        $this->login($staff)->assertOk();
    }

    public function test_codes_cannot_be_guessed_even_with_new_challenges(): void
    {
        $staff = Staff::factory()->create();
        foreach (range(1, 5) as $i) {
            $challenge = $this->login($staff)->json('challenge');
            $this->postJson(self::VERIFY, ['challenge' => $challenge, 'code' => '000000'])->assertUnprocessable();
        }

        $challenge = $this->login($staff)->json('challenge');
        $this->postJson(self::VERIFY, ['challenge' => $challenge, 'code' => $this->code($staff)])
            ->assertTooManyRequests()->assertJsonPath('code', 'login_throttled');
    }

    public function test_a_code_only_works_once(): void
    {
        $staff = Staff::factory()->create();
        $this->token($staff);

        $challenge = $this->login($staff)->json('challenge');
        $this->postJson(self::VERIFY, ['challenge' => $challenge, 'code' => $this->code($staff)])->assertUnprocessable();

        $this->travel(30)->seconds();
        $this->postJson(self::VERIFY, ['challenge' => $challenge, 'code' => $this->code($staff)])->assertOk();
        $this->travel(30)->seconds();
        $this->postJson(self::VERIFY, ['challenge' => $challenge, 'code' => $this->code($staff)])->assertUnprocessable();
    }

    public function test_a_challenge_expires(): void
    {
        $staff = Staff::factory()->create();
        $challenge = $this->login($staff)->json('challenge');
        $this->travel(6)->minutes();

        $this->postJson(self::VERIFY, ['challenge' => $challenge, 'code' => $this->code($staff)])->assertUnprocessable();
        $this->postJson(self::VERIFY, ['challenge' => 'nope', 'code' => $this->code($staff)])->assertUnprocessable();
    }

    public function test_the_session_ends_after_thirty_idle_minutes(): void
    {
        $token = $this->token(Staff::factory()->create());

        foreach (range(1, 3) as $i) {
            $this->travel(29)->minutes();
            $this->asToken($token)->getJson('/api/v1/admin/me')->assertOk();
        }
        $this->travel(31)->minutes();
        $this->asToken($token)->getJson('/api/v1/admin/me')->assertUnauthorized();
        $this->asToken($token)->getJson('/api/v1/admin/me')->assertUnauthorized();
    }

    public function test_logout_closes_the_session(): void
    {
        $token = $this->token(Staff::factory()->create());

        $this->asToken($token)->deleteJson('/api/v1/admin/auth/token')->assertNoContent();
        $this->asToken($token)->getJson('/api/v1/admin/me')->assertUnauthorized();
    }

    public function test_a_temporary_password_must_be_changed_first(): void
    {
        $staff = Staff::factory()->create(['must_change_password' => true]);
        $token = $this->token($staff);
        $other = $staff->createToken('autre')->plainTextToken;

        $this->asToken($token)->getJson('/api/v1/admin/me')->assertJsonPath('data.must_change_password', true);
        $this->asToken($token)->getJson('/api/v1/admin/staff')->assertForbidden()->assertJsonPath('code', 'password_change_required');

        $new = ['password' => 'un-nouveau-mot-de-passe', 'password_confirmation' => 'un-nouveau-mot-de-passe'];
        $this->asToken($token)->putJson('/api/v1/admin/auth/password', ['current_password' => 'nope', ...$new])->assertJsonValidationErrors('current_password');
        $this->asToken($token)->putJson('/api/v1/admin/auth/password', ['current_password' => 'password', 'password' => 'court', 'password_confirmation' => 'court'])->assertJsonValidationErrors('password');
        $this->asToken($token)->putJson('/api/v1/admin/auth/password', ['current_password' => 'password', ...$new])->assertNoContent();

        $this->asToken($token)->getJson('/api/v1/admin/staff')->assertOk();
        $this->asToken($other)->getJson('/api/v1/admin/me')->assertUnauthorized();
    }

    public function test_staff_and_app_accounts_are_separate(): void
    {
        $staff = Staff::factory()->create();
        $user = User::factory()->create();
        $staffToken = $this->token($staff);
        $userToken = $user->createToken('t')->plainTextToken;

        $this->asToken($userToken)->getJson('/api/v1/admin/me')->assertUnauthorized();
        $this->asToken($staffToken)->getJson('/api/v1/me')->assertUnauthorized();
        $this->asToken($staffToken)->postJson('/api/v1/broadcasting/auth', ['channel_name' => "private-user.{$staff->id}", 'socket_id' => '1.1'])->assertUnauthorized();
        $this->asToken($userToken)->getJson('/api/v1/me')->assertOk();
    }

    public function test_only_a_declared_proxy_can_forward_the_address_of_a_member(): void
    {
        Route::get('/adresse', fn (Request $request) => $request->ip());
        $address = fn () => $this->withHeader('X-Forwarded-For', '41.66.1.2')->get('/adresse')->getContent();

        config(['trustedproxy.proxies' => null]);
        $this->assertSame('127.0.0.1', $address());
        config(['trustedproxy.proxies' => '10.0.0.1, 127.0.0.1']);
        $this->assertSame('41.66.1.2', $address());
    }
}
