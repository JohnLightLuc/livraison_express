<?php

namespace Tests\Feature\Auth;

use App\Models\OtpCode;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

class OtpLoginTest extends TestCase
{
    use RefreshDatabase;

    private const PHONE = '+2250701020304';

    private function requestCode(string $type = 'client', string $phone = '07 01 02 03 04'): TestResponse
    {
        return $this->postJson('/api/v1/auth/otp', ['phone' => $phone, 'account_type' => $type]);
    }

    private function verify(string $code, string $type = 'client'): TestResponse
    {
        return $this->postJson('/api/v1/auth/otp/verify', [
            'phone' => '0701020304', 'account_type' => $type, 'code' => $code, 'device_name' => 'Pixel 9',
        ]);
    }

    private function wrongCode(): string
    {
        return $this->sms->lastCode() === '0000' ? '1111' : '0000';
    }

    public function test_it_sends_a_four_digit_code_by_sms(): void
    {
        $this->requestCode()->assertAccepted()->assertJson(['expires_in' => 300, 'resend_in' => 60]);

        $this->assertSame(self::PHONE, $this->sms->sent[0]['phone']);
        $this->assertMatchesRegularExpression('/^\d{4}$/', $this->sms->lastCode());
    }

    public function test_the_code_is_not_stored_in_clear_text(): void
    {
        $this->requestCode();

        $hash = OtpCode::sole()->code_hash;
        $this->assertNotSame($this->sms->lastCode(), $hash);
        $this->assertSame(64, strlen($hash));
    }

    public function test_it_rejects_an_invalid_phone_number(): void
    {
        $this->requestCode(phone: '123')->assertUnprocessable()->assertJsonValidationErrors('phone');

        $this->assertSame([], $this->sms->sent);
    }

    public function test_it_rejects_an_unknown_account_type(): void
    {
        $this->requestCode('admin')->assertUnprocessable()->assertJsonValidationErrors('account_type');
    }

    public function test_a_new_code_cannot_be_requested_within_a_minute(): void
    {
        $this->requestCode();

        $this->requestCode()->assertTooManyRequests()->assertJsonPath('code', 'otp_throttled');
        $this->travel(61)->seconds();
        $this->requestCode()->assertAccepted();
    }

    public function test_a_phone_receives_at_most_five_codes_per_hour(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->requestCode()->assertAccepted();
            $this->travel(61)->seconds();
        }

        $this->requestCode()->assertTooManyRequests();
    }

    public function test_the_first_login_creates_an_onboarding_account(): void
    {
        $this->requestCode();

        $this->verify($this->sms->lastCode())
            ->assertOk()
            ->assertJsonStructure(['token', 'user'])
            ->assertJsonPath('user.phone', self::PHONE)
            ->assertJsonPath('user.account_type', 'client')
            ->assertJsonPath('user.status', 'onboarding');
    }

    public function test_the_token_gives_access_to_the_account(): void
    {
        $this->requestCode();
        $token = $this->verify($this->sms->lastCode())->json('token');

        $this->withToken($token)->getJson('/api/v1/me')->assertOk()->assertJsonPath('data.phone', self::PHONE);
    }

    public function test_the_next_login_reuses_the_account(): void
    {
        $user = User::factory()->create(['phone' => self::PHONE]);
        $this->requestCode();

        $this->verify($this->sms->lastCode())->assertJsonPath('user.id', $user->id)->assertJsonPath('user.status', 'active');
        $this->assertDatabaseCount('users', 1);
    }

    public function test_one_phone_can_hold_a_client_and_a_driver_account(): void
    {
        User::factory()->create(['phone' => self::PHONE]);
        $this->requestCode('driver');

        $this->verify($this->sms->lastCode(), 'driver')->assertOk()->assertJsonPath('user.account_type', 'driver');
        $this->assertDatabaseCount('users', 2);
    }

    public function test_a_client_code_does_not_open_a_driver_account(): void
    {
        $this->requestCode('client');

        $this->verify($this->sms->lastCode(), 'driver')->assertUnprocessable()->assertJsonValidationErrors('code');
    }

    public function test_a_wrong_code_is_refused(): void
    {
        $this->requestCode();

        $this->verify($this->wrongCode())->assertUnprocessable()->assertJsonValidationErrors('code');
        $this->assertDatabaseCount('users', 0);
    }

    public function test_the_code_dies_after_five_wrong_attempts(): void
    {
        $this->requestCode();
        for ($i = 0; $i < 5; $i++) {
            $this->verify($this->wrongCode())->assertUnprocessable();
        }

        $this->verify($this->sms->lastCode())->assertUnprocessable();
    }

    public function test_an_expired_code_is_refused(): void
    {
        $this->requestCode();
        $this->travel(6)->minutes();

        $this->verify($this->sms->lastCode())->assertUnprocessable();
    }

    public function test_a_code_works_only_once(): void
    {
        $this->requestCode();
        $this->verify($this->sms->lastCode())->assertOk();

        $this->verify($this->sms->lastCode())->assertUnprocessable();
    }

    public function test_a_new_code_replaces_the_previous_one(): void
    {
        $this->requestCode();
        $first = $this->sms->lastCode();
        $this->travel(61)->seconds();
        do {
            $this->requestCode()->assertAccepted();
            $this->travel(61)->seconds();
        } while ($this->sms->lastCode() === $first);

        $this->verify($first)->assertUnprocessable();
    }

    public function test_a_blocked_user_can_log_in_to_see_the_reason(): void
    {
        User::factory()->blocked()->create(['phone' => self::PHONE]);
        $this->requestCode();

        $this->verify($this->sms->lastCode())->assertOk()->assertJsonPath('user.block.reason', 'fraud');
    }

    public function test_staging_uses_the_configured_default_code(): void
    {
        config(['express.otp.default_code' => '0427']);
        $this->app['env'] = 'staging';
        $this->requestCode()->assertAccepted();

        $this->assertSame('0427', $this->sms->lastCode());
        $this->verify('0427')->assertOk();
    }

    public function test_the_default_code_is_ignored_in_production(): void
    {
        config(['express.otp.default_code' => 'defaut']);
        $this->app['env'] = 'production';

        $this->requestCode()->assertAccepted();

        $this->assertMatchesRegularExpression('/^\d{4}$/', $this->sms->lastCode());
    }

    public function test_a_malformed_default_code_is_refused(): void
    {
        config(['express.otp.default_code' => '12']);
        $this->app['env'] = 'staging';

        $this->requestCode()->assertInternalServerError();

        $this->assertSame([], $this->sms->sent);
        $this->assertDatabaseCount('otp_codes', 0);
    }

    public function test_logout_revokes_only_the_current_token(): void
    {
        $user = User::factory()->create();
        $current = $user->createToken('a')->plainTextToken;
        $user->createToken('b');

        $this->withToken($current)->deleteJson('/api/v1/auth/token')->assertNoContent();

        $this->assertSame(['b'], $user->tokens()->pluck('name')->all());
    }

    public function test_the_api_requires_a_token(): void
    {
        $this->getJson('/api/v1/me')->assertUnauthorized();
    }
}
