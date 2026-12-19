<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Filet de sécurité en base : un livreur n'a jamais deux courses en cours.
 *
 * Le code l'assure déjà (verrou sur la course puis sur le livreur, dans le même
 * ordre partout). L'index refuse toute écriture qui y échapperait, même en cas
 * de forte concurrence ou d'appel direct. À remplacer le jour où les courses
 * groupées (réglage max_batch) seront construites.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::statement("CREATE UNIQUE INDEX deliveries_one_ongoing_per_driver ON deliveries (driver_id) WHERE status IN ('accepted', 'to_pickup', 'picked_up', 'delivering')");
    }

    public function down(): void
    {
        DB::statement('DROP INDEX IF EXISTS deliveries_one_ongoing_per_driver');
    }
};
