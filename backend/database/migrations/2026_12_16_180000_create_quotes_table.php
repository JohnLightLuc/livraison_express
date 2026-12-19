<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('quotes', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->decimal('pickup_lat', 9, 6);
            $table->decimal('pickup_lng', 9, 6);
            $table->string('pickup_zone', 30)->nullable();
            $table->decimal('dropoff_lat', 9, 6);
            $table->decimal('dropoff_lng', 9, 6);
            $table->string('vehicle', 20);
            $table->unsignedInteger('distance_m');
            $table->unsignedInteger('duration_s');
            $table->string('route_source', 20);
            $table->unsignedInteger('price_step');
            $table->jsonb('modes');
            $table->jsonb('breakdown');
            $table->timestamp('expires_at');
            $table->timestamps();
            $table->index(['user_id', 'created_at']);
        });

        DB::statement("ALTER TABLE quotes ADD CONSTRAINT quotes_vehicle_check CHECK (vehicle IN ('motorcycle', 'tricycle', 'car'))");
    }

    public function down(): void
    {
        Schema::dropIfExists('quotes');
    }
};
