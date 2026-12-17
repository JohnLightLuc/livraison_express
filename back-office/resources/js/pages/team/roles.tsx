import { useForm } from '@inertiajs/react';
import { Button } from '@/components/button';
import { TeamLayout } from '@/layouts/team-layout';
import type { Permission, Role } from '@/types';

export default function Roles({ roles, permissions }: { roles: Role[]; permissions: Permission[] }) {
    const reserved = permissions.filter((permission) => !permission.assignable);

    return (
        <TeamLayout title="Rôles et droits" active="/equipe/roles">
            <p className="max-w-prose text-muted">
                Le rôle Administrateur a tous les droits. Lui seul peut : {reserved.map((permission) => permission.label.toLowerCase()).join(', ')}.
                Un changement s'applique tout de suite aux membres connectés.
            </p>
            <div className="mt-6 grid gap-5 lg:grid-cols-3">
                {roles
                    .filter((role) => role.editable)
                    .map((role) => (
                        <RoleForm key={`${role.key}-${role.permissions.join()}`} role={role} permissions={permissions} />
                    ))}
            </div>
        </TeamLayout>
    );
}

function RoleForm({ role, permissions }: { role: Role; permissions: Permission[] }) {
    const form = useForm({ permissions: role.permissions });
    const toggle = (key: string) =>
        form.setData(
            'permissions',
            form.data.permissions.includes(key) ? form.data.permissions.filter((item) => item !== key) : [...form.data.permissions, key],
        );
    const changed = [...form.data.permissions].sort().join() !== [...role.permissions].sort().join();

    return (
        <form
            className="flex flex-col rounded-2xl border border-line bg-card p-5"
            onSubmit={(event) => {
                event.preventDefault();
                form.put(`/equipe/roles/${role.key}`, { preserveScroll: true });
            }}
        >
            <fieldset className="flex-1">
                <legend className="font-display text-lg font-bold">{role.label}</legend>
                {permissions
                    .filter((permission) => permission.assignable)
                    .map((permission) => (
                        <label key={permission.key} className="flex min-h-11 items-center gap-3 py-1">
                            <input
                                type="checkbox"
                                className="size-5 shrink-0 accent-brand"
                                checked={form.data.permissions.includes(permission.key)}
                                onChange={() => toggle(permission.key)}
                            />
                            {permission.label}
                        </label>
                    ))}
            </fieldset>
            <Button type="submit" className="mt-4" disabled={!changed || form.processing}>
                Enregistrer
            </Button>
        </form>
    );
}
