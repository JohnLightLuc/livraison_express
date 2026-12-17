<?php

namespace App\Services\Staff;

use App\Enums\Permission;
use App\Enums\StaffRole;
use App\Exceptions\DomainException;
use App\Models\AuditLog;
use Illuminate\Support\Facades\DB;

/** Droits de chaque rôle, modifiables sauf pour l'administrateur. */
class RolePermissions
{
    /** @var array<string, list<string>>|null */
    private ?array $granted = null;

    /** @return list<Permission> */
    public function of(StaffRole $role): array
    {
        if ($role === StaffRole::Admin) {
            return Permission::cases();
        }

        $this->granted ??= DB::table('role_permissions')->get()->groupBy('role')
            ->map(fn ($rows) => $rows->pluck('permission')->all())->all();
        $granted = $this->granted[$role->value] ?? [];

        return array_values(array_filter(Permission::assignable(), fn (Permission $permission) => in_array($permission->value, $granted, true)));
    }

    /** @param list<Permission> $permissions */
    public function update(StaffRole $role, array $permissions): void
    {
        if ($role === StaffRole::Admin) {
            throw new DomainException('role_locked', 'Le rôle Administrateur garde toutes les permissions.');
        }

        DB::transaction(function () use ($role, $permissions) {
            $old = array_column($this->of($role), 'value');
            DB::table('role_permissions')->where('role', $role->value)->delete();
            DB::table('role_permissions')->insert(array_map(
                fn (Permission $permission) => ['role' => $role->value, 'permission' => $permission->value],
                $permissions,
            ));
            $this->granted = null;

            AuditLog::record('role.updated', properties: [
                'role' => $role->value, 'old' => $old, 'new' => array_column($this->of($role), 'value'),
            ]);
        });
    }
}
