<?php

namespace App\Jobs;

use App\Models\Delivery;
use App\Services\Negotiation\Matching;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class BroadcastDelivery implements ShouldQueue
{
    use Queueable;

    public function __construct(public string $deliveryId, public int $wave) {}

    public function handle(Matching $matching): void
    {
        $matching->broadcast(Delivery::findOrFail($this->deliveryId), $this->wave);
    }
}
