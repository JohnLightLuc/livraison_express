<?php

namespace App\Models;

use App\Enums\AccountStatus;
use App\Enums\AccountType;
use App\Enums\BlockReason;
use App\Enums\DeliveryStatus;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['account_type', 'phone', 'last_name', 'first_name', 'status', 'block_reason', 'block_note', 'blocked_at'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory;

    protected function casts(): array
    {
        return [
            'account_type' => AccountType::class,
            'status' => AccountStatus::class,
            'block_reason' => BlockReason::class,
            'blocked_at' => 'datetime',
        ];
    }

    /** @return HasOne<DriverProfile, $this> */
    public function driverProfile(): HasOne
    {
        return $this->hasOne(DriverProfile::class);
    }

    /** @return HasMany<DriverDocument, $this> */
    public function documents(): HasMany
    {
        return $this->hasMany(DriverDocument::class)->orderBy('id');
    }

    /** @return HasMany<CreditTransaction, $this> */
    public function creditTransactions(): HasMany
    {
        return $this->hasMany(CreditTransaction::class, 'driver_id');
    }

    /** @return HasMany<Delivery, $this> */
    public function drivenDeliveries(): HasMany
    {
        return $this->hasMany(Delivery::class, 'driver_id');
    }

    /** Course que le livreur est en train de faire. */
    public function ongoingDelivery(): ?Delivery
    {
        return $this->drivenDeliveries()->whereIn('status', DeliveryStatus::ONGOING)->first();
    }

    public function isBlocked(): bool
    {
        return $this->status === AccountStatus::Blocked;
    }

    /** Statut que mérite le compte, indépendamment d'un éventuel blocage. */
    public function earnedStatus(): AccountStatus
    {
        if ($this->account_type === AccountType::Client) {
            return $this->last_name === null ? AccountStatus::Onboarding : AccountStatus::Active;
        }

        if ($this->driverProfile()->whereNotNull('submitted_at')->doesntExist()) {
            return AccountStatus::Onboarding;
        }

        return DriverDocument::allValidFor($this) ? AccountStatus::Active : AccountStatus::PendingReview;
    }
}
