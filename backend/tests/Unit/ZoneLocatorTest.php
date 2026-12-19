<?php

namespace Tests\Unit;

use App\Services\ZoneLocator;
use App\Support\Coordinates;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class ZoneLocatorTest extends TestCase
{
    #[DataProvider('places')]
    public function test_it_finds_the_commune(float $lat, float $lng, ?string $zone): void
    {
        $this->assertSame($zone, app(ZoneLocator::class)->locate(new Coordinates($lat, $lng)));
    }

    public static function places(): array
    {
        return [
            'Cathédrale Saint-Paul' => [5.3322, -4.0183, 'plateau'],
            'Université Félix Houphouët-Boigny' => [5.3456, -3.9860, 'cocody'],
            'Aéroport' => [5.2614, -3.9263, 'port_bouet'],
            'Yopougon' => [5.3400, -4.0800, 'yopougon'],
            'Bouaké' => [7.6900, -5.0300, null],
        ];
    }

    public function test_every_configured_zone_has_an_outline(): void
    {
        $data = json_decode(file_get_contents(resource_path('geo/communes.json')), true);

        $this->assertEqualsCanonicalizing(array_keys(config('express.zones')), array_keys($data['communes']));
    }

    public function test_every_configured_zone_has_a_price_setting(): void
    {
        foreach (array_keys(config('express.zones')) as $zone) {
            $this->assertSame(100, config('express.settings')["zone.{$zone}.price_pct"] ?? null, $zone);
        }
    }
}
