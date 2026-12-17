<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\Permission;
use App\Enums\StaffRole;
use App\Http\Controllers\Controller;
use App\Services\Staff\RolePermissions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class RoleController extends Controller
{
    public function __construct(private RolePermissions $permissions) {}

    public function index(): JsonResponse
    {
        return response()->json([
            'data' => array_map(fn (StaffRole $role) => [
                'key' => $role,
                'label' => $role->label(),
                'editable' => $role !== StaffRole::Admin,
                'permissions' => $this->permissions->of($role),
            ], StaffRole::cases()),
            'permissions' => array_map(fn (Permission $permission) => [
                'key' => $permission,
                'label' => $permission->label(),
                'assignable' => in_array($permission, Permission::assignable(), true),
            ], Permission::cases()),
        ]);
    }

    public function update(Request $request, StaffRole $role): JsonResponse
    {
        $data = $request->validate([
            'permissions' => ['present', 'array', 'list'],
            'permissions.*' => ['distinct', Rule::in(array_column(Permission::assignable(), 'value'))],
        ]);
        $this->permissions->update($role, array_map(Permission::from(...), $data['permissions']));

        return $this->index();
    }
}
