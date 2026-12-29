<?php

namespace Tests\Support;

use App\Contracts\PushSender;
use App\Services\Push\PushMessage;

class FakePushSender implements PushSender
{
    /** @var list<array{token: string, message: PushMessage}> */
    public array $sent = [];

    /** @var list<string> Jetons que Firebase déclare périmés */
    public array $expired = [];

    public function send(string $token, PushMessage $message): bool
    {
        $this->sent[] = ['token' => $token, 'message' => $message];

        return ! in_array($token, $this->expired, true);
    }

    /** @return list<string> */
    public function titlesFor(string $token): array
    {
        return array_values(array_map(
            fn (array $item) => $item['message']->title,
            array_filter($this->sent, fn (array $item) => $item['token'] === $token),
        ));
    }
}
