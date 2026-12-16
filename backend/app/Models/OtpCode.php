<?php

namespace App\Models;

use App\Enums\AccountType;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\MassPrunable;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['phone', 'account_type', 'code_hash', 'expires_at'])]
class OtpCode extends Model
{
    use MassPrunable;

    protected function casts(): array
    {
        return [
            'account_type' => AccountType::class,
            'expires_at' => 'datetime',
            'consumed_at' => 'datetime',
        ];
    }

    /** @return Builder<self> */
    public function prunable(): Builder
    {
        return self::where('created_at', '<', now()->subDays(2));
    }
}
