<?php

namespace App\Console\Commands;

use App\Enums\AccountStatus;
use App\Enums\BlockReason;
use App\Models\User;
use App\Services\AccountBlocking;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

#[Signature('express:block-expired-drivers')]
#[Description("Bloque les livreurs actifs dont le permis ou l'assurance a expiré")]
class BlockExpiredDrivers extends Command
{
    public function handle(AccountBlocking $blocking): int
    {
        User::where('status', AccountStatus::Active)
            ->whereHas('documents', fn ($documents) => $documents->expired())
            ->eachById(fn (User $driver) => $blocking->block($driver, BlockReason::DocumentsExpired));

        return self::SUCCESS;
    }
}
