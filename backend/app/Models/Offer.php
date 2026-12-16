<?php

namespace App\Models;

use App\Enums\OfferStatus;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Réponse d'un livreur : accord sur le prix du client ou contre-offre. */
#[Fillable(['driver_id', 'price', 'is_counter', 'status', 'pickup_distance_m', 'pickup_eta_s'])]
class Offer extends Model
{
    protected function casts(): array
    {
        return [
            'status' => OfferStatus::class,
            'is_counter' => 'boolean',
        ];
    }

    /** @return BelongsTo<Delivery, $this> */
    public function delivery(): BelongsTo
    {
        return $this->belongsTo(Delivery::class);
    }

    /** @return BelongsTo<User, $this> */
    public function driver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'driver_id');
    }
}
