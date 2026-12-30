<?php

namespace Tests\Feature\Admin;

use App\Enums\StaffRole;
use App\Models\AuditLog;
use App\Models\Setting;
use App\Models\Staff;
use App\Services\Settings;
use App\Support\AuditText;
use App\Support\SettingsCatalog;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Laravel\Sanctum\Sanctum;
use PHPUnit\Framework\Attributes\TestWith;
use Tests\TestCase;

class PricingSettingsTest extends TestCase
{
    use RefreshDatabase;

    private function actAs(StaffRole $role = StaffRole::Operations): void
    {
        Sanctum::actingAs(Staff::factory()->role($role)->create(), [], 'staff');
    }

    private function save(array $values): TestResponse
    {
        return $this->putJson('/api/v1/admin/settings', ['values' => $values]);
    }

    public function test_settings_are_listed_by_group_with_their_default_and_limits(): void
    {
        app(Settings::class)->set('fee_pct', 10);
        $this->actAs();

        $settings = collect($this->getJson('/api/v1/admin/settings')->assertOk()->json('data'))->pluck('settings')->flatten(1)->keyBy('key');

        $this->assertSame(
            ['label' => 'Frais Express', 'unit' => '%', 'type' => 'number', 'value' => 10, 'default' => 12, 'min' => 0, 'max' => 50],
            collect($settings['fee_pct'])->only('label', 'unit', 'type', 'value', 'default', 'min', 'max')->all(),
        );
        $this->assertSame('boolean', $settings['proof_code']['type']);
        $this->assertSame('Urgent', $settings['mode.urgent.label']['value']);
        // La durée des sessions relève de la sécurité.
        $this->assertFalse($settings->has('staff_session_min'));
    }

    public function test_every_listed_setting_exists_and_its_default_is_valid(): void
    {
        foreach (SettingsCatalog::all() as $key => $setting) {
            $this->assertNull(SettingsCatalog::error($key, config('express.settings')[$key]), $key);
        }
    }

    public function test_only_real_changes_are_saved_and_audited(): void
    {
        $this->actAs();

        $this->save(['base_fare' => 600, 'per_km' => 100, 'mode.urgent.label' => 'Express 30'])->assertOk();

        $this->assertSame(['base_fare', 'mode.urgent.label'], Setting::orderBy('key')->pluck('key')->all());
        $this->assertSame(2, AuditLog::where('action', 'setting.updated')->whereNotNull('actor_id')->count());
        $this->assertSame('Mode urgent, Nom affiché : Urgent → Express 30', AuditText::details(AuditLog::latest('id')->first()));
        $this->assertContains('Express 30', $this->getJson('/api/v1/client/config')->json('modes.*.label'));
    }

    #[TestWith(['base_fare', -1])]
    #[TestWith(['base_fare', 'beaucoup'])]
    #[TestWith(['base_fare', 10.5])]
    #[TestWith(['low_pct', 120])]
    #[TestWith(['night_start', 24])]
    #[TestWith(['rounding_step', 0])]
    #[TestWith(['proof_code', 1])]
    #[TestWith(['mode.urgent.label', ' '])]
    #[TestWith(['radius_km', 9])] // Plus que le rayon maximal de 5 km
    #[TestWith(['inconnu', 1])]
    #[TestWith(['staff_session_min', 60])]
    public function test_a_wrong_value_changes_nothing(string $key, mixed $value): void
    {
        $this->actAs();

        $this->save(['per_km' => 120, $key => $value])->assertUnprocessable();

        $this->assertArrayHasKey($key, $this->save(['per_km' => 120, $key => $value])->json('errors'));
        $this->assertSame(0, Setting::count());
    }

    public function test_the_handover_distance_goes_up_to_100_km(): void
    {
        $this->actAs();

        $this->save(['geofence_m' => 100000])->assertOk();
        $this->assertSame(100000, app(Settings::class)->get('geofence_m'));
        $this->assertArrayHasKey('geofence_m', $this->save(['geofence_m' => 100001])->assertUnprocessable()->json('errors'));
    }

    public function test_contacts_have_their_own_menu(): void
    {
        $this->actAs();

        $this->assertNotContains('contacts', $this->getJson('/api/v1/admin/settings')->json('data.*.key'));
        $contacts = $this->getJson('/api/v1/admin/contacts')->assertOk()->json('data');
        $this->assertSame(['contacts'], array_column($contacts, 'key'));
        $this->assertSame('phone', $contacts[0]['settings'][0]['format']);
        // Un contact ne se règle pas depuis la page des tarifs, ni un tarif depuis celle des contacts.
        $this->save(['contact.phone' => '+2250700000000'])->assertUnprocessable();
        $this->putJson('/api/v1/admin/contacts', ['values' => ['base_fare' => 600]])->assertUnprocessable();
    }

    public function test_contacts_are_saved_and_reach_both_apps(): void
    {
        $this->actAs();

        $this->putJson('/api/v1/admin/contacts', ['values' => [
            'contact.phone' => '+225 07 00 00 00 00',
            'contact.whatsapp' => '2250700000000',
            'contact.email' => 'aide@express.ci',
            'contact.hours' => 'Tous les jours, de 8 h à 20 h',
            'contact.agency' => '',
            'contact.deposit_numbers' => 'Wave: +2250700000001',
        ]])->assertOk();

        $support = $this->getJson('/api/v1/client/config')->json('support');
        $this->assertSame(['phone' => '+225 07 00 00 00 00', 'whatsapp' => '2250700000000', 'email' => 'aide@express.ci',
            'hours' => 'Tous les jours, de 8 h à 20 h', 'agency' => null], $support);
        $audit = AuditText::details(AuditLog::where('properties->key', 'contact.email')->sole());
        $this->assertStringStartsWith('Contacts Express, Adresse e-mail du support', $audit);
        $this->assertStringEndsWith('aide@express.ci', $audit);
    }

    #[TestWith(['contact.phone', '07 00'])]
    #[TestWith(['contact.whatsapp', '+225 07 00 00 00 00'])]
    #[TestWith(['contact.email', 'pas-un-mail'])]
    #[TestWith(['contact.deposit_numbers', 'Wave +2250700000000'])]
    #[TestWith(['contact.phone', 42])]
    public function test_a_wrong_contact_changes_nothing(string $key, mixed $value): void
    {
        $this->actAs();

        $this->putJson('/api/v1/admin/contacts', ['values' => [$key => $value]])
            ->assertUnprocessable()->assertJsonValidationErrors($key);
        $this->assertSame(0, Setting::count());
    }

    public function test_at_least_one_mode_stays_active(): void
    {
        $this->actAs();

        $this->save(['mode.urgent.active' => false, 'mode.standard.active' => false, 'mode.economy.active' => false])
            ->assertUnprocessable();
        $this->save(['mode.urgent.active' => false, 'mode.economy.active' => false])->assertOk();
    }

    public function test_the_simulator_compares_without_saving(): void
    {
        $this->actAs();
        $trip = ['distance_km' => 8.4, 'duration_min' => 22, 'hour' => 8, 'weather' => 0.5, 'requests' => 10, 'drivers' => 5, 'vehicle' => 'moto', 'zone' => null];

        $result = $this->postJson('/api/v1/admin/settings/simulate', ['values' => ['per_km' => 200], 'trip' => $trip])->assertOk();

        // Exemple de REGLES.md, section 4.4.
        $this->assertSame(['key' => 'standard', 'label' => 'Standard', 'minutes' => 60, 'price' => 2200, 'min' => 1550, 'max' => 3300, 'fee' => 264], $result->json('current.modes.1'));
        $this->assertSame(3350, $result->json('proposed.modes.1.price')); // (500 + 8,4 × 200 + 220) × 1,40 = 3 360
        $this->assertEquals(40, $result->json('current.surge_pct'));
        $this->assertSame(0, Setting::count());
        $this->postJson('/api/v1/admin/settings/simulate', ['values' => ['per_km' => -5], 'trip' => $trip])->assertUnprocessable();
        $this->postJson('/api/v1/admin/settings/simulate', ['trip' => ['distance_km' => 0]])->assertUnprocessable();
    }

    public function test_only_admins_set_the_session_duration(): void
    {
        $this->actAs(StaffRole::Admin);

        $this->save(['staff_session_min' => 60])->assertOk();
        $this->assertSame(60, app(Settings::class)->get('staff_session_min'));
        $this->assertSame('Durée d\'une session sans activité : 30 min → 60 min', $this->getJson('/api/v1/admin/audit-logs')->json('data.0.details'));
    }

    #[TestWith([StaffRole::Support])]
    #[TestWith([StaffRole::Finance])]
    public function test_other_roles_cannot_touch_prices(StaffRole $role): void
    {
        $this->actAs($role);

        $this->getJson('/api/v1/admin/settings')->assertForbidden();
        $this->save(['base_fare' => 0])->assertForbidden();
        $this->postJson('/api/v1/admin/settings/simulate')->assertForbidden();
    }
}
