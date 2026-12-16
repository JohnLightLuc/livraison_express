<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

/** Livreur qui a reçu une demande. */
#[Fillable(['driver_id', 'wave'])]
class DeliveryBroadcast extends Model
{
    public const UPDATED_AT = null;
}
