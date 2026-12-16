<?php

namespace Tests\Unit;

use App\Contracts\SmsSender;
use App\Services\Sms\LogSmsSender;
use RuntimeException;
use Tests\TestCase;

class SmsConfigurationTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        $this->app->forgetInstance(SmsSender::class);
    }

    public function test_the_log_driver_is_used_locally(): void
    {
        $this->assertInstanceOf(LogSmsSender::class, app(SmsSender::class));
    }

    public function test_the_log_driver_is_refused_in_production(): void
    {
        $this->app['env'] = 'production';

        $this->expectException(RuntimeException::class);
        app(SmsSender::class);
    }
}
