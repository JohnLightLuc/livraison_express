<?php

namespace App\Http\Resources\Admin;

use App\Models\Delivery;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Course dans le dossier d'un client ou d'un livreur, sans téléphone : il n'est pas utile ici.
 *
 * @mixin Delivery
 */
class DeliverySummaryResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'status' => $this->status,
            'status_label' => $this->status->label(),
            'client' => ['id' => $this->client_id, 'name' => $this->client->shortName()],
            'driver' => $this->driver === null ? null : ['id' => $this->driver_id, 'name' => $this->driver->shortName()],
            'pickup' => $this->pickup_address,
            'dropoff' => $this->dropoff_address,
            'price' => $this->final_price,
            'fee' => $this->fee_amount,
            'cancelled_by' => $this->cancelled_by,
            'cancel_reason' => $this->cancel_reason,
            'rating' => $this->rating,
            'rating_comment' => $this->rating_comment,
            'client_rating' => $this->client_rating,
            'client_rating_comment' => $this->client_rating_comment,
            'created_at' => $this->created_at->toIso8601String(),
            'accepted_at' => $this->accepted_at?->toIso8601String(),
            'delivered_at' => $this->delivered_at?->toIso8601String(),
        ];
    }
}
