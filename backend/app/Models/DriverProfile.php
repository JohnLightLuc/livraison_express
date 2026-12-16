<?php

namespace App\Models;

use App\Enums\Vehicle;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable(['code', 'zone', 'vehicle', 'submitted_at'])]
class DriverProfile extends Model
{
    protected function casts(): array
    {
        return [
            'vehicle' => Vehicle::class,
            'submitted_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
