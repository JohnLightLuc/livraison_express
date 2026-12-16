<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** Besoins de l'application client : tracé, sac isotherme, note, et les mêmes codes que les applications. */
return new class extends Migration
{
    private const VEHICLE_TABLES = ['driver_profiles', 'quotes', 'deliveries'];

    public function up(): void
    {
        Schema::table('quotes', fn (Blueprint $table) => $table->text('polyline')->nullable());
        Schema::table('driver_profiles', fn (Blueprint $table) => $table->boolean('has_insulated_bag')->default(false));
        Schema::table('deliveries', function (Blueprint $table) {
            $table->string('recipient_name', 100)->nullable()->change();
            $table->boolean('needs_insulated_bag')->default(false);
            $table->unsignedSmallInteger('rating')->nullable();
            $table->string('rating_comment', 500)->nullable();
            $table->timestamp('rated_at')->nullable();
        });
        DB::statement('ALTER TABLE deliveries ADD CONSTRAINT deliveries_rating_check CHECK (rating IS NULL OR (rating BETWEEN 1 AND 5 AND delivered_at IS NOT NULL))');

        $this->rename('motorcycle', 'moto', 'economique', 'economy');
    }

    public function down(): void
    {
        $this->rename('moto', 'motorcycle', 'economy', 'economique');

        DB::statement('ALTER TABLE deliveries DROP CONSTRAINT deliveries_rating_check');
        DB::statement("UPDATE deliveries SET recipient_name = '' WHERE recipient_name IS NULL");
        Schema::table('deliveries', function (Blueprint $table) {
            $table->dropColumn(['needs_insulated_bag', 'rating', 'rating_comment', 'rated_at']);
            $table->string('recipient_name', 100)->nullable(false)->change();
        });
        Schema::table('driver_profiles', fn (Blueprint $table) => $table->dropColumn('has_insulated_bag'));
        Schema::table('quotes', fn (Blueprint $table) => $table->dropColumn('polyline'));
    }

    private function rename(string $oldVehicle, string $vehicle, string $oldMode, string $mode): void
    {
        foreach (self::VEHICLE_TABLES as $table) {
            DB::statement("ALTER TABLE {$table} DROP CONSTRAINT {$table}_vehicle_check");
            DB::table($table)->where('vehicle', $oldVehicle)->update(['vehicle' => $vehicle]);
            DB::statement("ALTER TABLE {$table} ADD CONSTRAINT {$table}_vehicle_check CHECK (vehicle IN ('{$vehicle}', 'tricycle', 'car'))");
        }

        DB::table('deliveries')->where('mode', $oldMode)->update(['mode' => $mode]);
        DB::update(
            "UPDATE quotes SET modes = (
                SELECT jsonb_agg(CASE WHEN m->>'key' = ? THEN jsonb_set(m, '{key}', to_jsonb(?::text)) ELSE m END ORDER BY position)
                FROM jsonb_array_elements(modes) WITH ORDINALITY AS list(m, position)
            ) WHERE jsonb_path_exists(modes, '$[*] ? (@.key == \$key)', jsonb_build_object('key', ?::text))",
            [$oldMode, $mode, $oldMode],
        );

        foreach (["mode.{$oldMode}." => "mode.{$mode}.", "vehicle.{$oldVehicle}." => "vehicle.{$vehicle}."] as $old => $new) {
            DB::update('UPDATE settings SET key = replace(key, ?, ?) WHERE starts_with(key, ?)', [$old, $new, $old]);
        }
    }
};
