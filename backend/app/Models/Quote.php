<?php

namespace App\Models;

use App\Enums\Vehicle;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'user_id', 'pickup_lat', 'pickup_lng', 'pickup_zone', 'dropoff_lat', 'dropoff_lng', 'vehicle',
    'distance_m', 'duration_s', 'route_source', 'polyline', 'price_step', 'modes', 'breakdown', 'expires_at',
])]
class Quote extends Model
{
    use HasUlids;

    protected function casts(): array
    {
        return [
            'vehicle' => Vehicle::class,
            'modes' => 'array',
            'breakdown' => 'array',
            'expires_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
