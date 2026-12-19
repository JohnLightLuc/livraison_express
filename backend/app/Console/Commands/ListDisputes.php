<?php

namespace App\Console\Commands;

use App\Models\Dispute;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

#[Signature('express:disputes')]
#[Description('Liste les litiges ouverts')]
class ListDisputes extends Command
{
    public function handle(): int
    {
        $this->table(
            ['N°', 'Course', 'Ouvert par', 'Motif', 'Description', 'Client', 'Livreur'],
            Dispute::with('delivery.client', 'delivery.driver')->whereNull('resolved_at')->oldest()->get()->map(fn (Dispute $dispute) => [
                $dispute->id, $dispute->delivery_id, $dispute->opened_by->value, $dispute->category->label(),
                $dispute->description, $dispute->delivery->client->phone, $dispute->delivery->driver->phone,
            ]),
        );

        return self::SUCCESS;
    }
}
