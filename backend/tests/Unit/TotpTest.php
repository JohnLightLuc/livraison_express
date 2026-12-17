<?php

namespace Tests\Unit;

use App\Support\Totp;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class TotpTest extends TestCase
{
    /** Clé « 12345678901234567890 » des exemples officiels, RFC 6238 annexe B (6 derniers chiffres). */
    private const SECRET = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';

    #[DataProvider('officialExamples')]
    public function test_it_matches_the_official_examples(int $time, string $code): void
    {
        $this->assertSame($code, Totp::code(self::SECRET, intdiv($time, 30)));
    }

    public static function officialExamples(): array
    {
        return [[59, '287082'], [1111111109, '081804'], [1234567890, '005924'], [2000000000, '279037'], [20000000000, '353130']];
    }

    public function test_it_tolerates_one_step_of_clock_drift(): void
    {
        $time = 1234567890;
        $step = intdiv($time, 30);

        foreach ([-1, 0, 1] as $drift) {
            $this->assertSame($step + $drift, Totp::matchingStep(self::SECRET, Totp::code(self::SECRET, $step + $drift), $time));
        }
        $this->assertNull(Totp::matchingStep(self::SECRET, Totp::code(self::SECRET, $step + 2), $time));
        $this->assertNull(Totp::matchingStep(self::SECRET, '000000', $time));
    }

    public function test_a_new_secret_is_random_and_readable_by_apps(): void
    {
        $this->assertMatchesRegularExpression('/^[A-Z2-7]{32}$/', Totp::newSecret());
        $this->assertNotSame(Totp::newSecret(), Totp::newSecret());
    }
}
