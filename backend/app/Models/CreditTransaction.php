<?php

namespace App\Models;

use App\Enums\CreditType;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;

/** Mouvement de crédit, jamais modifié après son enregistrement. */
#[Fillable(['type', 'amount', 'delivery_id'])]
class CreditTransaction extends Model
{
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return ['type' => CreditType::class];
    }
}
