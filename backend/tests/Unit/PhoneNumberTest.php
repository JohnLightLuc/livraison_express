<?php

namespace Tests\Unit;

use App\Support\PhoneNumber;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

class PhoneNumberTest extends TestCase
{
    #[DataProvider('validNumbers')]
    public function test_it_normalizes_ivorian_mobile_numbers(string $input): void
    {
        $this->assertSame('+2250701020304', PhoneNumber::normalize($input));
    }

    public static function validNumbers(): array
    {
        return [
            'local' => ['0701020304'],
            'spaces' => ['07 01 02 03 04'],
            'international' => ['+225 07 01 02 03 04'],
            'double zero' => ['00225-07-01-02-03-04'],
            'without plus' => ['2250701020304'],
        ];
    }

    #[DataProvider('invalidNumbers')]
    public function test_it_rejects_other_numbers(string $input): void
    {
        $this->assertNull(PhoneNumber::normalize($input));
    }

    public static function invalidNumbers(): array
    {
        return [
            'old 8 digit format' => ['01020304'],
            'landline' => ['2721000000'],
            'foreign' => ['+33612345678'],
            'letters' => ['07010203ab'],
            'letters around a valid number' => ['x0701020304'],
            'empty' => [''],
        ];
    }
}
