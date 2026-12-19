<?php

namespace App\Contracts;

use App\Services\Push\PushMessage;

interface PushSender
{
    /** Envoie [message] au téléphone [token] ; false si le jeton n'est plus valable. */
    public function send(string $token, PushMessage $message): bool;
}
