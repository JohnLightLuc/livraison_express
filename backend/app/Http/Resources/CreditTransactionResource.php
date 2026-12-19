<?php

namespace App\Http\Resources;

use App\Models\CreditTransaction;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin CreditTransaction */
class CreditTransactionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'type' => $this->type,
            'label' => $this->type->label(),
            'amount' => $this->amount,
            'delivery_id' => $this->delivery_id,
            'created_at' => $this->created_at->toIso8601String(),
        ];
    }
}
