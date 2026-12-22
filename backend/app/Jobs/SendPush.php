<?php

namespace App\Jobs;

use App\Contracts\PushSender;
use App\Models\DeviceToken;
use App\Services\Push\PushMessage;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

/** Envoie une notification à tous les téléphones connectés au compte. */
class SendPush implements ShouldQueue
{
    use Queueable;

    public int $tries = 3;

    public int $backoff = 10;

    public function __construct(public int $userId, public PushMessage $message) {}

    public function handle(PushSender $push): void
    {
        DeviceToken::where('user_id', $this->userId)->each(function (DeviceToken $device) use ($push) {
            if (! $push->send($device->token, $this->message)) {
                $device->delete();
            }
        });
    }
}
