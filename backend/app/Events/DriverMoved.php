<?php

namespace App\Events;

use App\Support\Coordinates;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;

/** Nouvelle position du livreur, envoyée au client pendant la course seulement. */
class DriverMoved implements ShouldBroadcast
{
    use Dispatchable;

    public function __construct(private string $deliveryId, private int $clientId, private Coordinates $position) {}

    public function broadcastOn(): PrivateChannel
    {
        return new PrivateChannel("user.{$this->clientId}");
    }

    public function broadcastAs(): string
    {
        return 'driver.moved';
    }

    /** @return array<string, string|float> */
    public function broadcastWith(): array
    {
        return ['id' => $this->deliveryId, 'lat' => $this->position->lat, 'lng' => $this->position->lng];
    }
}
