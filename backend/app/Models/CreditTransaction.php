<?php

namespace App\Models;

use App\Enums\CreditType;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

/** Mouvement de crédit, jamais modifié après son enregistrement. */
#[Fillable(['type', 'amount', 'delivery_id', 'staff_id', 'reference', 'deposit_reference', 'corrects_id', 'reason'])]
class CreditTransaction extends Model
{
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return ['type' => CreditType::class];
    }

    /** @return BelongsTo<User, $this> */
    public function driver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'driver_id');
    }

    /** @return BelongsTo<Staff, $this> */
    public function staff(): BelongsTo
    {
        return $this->belongsTo(Staff::class);
    }

    /** Mouvement qui annule cette recharge. @return HasOne<self, $this> */
    public function correction(): HasOne
    {
        return $this->hasOne(self::class, 'corrects_id');
    }

    /** Paiement en ligne à l'origine de la recharge. @return BelongsTo<Payment, $this> */
    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class, 'reference');
    }

    /** Bonus offert avec une recharge. @return HasOne<self, $this> */
    public function bonus(): HasOne
    {
        return $this->hasOne(self::class, 'reference', 'reference')->where('type', CreditType::Bonus);
    }
}
