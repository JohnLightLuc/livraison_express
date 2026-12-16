<?php

namespace Tests\Support;

use App\Contracts\SmsSender;

class FakeSmsSender implements SmsSender
{
    /** @var list<array{phone: string, message: string}> */
    public array $sent = [];

    public function send(string $phone, string $message): void
    {
        $this->sent[] = ['phone' => $phone, 'message' => $message];
    }

    public function lastCode(): string
    {
        preg_match('/\b(\d{4})\b/', end($this->sent)['message'], $matches);

        return $matches[1];
    }
}
