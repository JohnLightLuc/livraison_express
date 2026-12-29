<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Jeton Firebase d'un téléphone, lié au compte et à la session qui l'ont enregistré. */
#[Fillable(['user_id', 'access_token_id', 'token', 'platform'])]
class DeviceToken extends Model
{
    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
