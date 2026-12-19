<?php

namespace App\Http\Resources;

use App\Models\Delivery;
use App\Services\Settings;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Demande vue par un livreur avant le choix du client : aucune donnée personnelle.
 *
 * @mixin Delivery
 */
class DriverRequestResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'pickup' => ['lat' => $this->pickup_lat, 'lng' => $this->pickup_lng, 'address' => $this->pickup_address],
            'dropoff' => ['lat' => $this->dropoff_lat, 'lng' => $this->dropoff_lng, 'address' => $this->dropoff_address],
            'pickup_distance_m' => $this->pickup_distance_m,
            'distance_m' => $this->distance_m,
            'duration_s' => $this->duration_s,
            'polyline' => $this->quote->polyline,
            'mode' => ['key' => $this->mode, 'label' => $this->mode_label, 'minutes' => $this->mode_minutes],
            'needs_insulated_bag' => $this->needs_insulated_bag,
            'price' => $this->proposed_price,
            'recommended_price' => $this->recommended_price,
            'min_price' => $this->min_price,
            'max_price' => $this->max_price,
            'price_step' => $this->price_step,
            'counters_left' => $this->counters_left,
            'my_offer' => $this->my_offer,
            'fee_pct' => app(Settings::class)->get('fee_pct'),
            'respond_until' => $this->respond_until->toIso8601String(),
            // Durée, pour un compte à rebours juste même si l'heure du téléphone est fausse.
            'respond_in_s' => max(0, (int) now()->diffInSeconds($this->respond_until)),
        ];
    }
}
