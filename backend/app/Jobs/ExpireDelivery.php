<?php

namespace App\Jobs;

use App\Models\Delivery;
use App\Services\Negotiation\Negotiation;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class ExpireDelivery implements ShouldQueue
{
    use Queueable;

    public int $tries = 5;

    public function __construct(public string $deliveryId) {}

    public function handle(Negotiation $negotiation): void
    {
        $delivery = Delivery::findOrFail($this->deliveryId);

        // Une réponse a prolongé le délai : on repasse à la nouvelle échéance.
        if ($delivery->acceptsChoice()) {
            $this->release($delivery->expires_at);

            return;
        }

        $negotiation->expire($delivery);
    }
}
