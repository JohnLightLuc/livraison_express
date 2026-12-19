<?php

namespace App\Http\Resources\Admin;

use App\Models\Staff;
use App\Services\Staff\RolePermissions;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin Staff */
class StaffResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'email' => $this->email,
            'last_name' => $this->last_name,
            'first_name' => $this->first_name,
            'role' => $this->role,
            'role_label' => $this->role->label(),
            'permissions' => app(RolePermissions::class)->of($this->role),
            'active' => $this->disabled_at === null,
            'two_factor_enabled' => $this->two_factor_secret !== null,
            'must_change_password' => $this->must_change_password,
        ];
    }
}
