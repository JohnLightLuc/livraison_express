<?php

namespace App\Events;

use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Contracts\Events\ShouldDispatchAfterCommit;
use Illuminate\Foundation\Events\Dispatchable;

/** Recharge ou frais. L'application recharge ensuite GET /driver/wallet. */
class CreditUpdated implements ShouldBroadcast, ShouldDispatchAfterCommit
{
    use Dispatchable;

    public function __construct(private int $driverId, private int $balance) {}

    public function broadcastOn(): PrivateChannel
    {
        return new PrivateChannel("user.{$this->driverId}");
    }

    public function broadcastAs(): string
    {
        return 'credit.updated';
    }

    /** @return array<string, int> */
    public function broadcastWith(): array
    {
        return ['balance' => $this->balance];
    }
}
