<?php

namespace App\Services\Staff;

use App\Enums\StaffRole;
use App\Exceptions\DomainException;
use App\Models\AuditLog;
use App\Models\Staff;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/** Membres de l'équipe. Un administrateur ne modifie jamais ses propres droits : il en reste donc toujours un. */
class Team
{
    /**
     * @param  array{email: string, last_name: string, first_name: string, role: StaffRole}  $data
     * @return array{Staff, string} Le membre et son mot de passe temporaire, montré une seule fois
     */
    public function add(array $data): array
    {
        return DB::transaction(function () use ($data) {
            $password = $this->temporaryPassword();
            $staff = Staff::create([...$data, 'password' => $password, 'must_change_password' => true]);
            AuditLog::record('staff.created', $staff, ['email' => $staff->email, 'role' => $staff->role->value]);

            return [$staff, $password];
        });
    }

    /** @param array{last_name?: string, first_name?: string, role?: string, active?: bool} $data */
    public function update(Staff $actor, Staff $staff, array $data): Staff
    {
        return DB::transaction(function () use ($actor, $staff, $data) {
            if (isset($data['role']) || isset($data['active'])) {
                $this->ensureOtherAccount($actor, $staff);
            }

            $staff = Staff::whereKey($staff->id)->lockForUpdate()->sole();
            $staff->fill(array_diff_key($data, ['active' => true]));
            if (isset($data['active'])) {
                $staff->disabled_at = $data['active'] ? null : ($staff->disabled_at ?? now());
            }

            $changes = [];
            foreach (array_keys($staff->getDirty()) as $field) {
                $changes[$field] = [$staff->getRawOriginal($field), $staff->getAttributes()[$field]];
            }
            $staff->save();

            if ($staff->disabled_at !== null) {
                $staff->tokens()->delete();
            }
            if ($changes !== []) {
                AuditLog::record('staff.updated', $staff, $changes);
            }

            return $staff;
        });
    }

    /** Téléphone ou mot de passe perdu : nouveau mot de passe temporaire et double authentification à refaire. */
    public function resetAccess(?Staff $actor, Staff $staff): string
    {
        return DB::transaction(function () use ($actor, $staff) {
            if ($actor !== null) {
                $this->ensureOtherAccount($actor, $staff);
            }

            $password = $this->temporaryPassword();
            $staff->update([
                'password' => $password,
                'must_change_password' => true,
                'two_factor_secret' => null,
                'two_factor_last_step' => null,
            ]);
            $staff->tokens()->delete();
            AuditLog::record('staff.access_reset', $staff);

            return $password;
        });
    }

    private function ensureOtherAccount(Staff $actor, Staff $staff): void
    {
        if ($actor->is($staff)) {
            throw new DomainException('own_account', 'Demandez à un autre administrateur de modifier votre accès.');
        }

        // Deux administrateurs qui se retirent leurs droits en même temps passent l'un après l'autre.
        $admins = Staff::where('role', StaffRole::Admin)->whereNull('disabled_at')->orderBy('id')->lockForUpdate()->pluck('id');
        if (! $admins->contains($actor->id)) {
            throw new DomainException('permission_denied', "Vous n'avez pas la permission de faire cette action.", 403);
        }
    }

    private function temporaryPassword(): string
    {
        return Str::password(16, symbols: false);
    }
}
