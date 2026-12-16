<?php

namespace Tests\Feature;

use App\Models\AuditLog;
use App\Services\Settings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use InvalidArgumentException;
use Tests\TestCase;

class SettingsTest extends TestCase
{
    use RefreshDatabase;

    public function test_settings_have_the_documented_defaults(): void
    {
        $settings = app(Settings::class);

        $this->assertSame(500, $settings->get('base_fare'));
        $this->assertSame(12, $settings->get('fee_pct'));
        $this->assertFalse($settings->get('proof_photo'));
        $this->assertSame(130, $settings->get('mode.urgent.price_pct'));
        $this->assertFalse($settings->get('mode.urgent.batch'));
    }

    public function test_a_change_is_saved_and_audited(): void
    {
        app(Settings::class)->set('fee_pct', 10);

        $this->assertSame(10, app(Settings::class)->get('fee_pct'));
        $this->assertEquals(['key' => 'fee_pct', 'old' => 12, 'new' => 10], AuditLog::where('action', 'setting.updated')->sole()->properties);
    }

    public function test_an_unknown_key_is_refused(): void
    {
        $this->expectException(InvalidArgumentException::class);
        app(Settings::class)->get('nope');
    }

    public function test_a_value_of_the_wrong_type_is_refused(): void
    {
        $this->expectException(InvalidArgumentException::class);
        app(Settings::class)->set('fee_pct', 'beaucoup');
    }

    public function test_a_negative_value_is_refused(): void
    {
        $this->expectException(InvalidArgumentException::class);
        app(Settings::class)->set('base_fare', -1);
    }
}
