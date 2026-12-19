<?php

namespace Tests\Feature\Driver;

use App\Models\User;
use App\Services\DriverCredit;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AvailabilityTest extends TestCase
{
    use RefreshDatabase;

    private const POSITION = ['lat' => 5.33, 'lng' => -4.01];

    public function test_a_driver_with_credit_goes_online_and_offline(): void
    {
        $driver = User::factory()->driver()->create();
        app(DriverCredit::class)->recharge($driver, 500);
        Sanctum::actingAs($driver);

        $this->putJson('/api/v1/driver/availability', ['online' => true, ...self::POSITION])
            ->assertOk()->assertJsonPath('data.driver.is_online', true);
        $this->putJson('/api/v1/driver/availability', ['online' => false])
            ->assertOk()->assertJsonPath('data.driver.is_online', false);
    }

    public function test_the_position_is_required_to_go_online(): void
    {
        Sanctum::actingAs(User::factory()->driver()->create());

        $this->putJson('/api/v1/driver/availability', ['online' => true])->assertJsonValidationErrors(['lat', 'lng']);
    }

    public function test_a_driver_without_enough_credit_stays_offline(): void
    {
        $driver = User::factory()->driver()->create();
        app(DriverCredit::class)->recharge($driver, 499);
        Sanctum::actingAs($driver);

        $this->putJson('/api/v1/driver/availability', ['online' => true, ...self::POSITION])
            ->assertConflict()->assertJsonPath('code', 'insufficient_credit')->assertJsonPath('minimum', 500);
        $this->assertFalse($driver->driverProfile->refresh()->is_online);
    }

    public function test_an_unverified_driver_cannot_go_online(): void
    {
        Sanctum::actingAs(User::factory()->driver()->pendingReview()->create());

        $this->putJson('/api/v1/driver/availability', ['online' => true, ...self::POSITION])
            ->assertForbidden()->assertJsonPath('code', 'account_not_active');
    }

    public function test_the_app_updates_the_position(): void
    {
        Sanctum::actingAs($driver = User::factory()->driver()->create());

        $this->putJson('/api/v1/driver/location', ['lat' => 5.36, 'lng' => -3.99])->assertNoContent();

        $this->assertEquals(5.36, $driver->driverProfile->refresh()->lat);
        $this->assertNotNull($driver->driverProfile->located_at);
    }
}
