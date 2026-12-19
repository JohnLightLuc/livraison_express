<?php

namespace App\Models;

use App\Enums\DisputeCategory;
use App\Enums\DisputeParty;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable(['opened_by', 'user_id', 'category', 'description', 'resolution', 'resolved_at'])]
class Dispute extends Model
{
    protected function casts(): array
    {
        return [
            'opened_by' => DisputeParty::class,
            'category' => DisputeCategory::class,
            'resolved_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<Delivery, $this> */
    public function delivery(): BelongsTo
    {
        return $this->belongsTo(Delivery::class);
    }
}
