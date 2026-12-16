<?php

namespace App\Models;

use App\Enums\DocumentStatus;
use App\Enums\DocumentType;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable(['type', 'path', 'status', 'rejection_reason', 'expires_at', 'opened_at', 'reviewed_at'])]
#[Hidden(['path'])]
class DriverDocument extends Model
{
    protected function casts(): array
    {
        return [
            'type' => DocumentType::class,
            'status' => DocumentStatus::class,
            'expires_at' => 'date',
            'opened_at' => 'datetime',
            'reviewed_at' => 'datetime',
        ];
    }

    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** Un document reste valable jusqu'à la fin de son dernier jour. */
    public function isExpired(): bool
    {
        return $this->expires_at !== null && $this->expires_at->lt(today());
    }

    /** @param Builder<self> $query */
    public function scopeExpired(Builder $query): void
    {
        $query->whereDate('expires_at', '<', today());
    }

    public static function allValidFor(User $driver): bool
    {
        return $driver->documents()->get()
            ->filter(fn (self $document) => $document->status === DocumentStatus::Approved && ! $document->isExpired())
            ->count() === count(DocumentType::cases());
    }
}
