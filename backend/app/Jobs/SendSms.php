<?php

namespace App\Jobs;

use App\Contracts\SmsSender;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class SendSms implements ShouldQueue
{
    use Queueable;

    public int $tries = 3;

    public int $backoff = 30;

    public function __construct(public string $phone, public string $message) {}

    public function handle(SmsSender $sms): void
    {
        $sms->send($this->phone, $this->message);
    }
}
