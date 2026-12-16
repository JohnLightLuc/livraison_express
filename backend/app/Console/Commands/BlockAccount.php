<?php

namespace App\Console\Commands;

use App\Enums\BlockReason;
use App\Models\User;
use App\Services\AccountBlocking;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

#[Signature('express:block {user : Identifiant du compte} {reason : documents_expired, behaviour, fraud, non_payment ou other} {--note= : Précision affichée à l\'utilisateur}')]
#[Description('Bloque un compte client ou livreur')]
class BlockAccount extends Command
{
    public function handle(AccountBlocking $blocking): int
    {
        $reason = BlockReason::tryFrom($this->argument('reason'));

        if ($reason === null) {
            $this->error('Motif inconnu.');

            return self::FAILURE;
        }

        $blocking->block(User::findOrFail($this->argument('user')), $reason, $this->option('note'));
        $this->info('Compte bloqué.');

        return self::SUCCESS;
    }
}
