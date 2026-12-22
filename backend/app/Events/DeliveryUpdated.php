<?php

namespace App\Events;

use App\Enums\DeliveryStatus;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Contracts\Events\ShouldDispatchAfterCommit;
use Illuminate\Foundation\Events\Dispatchable;

/** Nouvelle réponse ou changement de statut. L'application recharge ensuite la course. */
class DeliveryUpdated implements ShouldBroadcast, ShouldDispatchAfterCommit
{
    use Dispatchable;

    /** @param list<int> $userIds */
    public function __construct(public readonly string $deliveryId, public readonly DeliveryStatus $status, public readonly array $userIds) {}

    /** @return list<PrivateChannel> */
    public function broadcastOn(): array
    {
        return array_map(fn (int $id) => new PrivateChannel("user.{$id}"), $this->userIds);
    }

    public function broadcastAs(): string
    {
        return 'delivery.updated';
    }

    /** @return array<string, string> */
    public function broadcastWith(): array
    {
        return ['id' => $this->deliveryId, 'status' => $this->status->value];
    }
}
