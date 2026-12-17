<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    private const PERMISSIONS = "'view_orders', 'manage_pricing', 'review_drivers', 'recharge_drivers', 'block_clients', 'export_data'";

    public function up(): void
    {
        $this->allow(self::PERMISSIONS.", 'resolve_disputes'");
        DB::table('role_permissions')->insert([
            ['role' => 'operations', 'permission' => 'resolve_disputes'],
            ['role' => 'support', 'permission' => 'resolve_disputes'],
        ]);
    }

    public function down(): void
    {
        DB::table('role_permissions')->where('permission', 'resolve_disputes')->delete();
        $this->allow(self::PERMISSIONS);
    }

    private function allow(string $permissions): void
    {
        DB::statement('ALTER TABLE role_permissions DROP CONSTRAINT role_permissions_permission_check');
        DB::statement("ALTER TABLE role_permissions ADD CONSTRAINT role_permissions_permission_check CHECK (permission IN ({$permissions}))");
    }
};
