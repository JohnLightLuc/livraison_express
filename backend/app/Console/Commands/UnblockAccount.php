<?php

namespace App\Console\Commands;

use App\Models\User;
use App\Services\AccountBlocking;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

#[Signature('express:unblock {user : Identifiant du compte}')]
#[Description('Débloque un compte client ou livreur')]
class UnblockAccount extends Command
{
    public function handle(AccountBlocking $blocking): int
    {
        $user = User::findOrFail($this->argument('user'));

        if (! $user->isBlocked()) {
            $this->error("Ce compte n'est pas bloqué.");

            return self::FAILURE;
        }

        $blocking->unblock($user);
        $this->info('Statut du compte : '.$user->status->value);

        return self::SUCCESS;
    }
}
