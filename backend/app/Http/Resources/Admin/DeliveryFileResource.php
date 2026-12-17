<?php

namespace App\Http\Resources\Admin;

use App\Models\Delivery;
use App\Models\DeliveryStatusChange;
use App\Models\Offer;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;

/**
 * Dossier complet d'une commande, avec les téléphones : l'équipe doit pouvoir appeler chaque personne.
 *
 * @mixin Delivery
 */
class DeliveryFileResource extends DeliverySummaryResource
{
    public function toArray(Request $request): array
    {
        $summary = parent::toArray($request);

        return [
            ...$summary,
            'client' => [...$summary['client'], 'phone' => $this->client->phone],
            'driver' => $this->driver === null ? null : [
                ...$summary['driver'], 'phone' => $this->driver->phone, 'code' => $this->driver->driverProfile->code,
            ],
            'recipient' => ['name' => $this->recipient_name, 'phone' => $this->recipient_phone],
            'mode_label' => $this->mode_label,
            'vehicle_label' => $this->vehicle->label(),
            'distance_m' => $this->distance_m,
            'duration_s' => $this->duration_s,
            'note' => $this->note,
            'needs_insulated_bag' => $this->needs_insulated_bag,
            'requires_code' => $this->delivery_code !== null,
            'recipient_confirmed_at' => $this->recipient_confirmed_at?->toIso8601String(),
            'recommended_price' => $this->recommended_price,
            'proposed_price' => $this->proposed_price,
            'price_details' => Arr::only($this->quote->breakdown, ['trip', 'base', 'factors', 'surge_pct']) ?: null,
            'photos' => ['pickup' => $this->pickup_photo_path !== null, 'delivery' => $this->delivery_photo_path !== null],
            'timeline' => $this->statusChanges->map(fn (DeliveryStatusChange $change) => [
                'status' => $change->status,
                'label' => $change->status->label(),
                'at' => $change->created_at->toIso8601String(),
            ]),
            'offers' => $this->offers->sortBy('id')->values()->map(fn (Offer $offer) => [
                'id' => $offer->id,
                'driver' => ['id' => $offer->driver_id, 'name' => $offer->driver->shortName()],
                'price' => $offer->price,
                'is_counter' => $offer->is_counter,
                'status' => $offer->status,
                'status_label' => $offer->status->label(),
                'created_at' => $offer->created_at->toIso8601String(),
            ]),
            'disputes' => DisputeResource::collection($this->disputes),
        ];
    }
}
