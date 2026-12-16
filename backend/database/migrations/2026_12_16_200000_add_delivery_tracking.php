<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const OLD_STATUSES = "'requested', 'negotiating', 'accepted', 'cancelled'";

    private const NEW_STATUSES = "'requested', 'negotiating', 'accepted', 'to_pickup', 'picked_up', 'delivering', 'delivered', 'cancelled', 'disputed'";

    public function up(): void
    {
        Schema::table('deliveries', function (Blueprint $table) {
            $table->unsignedInteger('fee_amount')->nullable();
            $table->string('tracking_token', 32)->nullable()->unique();
            $table->string('delivery_code', 4)->nullable();
            $table->string('pickup_photo_path')->nullable();
            $table->string('delivery_photo_path')->nullable();
            $table->timestamp('delivered_at')->nullable();
            $table->timestamp('recipient_confirmed_at')->nullable();
        });

        Schema::table('credit_transactions', function (Blueprint $table) {
            $table->foreignUlid('delivery_id')->nullable()->constrained()->restrictOnDelete();
        });

        Schema::create('disputes', function (Blueprint $table) {
            $table->id();
            $table->foreignUlid('delivery_id')->constrained()->restrictOnDelete();
            $table->string('opened_by', 20);
            $table->foreignId('user_id')->nullable()->constrained()->restrictOnDelete();
            $table->string('category', 20);
            $table->text('description')->nullable();
            $table->text('resolution')->nullable();
            $table->timestamp('resolved_at')->nullable();
            $table->timestamps();
            $table->index('delivery_id');
        });

        $this->check('deliveries', 'status', 'status IN ('.self::NEW_STATUSES.')');
        $this->check('delivery_status_changes', 'status', 'status IN ('.self::NEW_STATUSES.')');
        $this->check('deliveries', 'acceptance', "status IN ('requested', 'negotiating', 'cancelled') OR (driver_id IS NOT NULL AND final_price IS NOT NULL)");
        $this->check('deliveries', 'delivery', "(status IN ('delivered', 'disputed')) = (delivered_at IS NOT NULL)");
        $this->check('credit_transactions', 'type', "type IN ('recharge', 'bonus', 'fee')");
        $this->check('credit_transactions', 'fee', "type <> 'fee' OR (amount <= 0 AND delivery_id IS NOT NULL)");
        $this->check('disputes', 'opened_by', "opened_by IN ('client', 'driver', 'recipient')");
        $this->check('disputes', 'category', "category IN ('not_received', 'damaged', 'extra_charge', 'unpaid', 'other')");

        // Les frais d'une course ne peuvent être prélevés qu'une fois.
        DB::statement("CREATE UNIQUE INDEX credit_transactions_fee_unique ON credit_transactions (delivery_id) WHERE type = 'fee'");
        DB::statement('CREATE UNIQUE INDEX disputes_open_unique ON disputes (delivery_id) WHERE resolved_at IS NULL');
    }

    public function down(): void
    {
        Schema::dropIfExists('disputes');
        DB::statement('ALTER TABLE credit_transactions DROP CONSTRAINT credit_transactions_fee_check');
        Schema::table('credit_transactions', fn (Blueprint $table) => $table->dropConstrainedForeignId('delivery_id'));
        DB::statement('ALTER TABLE deliveries DROP CONSTRAINT deliveries_delivery_check');
        Schema::table('deliveries', fn (Blueprint $table) => $table->dropColumn([
            'fee_amount', 'tracking_token', 'delivery_code', 'pickup_photo_path', 'delivery_photo_path', 'delivered_at', 'recipient_confirmed_at',
        ]));
        $this->check('deliveries', 'status', 'status IN ('.self::OLD_STATUSES.')');
        $this->check('delivery_status_changes', 'status', 'status IN ('.self::OLD_STATUSES.')');
        $this->check('deliveries', 'acceptance', "status <> 'accepted' OR (driver_id IS NOT NULL AND final_price IS NOT NULL)");
        $this->check('credit_transactions', 'type', "type IN ('recharge', 'bonus')");
    }

    private function check(string $table, string $name, string $rule): void
    {
        DB::statement("ALTER TABLE {$table} DROP CONSTRAINT IF EXISTS {$table}_{$name}_check");
        DB::statement("ALTER TABLE {$table} ADD CONSTRAINT {$table}_{$name}_check CHECK ({$rule})");
    }
};
