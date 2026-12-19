<?php

namespace App\Console\Commands;

use App\Exceptions\DomainException;
use App\Models\Dispute;
use App\Services\Tracking\Disputes;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

#[Signature('express:resolve-dispute {dispute : Numéro du litige} {resolution : Décision prise}')]
#[Description('Clôt un litige, en attendant le back-office')]
class ResolveDispute extends Command
{
    public function handle(Disputes $disputes): int
    {
        try {
            $disputes->resolve(Dispute::findOrFail($this->argument('dispute')), $this->argument('resolution'));
        } catch (DomainException $e) {
            $this->error($e->getMessage());

            return self::FAILURE;
        }

        $this->info('Litige résolu.');

        return self::SUCCESS;
    }
}
