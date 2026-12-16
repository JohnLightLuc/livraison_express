<?php

namespace App\Http\Resources;

use App\Models\Offer;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Offre vue par le client. Le téléphone du livreur n'est donné qu'après le choix.
 *
 * @mixin Offer
 */
class OfferResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'price' => $this->price,
            'is_counter' => $this->is_counter,
            'pickup_distance_m' => $this->pickup_distance_m,
            'pickup_eta_s' => $this->pickup_eta_s,
            'driver' => [
                'name' => $this->driver->shortName(),
                'first_name' => $this->driver->first_name,
                'vehicle' => $this->driver->driverProfile->vehicle,
                ...$this->driver->reputation(),
            ],
        ];
    }
}
