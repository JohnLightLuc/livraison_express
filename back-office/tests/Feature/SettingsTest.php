<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use Tests\TestCase;

class SettingsTest extends TestCase
{
    private function pricing(array $routes = []): static
    {
        return $this->signedIn($routes, ['permissions' => ['manage_pricing']]);
    }

    public function test_settings_are_shown_by_group(): void
    {
        $this->pricing(['settings' => Http::response(['data' => [['key' => 'base', 'label' => 'Prix de base', 'settings' => []]]])]);

        $this->get('/')->assertRedirect('/tarifs');
        $this->get('/tarifs')->assertOk()->assertInertia(fn (Page $page) => $page->component('settings')->where('groups.0.key', 'base'));
    }

    public function test_changes_are_saved(): void
    {
        $values = ['base_fare' => 600, 'mode.urgent.active' => false];
        $this->pricing(['settings' => Http::response(['data' => []])])->put('/tarifs', ['values' => $values])
            ->assertRedirect('/tarifs')->assertSessionHas('success', 'Réglages enregistrés.');

        $this->assertApiCalled('PUT', 'settings', ['values' => $values]);
    }

    public function test_a_refused_value_is_explained_next_to_its_field(): void
    {
        $this->pricing(['settings' => Http::response(['message' => 'x', 'errors' => ['mode.urgent.minutes' => ['Trop court.']]], 422)])
            ->from('/tarifs')->put('/tarifs', ['values' => ['mode.urgent.minutes' => 1]])->assertRedirect('/tarifs')
            ->assertSessionHasErrors(['mode.urgent.minutes' => 'Trop court.']);
    }

    public function test_the_simulator_answers_without_changing_the_page(): void
    {
        $this->pricing(['settings/simulate' => Http::response(['current' => ['modes' => []], 'proposed' => ['modes' => []]])]);

        $this->postJson('/tarifs/simuler', ['values' => ['per_km' => 200], 'trip' => ['hour' => 8], 'autre' => 1])
            ->assertOk()->assertExactJson(['current' => ['modes' => []], 'proposed' => ['modes' => []]]);

        $this->assertApiCalled('POST', 'settings/simulate', ['values' => ['per_km' => 200], 'trip' => ['hour' => 8]]);
    }
}
