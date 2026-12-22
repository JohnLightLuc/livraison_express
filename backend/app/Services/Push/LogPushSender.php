<?php

namespace App\Services\Push;

use App\Contracts\PushSender;
use Illuminate\Support\Facades\Log;

/** Développement : écrit les notifications dans les journaux au lieu de les envoyer. */
class LogPushSender implements PushSender
{
    public function send(string $token, PushMessage $message): bool
    {
        Log::info("PUSH {$message->channel} « {$message->title} » {$message->body}", ['data' => $message->data, 'token' => substr($token, 0, 12).'…']);

        return true;
    }
}
