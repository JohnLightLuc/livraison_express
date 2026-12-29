<?php

namespace App\Events;

use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Contracts\Events\ShouldDispatchAfterCommit;
use Illuminate\Foundation\Events\Dispatchable;

/** Nouvelle demande pour un livreur. L'application recharge ensuite GET /driver/requests. */
class DeliveryRequested implements ShouldBroadcast, ShouldDispatchAfterCommit
{
    use Dispatchable;

    public function __construct(public readonly string $deliveryId, public readonly int $driverId) {}

    public function broadcastOn(): PrivateChannel
    {
        return new PrivateChannel("user.{$this->driverId}");
    }

    public function broadcastAs(): string
    {
        return 'delivery.requested';
    }

    /** @return array<string, string> */
    public function broadcastWith(): array
    {
        return ['id' => $this->deliveryId];
    }
}
