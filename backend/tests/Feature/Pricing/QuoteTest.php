<?php

namespace Tests\Feature\Pricing;

use App\Models\Quote;
use App\Models\User;
use App\Services\Settings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class QuoteTest extends TestCase
{
    use RefreshDatabase;

    private function quote(array $data = []): TestResponse
    {
        return $this->postJson('/api/v1/client/quotes', [
            'pickup' => ['lat' => 5.3230, 'lng' => -4.0180],
            'dropoff' => ['lat' => 5.3500, 'lng' => -3.9800],
            ...$data,
        ]);
    }

    public function test_a_client_receives_a_price_for_each_mode(): void
    {
        $this->travelTo('2026-12-16 12:00:00');
        Sanctum::actingAs($client = User::factory()->create());

        $response = $this->quote()->assertCreated()
            ->assertJsonPath('data.modes.*.key', ['urgent', 'standard', 'economique'])
            ->assertJsonPath('data.modes.0.label', 'Urgent')
            ->assertJsonPath('data.modes.0.minutes', 30)
            ->assertJsonPath('data.price_step', 50)
            ->assertJsonPath('data.vehicle', 'motorcycle')
            ->assertJsonPath('data.expires_at', '2026-12-16T12:10:00+00:00')
            ->assertJsonStructure(['data' => ['id', 'distance_m', 'duration_s', 'modes' => [['price', 'min', 'max']]]]);

        $quote = Quote::sole();
        $this->assertSame($quote->id, $response->json('data.id'));
        $this->assertTrue($quote->user->is($client));
        $this->assertSame('plateau', $quote->pickup_zone);
    }

    public function test_the_client_never_sees_the_price_factors(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $content = $this->quote()->assertCreated()->getContent();

        $this->assertStringNotContainsString('breakdown', $content);
        $this->assertStringNotContainsString('surge', $content);
    }

    public function test_a_quote_keeps_its_price_when_settings_change(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->quote();
        $before = Quote::sole()->modes;

        app(Settings::class)->set('base_fare', 5000);

        $this->assertEquals($before, Quote::sole()->modes);
        $this->assertSame(500, Quote::sole()->breakdown['settings']['base_fare']);
    }

    public function test_a_pickup_outside_known_communes_has_no_zone(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->quote(['pickup' => ['lat' => 6.82, 'lng' => -5.27]])->assertCreated(); // Yamoussoukro

        $this->assertNull(Quote::sole()->pickup_zone);
    }

    public function test_invalid_positions_are_refused(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->quote(['pickup' => ['lat' => 48.85, 'lng' => 2.35], 'dropoff' => null, 'vehicle' => 'boat'])
            ->assertJsonValidationErrors(['pickup.lat', 'pickup.lng', 'dropoff.lat', 'dropoff.lng', 'vehicle']);
    }

    public function test_the_account_must_be_an_active_client(): void
    {
        Sanctum::actingAs(User::factory()->onboarding()->create());
        $this->quote()->assertForbidden()->assertJsonPath('code', 'account_not_active');

        Sanctum::actingAs(User::factory()->blocked()->create());
        $this->quote()->assertForbidden()->assertJsonPath('code', 'account_blocked');

        Sanctum::actingAs(User::factory()->driver()->create());
        $this->quote()->assertForbidden()->assertJsonPath('code', 'wrong_account_type');
    }

    public function test_quotes_are_rate_limited(): void
    {
        Sanctum::actingAs(User::factory()->create());
        for ($i = 0; $i < 30; $i++) {
            $this->quote()->assertCreated();
        }

        $this->quote()->assertTooManyRequests();
    }
}
