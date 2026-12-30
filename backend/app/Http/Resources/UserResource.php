<?php

namespace App\Http\Resources;

use App\Enums\AccountType;
use App\Models\User;
use App\Services\DriverCredit;
use App\Support\Contacts;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin User */
class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'account_type' => $this->account_type,
            'phone' => $this->phone,
            'last_name' => $this->last_name,
            'first_name' => $this->first_name,
            'status' => $this->status,
            'block' => $this->isBlocked() ? [
                'reason' => $this->block_reason,
                'label' => $this->block_reason->label(),
                'note' => $this->block_note,
                'support' => Contacts::support(),
            ] : null,
            'driver' => $this->account_type === AccountType::Driver ? [
                'code' => $this->driverProfile?->code,
                'zone' => $this->driverProfile?->zone,
                'vehicle' => $this->driverProfile?->vehicle,
                'has_insulated_bag' => (bool) $this->driverProfile?->has_insulated_bag,
                'submitted_at' => $this->driverProfile?->submitted_at?->toIso8601String(),
                'is_online' => (bool) $this->driverProfile?->is_online,
                'credit' => app(DriverCredit::class)->balance($this->resource),
                'documents' => DriverDocumentResource::collection($this->documents),
            ] : null,
        ];
    }
}
