<?php

namespace App\Models;

use App\Enums\DeliveryStatus;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['status', 'user_id'])]
class DeliveryStatusChange extends Model
{
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return ['status' => DeliveryStatus::class];
    }
}
