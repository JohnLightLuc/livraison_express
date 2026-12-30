<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payments', function (Blueprint $table) {
            // Envoyé au prestataire comme référence, puis repris comme référence de la recharge.
            $table->uuid('id')->primary();
            $table->foreignId('driver_id')->constrained('users')->restrictOnDelete();
            $table->unsignedInteger('amount');
            $table->string('method', 20);
            $table->string('provider', 20);
            $table->string('provider_id', 100)->nullable();
            $table->string('status', 20)->default('pending');
            $table->timestamps();
            $table->index(['driver_id', 'created_at']);
        });
        DB::statement("ALTER TABLE payments ADD CONSTRAINT payments_status_check CHECK (status IN ('pending', 'succeeded', 'failed'))");
        DB::statement("ALTER TABLE payments ADD CONSTRAINT payments_method_check CHECK (method IN ('wave', 'orange', 'mtn', 'moov', 'djamo'))");
        DB::statement('ALTER TABLE payments ADD CONSTRAINT payments_amount_check CHECK (amount > 0)');

        Schema::table('credit_transactions', function (Blueprint $table) {
            // Pas d'index unique : un dépôt mal saisi puis annulé doit pouvoir être ressaisi.
            $table->string('deposit_reference', 50)->nullable()->index();
        });
        DB::statement("ALTER TABLE credit_transactions ADD CONSTRAINT credit_transactions_deposit_check CHECK (deposit_reference IS NULL OR type = 'recharge')");
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE credit_transactions DROP CONSTRAINT credit_transactions_deposit_check');
        Schema::table('credit_transactions', fn (Blueprint $table) => $table->dropColumn('deposit_reference'));
        Schema::dropIfExists('payments');
    }
};
