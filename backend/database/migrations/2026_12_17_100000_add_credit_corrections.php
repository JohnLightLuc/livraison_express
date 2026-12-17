<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('credit_transactions', function (Blueprint $table) {
            // Unique : une recharge ne s'annule qu'une fois.
            $table->foreignId('corrects_id')->nullable()->unique()->constrained('credit_transactions')->restrictOnDelete();
            $table->text('reason')->nullable();
        });
        $this->allowTypes("'recharge', 'bonus', 'fee', 'correction'");
        DB::statement("ALTER TABLE credit_transactions ADD CONSTRAINT credit_transactions_correction_check CHECK (
            (type = 'correction') = (corrects_id IS NOT NULL) AND (type = 'correction') = (reason IS NOT NULL)
            AND (type <> 'correction' OR amount < 0)
        )");
    }

    /** Refusé s'il existe des corrections : les supprimer rendrait aux livreurs un crédit annulé. */
    public function down(): void
    {
        if (DB::table('credit_transactions')->where('type', 'correction')->exists()) {
            throw new RuntimeException('Des corrections de recharge existent : retour en arrière impossible.');
        }

        DB::statement('ALTER TABLE credit_transactions DROP CONSTRAINT credit_transactions_correction_check');
        $this->allowTypes("'recharge', 'bonus', 'fee'");
        Schema::table('credit_transactions', function (Blueprint $table) {
            $table->dropConstrainedForeignId('corrects_id');
            $table->dropColumn('reason');
        });
    }

    private function allowTypes(string $types): void
    {
        DB::statement('ALTER TABLE credit_transactions DROP CONSTRAINT credit_transactions_type_check');
        DB::statement("ALTER TABLE credit_transactions ADD CONSTRAINT credit_transactions_type_check CHECK (type IN ({$types}))");
    }
};
