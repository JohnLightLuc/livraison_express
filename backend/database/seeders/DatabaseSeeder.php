<?php

namespace Database\Seeders;

use App\Enums\DocumentStatus;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /** Comptes de démonstration pour le développement. */
    public function run(): void
    {
        User::factory()->create(['phone' => '+2250700000001', 'last_name' => 'Koné', 'first_name' => 'Awa']);
        User::factory()->driver()->withDocuments(DocumentStatus::Approved)
            ->create(['phone' => '+2250700000002', 'last_name' => 'Kouassi', 'first_name' => 'Yao']);
    }
}
