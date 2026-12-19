<?php

namespace App\Models;

use App\Enums\CancelledBy;
use App\Enums\DeliveryStatus;
use App\Enums\OfferStatus;
use App\Enums\Vehicle;
use App\Support\Coordinates;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Scope;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Concerns\HasUlids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'client_id', 'driver_id', 'quote_id', 'mode', 'mode_label', 'mode_minutes', 'vehicle',
    'pickup_lat', 'pickup_lng', 'pickup_address', 'dropoff_lat', 'dropoff_lng', 'dropoff_address',
    'distance_m', 'duration_s', 'recipient_name', 'recipient_phone', 'note', 'needs_insulated_bag',
    'recommended_price', 'min_price', 'max_price', 'price_step', 'proposed_price', 'final_price',
    'status', 'respond_until', 'expires_at', 'accepted_at', 'cancelled_at', 'cancelled_by', 'cancel_reason',
    'fee_amount', 'tracking_token', 'delivery_code', 'pickup_photo_path', 'delivery_photo_path', 'delivered_at', 'recipient_confirmed_at',
    'rating', 'rating_comment', 'rated_at', 'client_rating', 'client_rating_comment', 'client_rated_at',
])]
class Delivery extends Model
{
    use HasUlids;

    // Même valeur que la base, pour la réponse qui suit la création.
    protected $attributes = ['needs_insulated_bag' => false];

    protected function casts(): array
    {
        return [
            'vehicle' => Vehicle::class,
            'status' => DeliveryStatus::class,
            'cancelled_by' => CancelledBy::class,
            'needs_insulated_bag' => 'boolean',
            'pickup_lat' => 'float',
            'pickup_lng' => 'float',
            'dropoff_lat' => 'float',
            'dropoff_lng' => 'float',
            'respond_until' => 'datetime',
            'expires_at' => 'datetime',
            'accepted_at' => 'datetime',
            'cancelled_at' => 'datetime',
            'delivered_at' => 'datetime',
            'recipient_confirmed_at' => 'datetime',
            'rated_at' => 'datetime',
            'client_rated_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<User, $this> */
    public function client(): BelongsTo
    {
        return $this->belongsTo(User::class, 'client_id');
    }

    /** @return BelongsTo<User, $this> */
    public function driver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'driver_id');
    }

    /** @return BelongsTo<Quote, $this> */
    public function quote(): BelongsTo
    {
        return $this->belongsTo(Quote::class);
    }

    /** @return HasMany<Offer, $this> */
    public function offers(): HasMany
    {
        return $this->hasMany(Offer::class);
    }

    /** @return HasMany<Offer, $this> */
    public function pendingOffers(): HasMany
    {
        return $this->offers()->where('status', OfferStatus::Pending)->orderBy('price')->orderBy('id');
    }

    /** @return HasMany<DeliveryBroadcast, $this> */
    public function broadcasts(): HasMany
    {
        return $this->hasMany(DeliveryBroadcast::class);
    }

    /** @return HasMany<DeliveryStatusChange, $this> */
    public function statusChanges(): HasMany
    {
        return $this->hasMany(DeliveryStatusChange::class)->orderBy('id');
    }

    /** @return HasMany<Dispute, $this> */
    public function disputes(): HasMany
    {
        return $this->hasMany(Dispute::class)->orderBy('id');
    }

    public function pickup(): Coordinates
    {
        return new Coordinates($this->pickup_lat, $this->pickup_lng);
    }

    public function dropoff(): Coordinates
    {
        return new Coordinates($this->dropoff_lat, $this->dropoff_lng);
    }

    /** Prochain arrêt du livreur : le retrait, puis la destination. */
    public function nextStop(): Coordinates
    {
        return in_array($this->status, [DeliveryStatus::Accepted, DeliveryStatus::ToPickup], true) ? $this->pickup() : $this->dropoff();
    }

    /** Les livreurs peuvent encore répondre. */
    public function acceptsOffers(): bool
    {
        return $this->status->isOpen() && now()->lt($this->respond_until);
    }

    /** Le client peut encore choisir un livreur. */
    public function acceptsChoice(): bool
    {
        return $this->status->isOpen() && now()->lt($this->expires_at);
    }

    /**
     * Une demande expirée compte comme terminée, même si la tâche qui la ferme n'est pas encore passée.
     *
     * @param  Builder<Delivery>  $query
     */
    #[Scope]
    protected function finished(Builder $query): void
    {
        $query->where(fn (Builder $query) => $query
            ->whereIn('status', [DeliveryStatus::Delivered, DeliveryStatus::Cancelled, DeliveryStatus::Disputed])
            ->orWhere(fn (Builder $query) => $query
                ->whereIn('status', [DeliveryStatus::Requested, DeliveryStatus::Negotiating])
                ->where('expires_at', '<=', now())));
    }

    /**
     * Filtre « en cours » ou « terminées » des listes de courses.
     *
     * @param  Builder<Delivery>  $query
     */
    #[Scope]
    protected function inState(Builder $query, ?string $state): void
    {
        match ($state) {
            'finished' => $query->finished(),
            'ongoing' => $query->whereNot(fn (Builder $query) => $query->finished()),
            null => null,
        };
    }

    /**
     * Change le statut et conserve la date et l'auteur du changement.
     *
     * @param  array<string, mixed>  $attributes
     */
    public function moveTo(DeliveryStatus $status, ?User $by, array $attributes = []): void
    {
        $this->fill([...$attributes, 'status' => $status])->save();
        $this->statusChanges()->create(['status' => $status, 'user_id' => $by?->id]);
    }
}
