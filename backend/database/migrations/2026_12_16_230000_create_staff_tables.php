<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /** Droits de départ (docs/REGLES.md, section 12). L'administrateur les a tous, sans ligne en base. */
    private const PERMISSIONS = [
        'operations' => ['view_orders', 'manage_pricing', 'review_drivers', 'recharge_drivers', 'block_clients'],
        'support' => ['view_orders', 'block_clients'],
        'finance' => ['view_orders', 'recharge_drivers', 'export_data'],
    ];

    public function up(): void
    {
        Schema::create('staff', function (Blueprint $table) {
            $table->id();
            $table->string('email')->unique();
            $table->string('last_name', 100);
            $table->string('first_name', 100);
            $table->string('role', 20);
            $table->string('password');
            $table->boolean('must_change_password')->default(true);
            $table->text('two_factor_secret')->nullable();
            $table->unsignedBigInteger('two_factor_last_step')->nullable();
            $table->timestamp('disabled_at')->nullable();
            $table->timestamps();
        });
        DB::statement("ALTER TABLE staff ADD CONSTRAINT staff_role_check CHECK (role IN ('admin', 'operations', 'support', 'finance'))");
        DB::statement('ALTER TABLE staff ADD CONSTRAINT staff_email_check CHECK (email = lower(email))');

        Schema::create('role_permissions', function (Blueprint $table) {
            $table->string('role', 20);
            $table->string('permission', 30);
            $table->primary(['role', 'permission']);
        });
        DB::statement("ALTER TABLE role_permissions ADD CONSTRAINT role_permissions_role_check CHECK (role IN ('operations', 'support', 'finance'))");
        DB::statement("ALTER TABLE role_permissions ADD CONSTRAINT role_permissions_permission_check CHECK (permission IN ('view_orders', 'manage_pricing', 'review_drivers', 'recharge_drivers', 'block_clients', 'export_data'))");
        foreach (self::PERMISSIONS as $role => $permissions) {
            DB::table('role_permissions')->insert(array_map(fn (string $permission) => ['role' => $role, 'permission' => $permission], $permissions));
        }

        Schema::table('credit_transactions', function (Blueprint $table) {
            $table->foreignId('staff_id')->nullable()->constrained('staff')->restrictOnDelete();
            $table->uuid('reference')->nullable();
            // Une recharge envoyée deux fois n'est enregistrée qu'une fois. Son bonus porte la même référence.
            $table->unique(['reference', 'type']);
        });
    }

    public function down(): void
    {
        Schema::table('credit_transactions', function (Blueprint $table) {
            $table->dropUnique(['reference', 'type']);
            $table->dropConstrainedForeignId('staff_id');
            $table->dropColumn('reference');
        });
        Schema::dropIfExists('role_permissions');
        DB::table('personal_access_tokens')->where('tokenable_type', 'staff')->delete();
        Schema::dropIfExists('staff');
    }
};
