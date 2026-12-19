<?php

namespace Tests\Feature\Driver;

use App\Models\AuditLog;
use App\Models\User;
use App\Services\DriverCredit;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DriverCreditTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_recharge_adds_credit_notifies_and_is_audited(): void
    {
        $driver = User::factory()->driver()->create();

        $this->artisan('express:recharge', ['code' => $driver->driverProfile->code, 'amount' => 5000])->assertSuccessful();

        $this->assertSame(5000, app(DriverCredit::class)->balance($driver));
        $this->assertStringContainsString('5 000 F', $this->sms->sent[0]['message']);
        $this->assertEquals(['amount' => 5000, 'bonus' => 0], AuditLog::where('action', 'credit.recharged')->sole()->properties);
    }

    public function test_a_large_recharge_earns_a_bonus(): void
    {
        $driver = User::factory()->driver()->create();

        app(DriverCredit::class)->recharge($driver, 10000);

        $this->assertSame(11000, app(DriverCredit::class)->balance($driver));
        $this->assertSame(['recharge' => 10000, 'bonus' => 1000], $driver->creditTransactions()->pluck('amount', 'type')->all());
    }

    public function test_an_invalid_recharge_is_refused(): void
    {
        $driver = User::factory()->driver()->create();

        foreach (['0', '-500', 'abc'] as $amount) {
            $this->artisan('express:recharge', ['code' => $driver->driverProfile->code, 'amount' => $amount])->assertFailed();
        }
        $this->artisan('express:recharge', ['code' => 'ZZ-0000', 'amount' => 5000])->assertFailed();

        $this->assertDatabaseCount('credit_transactions', 0);
    }

    public function test_the_driver_sees_their_credit(): void
    {
        $driver = User::factory()->driver()->create();
        app(DriverCredit::class)->recharge($driver, 3000);
        Sanctum::actingAs($driver);

        $this->getJson('/api/v1/me')->assertJsonPath('data.driver.credit', 3000);
    }
}
