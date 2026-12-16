<?php

namespace App\Models;

use App\Enums\Vehicle;
use App\Support\Coordinates;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable(['code', 'zone', 'vehicle', 'has_insulated_bag', 'submitted_at', 'is_online', 'lat', 'lng', 'located_at'])]
class DriverProfile extends Model
{
    protected function casts(): array
    {
        return [
            'vehicle' => Vehicle::class,
            'submitted_at' => 'datetime',
            'has_insulated_bag' => 'boolean',
            'is_online' => 'boolean',
            'lat' => 'float',
            'lng' => 'float',
            'located_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** Dernière position connue. Toujours renseignée pour un livreur en ligne. */
    public function position(): Coordinates
    {
        return new Coordinates($this->lat, $this->lng);
    }
}
