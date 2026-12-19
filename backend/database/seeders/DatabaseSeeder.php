<?php

namespace Database\Seeders;

use App\Enums\DocumentStatus;
use App\Models\User;
use App\Services\DriverCredit;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /** Comptes de démonstration pour le développement. */
    public function run(): void
    {
        User::factory()->create(['phone' => '+2250700000001', 'last_name' => 'Koné', 'first_name' => 'Awa']);
        $driver = User::factory()->driver()->withDocuments(DocumentStatus::Approved)
            ->create(['phone' => '+2250700000002', 'last_name' => 'Kouassi', 'first_name' => 'Yao']);

        // Crédit de départ : sans lui, le livreur de démonstration ne peut pas passer en ligne.
        app(DriverCredit::class)->recharge($driver, 5000);
    }
}
