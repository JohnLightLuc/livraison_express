<?php

namespace Tests;

use App\Contracts\SmsSender;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Tests\Support\FakeSmsSender;

abstract class TestCase extends BaseTestCase
{
    protected FakeSmsSender $sms;

    protected function setUp(): void
    {
        parent::setUp();

        $this->sms = new FakeSmsSender;
        $this->app->instance(SmsSender::class, $this->sms);
    }
}
