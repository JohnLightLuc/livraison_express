<?php

namespace App\Http\Resources;

use App\Models\Quote;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Le détail du calcul (breakdown) n'est jamais montré au client.
 *
 * @mixin Quote
 */
class QuoteResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'expires_at' => $this->expires_at->toIso8601String(),
            'distance_m' => $this->distance_m,
            'duration_s' => $this->duration_s,
            'polyline' => $this->polyline,
            'vehicle' => $this->vehicle,
            'price_step' => $this->price_step,
            'modes' => $this->modes,
        ];
    }
}
