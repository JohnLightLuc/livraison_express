<?php

namespace App\Http\Resources\Admin;

use App\Http\Resources\CreditTransactionResource;
use App\Models\CreditTransaction;
use Illuminate\Http\Request;

/**
 * Mouvement de crédit, avec l'agent et le motif que le livreur ne voit pas.
 *
 * @mixin CreditTransaction
 */
class CreditMovementResource extends CreditTransactionResource
{
    public function toArray(Request $request): array
    {
        return [
            ...parent::toArray($request),
            'staff' => $this->staff?->fullName(),
            'reason' => $this->reason,
        ];
    }
}
