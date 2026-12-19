<?php

namespace App\Http\Resources;

use App\Models\Delivery;
use App\Models\User;
use App\Services\Settings;
use App\Services\Routing\EstimatedRouteProvider;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Course vue par le client ou par le livreur choisi.
 *
 * @mixin Delivery
 */
class DeliveryResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $isClient = $request->user()->id === $this->client_id;

        return [
            'id' => $this->id,
            'status' => $this->status,
            'mode' => $this->mode,
            'mode_label' => $this->mode_label,
            'vehicle' => $this->vehicle,
            'pickup' => ['lat' => $this->pickup_lat, 'lng' => $this->pickup_lng, 'address' => $this->pickup_address],
            'dropoff' => ['lat' => $this->dropoff_lat, 'lng' => $this->dropoff_lng, 'address' => $this->dropoff_address],
            'recipient' => $isClient || $this->status->isOngoing()
                ? ['name' => $this->recipient_name, 'phone' => $this->recipient_phone]
                : null,
            'needs_insulated_bag' => $this->needs_insulated_bag,
            'note' => $this->note,
            'distance_m' => $this->distance_m,
            'duration_s' => $this->duration_s,
            'polyline' => $this->quote->polyline,
            'recommended_price' => $this->recommended_price,
            'proposed_price' => $this->proposed_price,
            'final_price' => $this->final_price,
            'created_at' => $this->created_at->toIso8601String(),
            'respond_until' => $this->respond_until->toIso8601String(),
            'expires_at' => $this->expires_at->toIso8601String(),
            'accepted_at' => $this->accepted_at?->toIso8601String(),
            'deliver_before' => $this->accepted_at?->addMinutes($this->mode_minutes)->toIso8601String(),
            'cancelled_by' => $this->cancelled_by,
            'cancel_reason' => $this->cancel_reason,
            'delivered_at' => $this->delivered_at?->toIso8601String(),
            'recipient_confirmed_at' => $this->recipient_confirmed_at?->toIso8601String(),
            'photos' => ['pickup' => $this->pickup_photo_path !== null, 'delivery' => $this->delivery_photo_path !== null],
            'dispute' => $this->dispute(),
            'delivery_code' => $this->when($isClient, $this->delivery_code),
            'requires_code' => $this->delivery_code !== null,
            'requires_photo' => $this->when(! $isClient, fn () => (bool) app(Settings::class)->get('proof_photo')),
            'fee' => $this->when(! $isClient, $this->fee_amount),
            'settlement' => $this->when(! $isClient, fn () => $this->delivered_at === null ? null : [
                'cash' => $this->final_price,
                'fee' => $this->fee_amount,
                'net' => $this->final_price - $this->fee_amount,
            ]),
            'offers' => $this->when($isClient, fn () => OfferResource::collection($this->pendingOffers)),
            'driver' => $this->when($isClient, fn () => $this->driver === null ? null : [
                'name' => $this->driver->shortName(),
                ...$this->contact($this->driver),
                'vehicle' => $this->driver->driverProfile->vehicle,
                ...$this->driver->reputation(),
                'position' => $this->driverPosition(),
                'eta_s' => $this->eta(),
            ]),
            'my_rating' => $isClient ? $this->rating : $this->client_rating,
            'client' => $this->when(! $isClient, fn () => $this->contact($this->client)),
        ];
    }

    /**
     * Les numéros ne sont partagés que pendant la course.
     *
     * @return array{first_name: string|null, phone: string|null}
     */
    private function contact(User $user): array
    {
        return [
            'first_name' => $user->first_name,
            'phone' => $this->status->isOngoing() ? $user->phone : null,
        ];
    }

    /** @return array{lat: float, lng: float, at: string|null}|null */
    private function driverPosition(): ?array
    {
        $profile = $this->driver->driverProfile;

        return $this->status->isOngoing() && $profile->lat !== null
            ? ['lat' => $profile->lat, 'lng' => $profile->lng, 'at' => $profile->located_at?->toIso8601String()]
            : null;
    }

    /** Secondes estimées jusqu'au prochain arrêt : le retrait, puis la destination. */
    private function eta(): ?int
    {
        return $this->driverPosition() === null ? null : app(EstimatedRouteProvider::class)
            ->route($this->driver->driverProfile->position(), $this->resource->nextStop())->durationSeconds;
    }

    /** @return array<string, mixed>|null */
    private function dispute(): ?array
    {
        $dispute = $this->disputes->last();

        return $dispute === null ? null : [
            'id' => $dispute->id,
            'opened_by' => $dispute->opened_by,
            'category' => $dispute->category,
            'label' => $dispute->category->label(),
            'description' => $dispute->description,
            'resolution' => $dispute->resolution,
        ];
    }
}
