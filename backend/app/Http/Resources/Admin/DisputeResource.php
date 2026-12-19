<?php

namespace App\Http\Resources\Admin;

use App\Models\Dispute;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Dispute */
class DisputeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'category' => $this->category,
            'category_label' => $this->category->label(),
            'opened_by' => $this->opened_by,
            'opened_by_label' => $this->opened_by->label(),
            'description' => $this->description,
            'resolution' => $this->resolution,
            'created_at' => $this->created_at->toIso8601String(),
            'resolved_at' => $this->resolved_at?->toIso8601String(),
            'delivery' => DeliverySummaryResource::make($this->whenLoaded('delivery')),
        ];
    }
}
