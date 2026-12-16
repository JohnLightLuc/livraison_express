<?php

namespace App\Http\Resources;

use App\Models\DriverDocument;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin DriverDocument */
class DriverDocumentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'type' => $this->type,
            'label' => $this->type->label(),
            'status' => $this->status,
            'rejection_reason' => $this->rejection_reason,
            'expires_at' => $this->expires_at?->toDateString(),
        ];
    }
}
