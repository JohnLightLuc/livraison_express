<?php

namespace App\Http\Resources\Admin;

use App\Enums\AccountType;
use App\Models\DriverDocument;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Client ou livreur vu par l'équipe. L'activité et les documents ne sont présents que dans un dossier.
 *
 * @mixin User
 */
class AccountResource extends JsonResource
{
    /** @var array<string, mixed>|null */
    private ?array $activity = null;

    /** @param array<string, mixed> $activity */
    public function withActivity(array $activity): static
    {
        $this->activity = $activity;

        return $this;
    }

    public function toArray(Request $request): array
    {
        $isDriver = $this->account_type === AccountType::Driver;

        return [
            'id' => $this->id,
            'phone' => $this->phone,
            'last_name' => $this->last_name,
            'first_name' => $this->first_name,
            'status' => $this->status,
            'block' => $this->isBlocked() ? [
                'reason' => $this->block_reason,
                'label' => $this->block_reason->label(),
                'note' => $this->block_note,
                'at' => $this->blocked_at->toIso8601String(),
            ] : null,
            'created_at' => $this->created_at->toIso8601String(),
            'code' => $this->when($isDriver, fn () => $this->driverProfile?->code),
            'zone' => $this->when($isDriver, fn () => $this->driverProfile?->zone),
            'zone_label' => $this->when($isDriver, fn () => config('express.zones')[$this->driverProfile?->zone] ?? null),
            'vehicle' => $this->when($isDriver, fn () => $this->driverProfile?->vehicle),
            'vehicle_label' => $this->when($isDriver, fn () => $this->driverProfile?->vehicle?->label()),
            'submitted_at' => $this->when($isDriver, fn () => $this->driverProfile?->submitted_at?->toIso8601String()),
            'activity' => $this->when($this->activity !== null, fn () => $this->activity),
            'documents' => $this->whenLoaded('documents', fn () => $this->documents->map(fn (DriverDocument $document) => [
                'type' => $document->type,
                'label' => $document->type->label(),
                'status' => $document->status,
                'rejection_reason' => $document->rejection_reason,
                'expires_at' => $document->expires_at?->toDateString(),
                'opened_at' => $document->opened_at?->toIso8601String(),
                'reviewed_at' => $document->reviewed_at?->toIso8601String(),
            ])),
        ];
    }
}
