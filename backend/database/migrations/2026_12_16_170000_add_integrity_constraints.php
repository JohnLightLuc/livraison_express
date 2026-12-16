<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /** Valeurs figées à la date de la migration : un nouvel enum demande une nouvelle migration. */
    private const VALUES = [
        'users' => [
            'account_type' => ['client', 'driver'],
            'status' => ['onboarding', 'pending_review', 'active', 'blocked'],
            'block_reason' => ['documents_expired', 'behaviour', 'fraud', 'non_payment', 'other'],
        ],
        'driver_profiles' => [
            'vehicle' => ['motorcycle', 'tricycle', 'car'],
        ],
        'driver_documents' => [
            'type' => ['identity', 'driving_license', 'vehicle_registration', 'insurance', 'profile_photo'],
            'status' => ['pending', 'approved', 'rejected'],
        ],
        'otp_codes' => [
            'account_type' => ['client', 'driver'],
        ],
    ];

    private const MORPH_COLUMNS = [
        'audit_logs' => ['actor_type', 'subject_type'],
        'personal_access_tokens' => ['tokenable_type'],
    ];

    private const MORPH_NAMES = [
        'App\Models\User' => 'user',
        'App\Models\DriverDocument' => 'driver_document',
    ];

    public function up(): void
    {
        foreach (self::VALUES as $table => $columns) {
            foreach ($columns as $column => $values) {
                $list = "'".implode("', '", $values)."'";
                DB::statement("ALTER TABLE {$table} ADD CONSTRAINT {$table}_{$column}_check CHECK ({$column} IN ({$list}))");
            }
        }

        // Un compte a un motif de blocage si, et seulement si, il est bloqué.
        DB::statement("ALTER TABLE users ADD CONSTRAINT users_block_check CHECK ((status = 'blocked') = (block_reason IS NOT NULL))");

        Schema::table('driver_documents', fn (Blueprint $table) => $table->text('rejection_reason')->nullable()->change());

        $this->renameMorphs(self::MORPH_NAMES);
    }

    public function down(): void
    {
        $this->renameMorphs(array_flip(self::MORPH_NAMES));

        DB::statement('ALTER TABLE driver_documents ALTER COLUMN rejection_reason TYPE varchar(255) USING left(rejection_reason, 255)');
        DB::statement('ALTER TABLE users DROP CONSTRAINT users_block_check');

        foreach (self::VALUES as $table => $columns) {
            foreach (array_keys($columns) as $column) {
                DB::statement("ALTER TABLE {$table} DROP CONSTRAINT {$table}_{$column}_check");
            }
        }
    }

    /** @param array<string, string> $names */
    private function renameMorphs(array $names): void
    {
        foreach (self::MORPH_COLUMNS as $table => $columns) {
            foreach ($columns as $column) {
                foreach ($names as $from => $to) {
                    DB::table($table)->where($column, $from)->update([$column => $to]);
                }
            }
        }
    }
};
