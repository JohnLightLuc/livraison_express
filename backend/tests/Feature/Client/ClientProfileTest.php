<?php

namespace Tests\Feature\Client;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ClientProfileTest extends TestCase
{
    use RefreshDatabase;

    public function test_entering_the_name_activates_the_client(): void
    {
        Sanctum::actingAs(User::factory()->onboarding()->create());

        $this->putJson('/api/v1/client/profile', ['last_name' => 'Koné', 'first_name' => 'Awa'])
            ->assertOk()
            ->assertJsonPath('data.last_name', 'Koné')
            ->assertJsonPath('data.first_name', 'Awa')
            ->assertJsonPath('data.status', 'active');
    }

    public function test_both_names_are_required(): void
    {
        Sanctum::actingAs(User::factory()->onboarding()->create());

        $this->putJson('/api/v1/client/profile', [])->assertJsonValidationErrors(['last_name', 'first_name']);
    }

    public function test_a_blocked_client_cannot_change_their_profile(): void
    {
        Sanctum::actingAs(User::factory()->blocked()->create());

        $this->putJson('/api/v1/client/profile', ['last_name' => 'Koné', 'first_name' => 'Awa'])
            ->assertForbidden()->assertJsonPath('code', 'account_blocked');
    }

    public function test_a_driver_cannot_use_client_routes(): void
    {
        Sanctum::actingAs(User::factory()->driver()->create());

        $this->putJson('/api/v1/client/profile', ['last_name' => 'Koné', 'first_name' => 'Awa'])
            ->assertForbidden()->assertJsonPath('code', 'wrong_account_type');
    }
}
