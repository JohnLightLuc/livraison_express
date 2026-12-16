<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const STATUSES = "('requested', 'negotiating', 'accepted', 'cancelled')";

    public function up(): void
    {
        Schema::table('driver_profiles', function (Blueprint $table) {
            $table->boolean('is_online')->default(false);
            $table->decimal('lat', 9, 6)->nullable();
            $table->decimal('lng', 9, 6)->nullable();
            $table->timestamp('located_at')->nullable();
            $table->index(['is_online', 'lat', 'lng']);
        });

        Schema::create('credit_transactions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->constrained('users')->restrictOnDelete();
            $table->string('type', 20);
            $table->integer('amount');
            $table->timestamp('created_at');
            $table->index(['driver_id', 'created_at']);
        });

        Schema::create('deliveries', function (Blueprint $table) {
            $table->ulid('id')->primary();
            $table->foreignId('client_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('driver_id')->nullable()->constrained('users')->restrictOnDelete();
            $table->foreignUlid('quote_id')->constrained()->restrictOnDelete();
            $table->string('status', 20)->index();
            $table->string('mode', 30);
            $table->string('mode_label', 50);
            $table->unsignedInteger('mode_minutes');
            $table->string('vehicle', 20);
            $table->decimal('pickup_lat', 9, 6);
            $table->decimal('pickup_lng', 9, 6);
            $table->string('pickup_address');
            $table->decimal('dropoff_lat', 9, 6);
            $table->decimal('dropoff_lng', 9, 6);
            $table->string('dropoff_address');
            $table->unsignedInteger('distance_m');
            $table->unsignedInteger('duration_s');
            $table->string('recipient_name', 100);
            $table->string('recipient_phone', 20);
            $table->string('note', 500)->nullable();
            $table->unsignedInteger('recommended_price');
            $table->unsignedInteger('min_price');
            $table->unsignedInteger('max_price');
            $table->unsignedInteger('price_step');
            $table->unsignedInteger('proposed_price');
            $table->unsignedInteger('final_price')->nullable();
            $table->timestamp('respond_until');
            $table->timestamp('expires_at');
            $table->timestamp('accepted_at')->nullable();
            $table->timestamp('cancelled_at')->nullable();
            $table->string('cancelled_by', 20)->nullable();
            $table->string('cancel_reason')->nullable();
            $table->timestamps();
            $table->index(['client_id', 'created_at']);
            $table->index(['driver_id', 'status']);
        });

        Schema::create('delivery_status_changes', function (Blueprint $table) {
            $table->id();
            $table->foreignUlid('delivery_id')->constrained()->cascadeOnDelete();
            $table->string('status', 20);
            $table->foreignId('user_id')->nullable()->constrained()->restrictOnDelete();
            $table->timestamp('created_at');
            $table->index('delivery_id');
        });

        Schema::create('delivery_broadcasts', function (Blueprint $table) {
            $table->id();
            $table->foreignUlid('delivery_id')->constrained()->cascadeOnDelete();
            $table->foreignId('driver_id')->constrained('users')->restrictOnDelete();
            $table->unsignedSmallInteger('wave');
            $table->timestamp('created_at');
            $table->unique(['delivery_id', 'driver_id']);
            $table->index('driver_id');
        });

        Schema::create('offers', function (Blueprint $table) {
            $table->id();
            $table->foreignUlid('delivery_id')->constrained()->cascadeOnDelete();
            $table->foreignId('driver_id')->constrained('users')->restrictOnDelete();
            $table->unsignedInteger('price');
            $table->boolean('is_counter');
            $table->string('status', 20);
            $table->unsignedInteger('pickup_distance_m');
            $table->unsignedInteger('pickup_eta_s');
            $table->timestamps();
            $table->index(['delivery_id', 'driver_id']);
            $table->index(['driver_id', 'status']);
        });

        foreach ([
            ['credit_transactions', 'type', "type IN ('recharge', 'bonus')"],
            ['deliveries', 'status', 'status IN '.self::STATUSES],
            ['deliveries', 'vehicle', "vehicle IN ('motorcycle', 'tricycle', 'car')"],
            ['deliveries', 'cancelled_by', "cancelled_by IN ('client', 'driver', 'expiration')"],
            ['deliveries', 'cancellation', "(status = 'cancelled') = (cancelled_by IS NOT NULL)"],
            ['deliveries', 'acceptance', "status <> 'accepted' OR (driver_id IS NOT NULL AND final_price IS NOT NULL)"],
            ['delivery_status_changes', 'status', 'status IN '.self::STATUSES],
            ['offers', 'status', "status IN ('pending', 'accepted', 'rejected', 'replaced', 'withdrawn', 'expired')"],
        ] as [$table, $name, $rule]) {
            DB::statement("ALTER TABLE {$table} ADD CONSTRAINT {$table}_{$name}_check CHECK ({$rule})");
        }

        // Une seule demande active par devis, une seule offre en attente par livreur et par course.
        DB::statement("CREATE UNIQUE INDEX deliveries_active_quote_unique ON deliveries (quote_id) WHERE status <> 'cancelled'");
        DB::statement("CREATE UNIQUE INDEX offers_pending_unique ON offers (delivery_id, driver_id) WHERE status = 'pending'");
    }

    public function down(): void
    {
        Schema::dropIfExists('offers');
        Schema::dropIfExists('delivery_broadcasts');
        Schema::dropIfExists('delivery_status_changes');
        Schema::dropIfExists('deliveries');
        Schema::dropIfExists('credit_transactions');
        Schema::table('driver_profiles', function (Blueprint $table) {
            $table->dropIndex(['is_online', 'lat', 'lng']);
            $table->dropColumn(['is_online', 'lat', 'lng', 'located_at']);
        });
    }
};
