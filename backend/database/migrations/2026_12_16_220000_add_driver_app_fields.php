<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** Besoins de l'application livreur : note du client et mêmes codes de documents que l'application. */
return new class extends Migration
{
    private const DOCUMENT_TYPES = [
        'driving_license' => 'license',
        'vehicle_registration' => 'registration',
        'profile_photo' => 'photo',
    ];

    public function up(): void
    {
        Schema::table('deliveries', function (Blueprint $table) {
            $table->unsignedSmallInteger('client_rating')->nullable();
            $table->string('client_rating_comment', 500)->nullable();
            $table->timestamp('client_rated_at')->nullable();
        });
        DB::statement('ALTER TABLE deliveries ADD CONSTRAINT deliveries_client_rating_check CHECK (client_rating IS NULL OR (client_rating BETWEEN 1 AND 5 AND delivered_at IS NOT NULL))');

        $this->renameTypes(self::DOCUMENT_TYPES);
    }

    public function down(): void
    {
        $this->renameTypes(array_flip(self::DOCUMENT_TYPES));

        DB::statement('ALTER TABLE deliveries DROP CONSTRAINT deliveries_client_rating_check');
        Schema::table('deliveries', fn (Blueprint $table) => $table->dropColumn(['client_rating', 'client_rating_comment', 'client_rated_at']));
    }

    /** @param array<string, string> $names */
    private function renameTypes(array $names): void
    {
        DB::statement('ALTER TABLE driver_documents DROP CONSTRAINT driver_documents_type_check');
        foreach ($names as $old => $new) {
            DB::table('driver_documents')->where('type', $old)->update(['type' => $new]);
        }
        $types = implode("', '", ['identity', 'insurance', ...array_values($names)]);
        DB::statement("ALTER TABLE driver_documents ADD CONSTRAINT driver_documents_type_check CHECK (type IN ('{$types}'))");
    }
};
