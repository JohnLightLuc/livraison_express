<?php

namespace App\Models;

use App\Enums\Permission;
use App\Enums\StaffRole;
use App\Services\Staff\RolePermissions;
use Database\Factories\StaffFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;

/** Membre de l'équipe Express, avec accès au back-office. */
#[Fillable([
    'email', 'last_name', 'first_name', 'role', 'password', 'must_change_password',
    'two_factor_secret', 'two_factor_last_step', 'disabled_at',
])]
#[Hidden(['password', 'two_factor_secret', 'two_factor_last_step'])]
class Staff extends Authenticatable
{
    /** @use HasFactory<StaffFactory> */
    use HasApiTokens, HasFactory;

    protected $table = 'staff';

    protected function casts(): array
    {
        return [
            'role' => StaffRole::class,
            'password' => 'hashed',
            'must_change_password' => 'boolean',
            'two_factor_secret' => 'encrypted',
            'disabled_at' => 'datetime',
        ];
    }

    public function fullName(): string
    {
        return "{$this->first_name} {$this->last_name}";
    }

    public function allows(Permission $permission): bool
    {
        return in_array($permission, app(RolePermissions::class)->of($this->role), true);
    }
}
