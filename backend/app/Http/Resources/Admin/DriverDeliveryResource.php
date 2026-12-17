<?php

namespace App\Http\Resources\Admin;

use App\Models\Delivery;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Course dans le dossier d'un livreur, sans téléphone : il n'est pas utile ici.
 *
 * @mixin Delivery
 */
class DriverDeliveryResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'status' => $this->status,
            'status_label' => $this->status->label(),
            'client' => $this->client->shortName(),
            'pickup' => $this->pickup_address,
            'dropoff' => $this->dropoff_address,
            'price' => $this->final_price,
            'fee' => $this->fee_amount,
            'cancelled_by' => $this->cancelled_by,
            'cancel_reason' => $this->cancel_reason,
            'rating' => $this->rating,
            'rating_comment' => $this->rating_comment,
            'accepted_at' => $this->accepted_at?->toIso8601String(),
            'delivered_at' => $this->delivered_at?->toIso8601String(),
        ];
    }
}
