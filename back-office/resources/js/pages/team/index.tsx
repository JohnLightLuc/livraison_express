import { router, useForm, usePage } from '@inertiajs/react';
import { useState } from 'react';
import { Button } from '@/components/button';
import { Dialog, DialogActions } from '@/components/dialog';
import { Field, TextField, controlClass } from '@/components/field';
import { Pill, good, neutral, waiting } from '@/components/status-pill';
import { Table } from '@/components/table';
import { TeamLayout } from '@/layouts/team-layout';
import { fullName } from '@/lib/format';
import type { Member, Role, SharedProps } from '@/types';

type Access = { id: number; password: string };
type Props = { members: Member[]; roles: Role[]; access: Access | null };

const status = (member: Member) => {
    if (!member.active) return { label: 'Désactivé', tone: neutral };

    return member.two_factor_enabled ? { label: 'Actif', tone: good } : { label: 'Première connexion attendue', tone: waiting };
};

export default function Team({ members, roles, access }: Props) {
    const me = usePage<SharedProps>().props.auth.staff;
    const [adding, setAdding] = useState(false);
    const [editing, setEditing] = useState<Member | null>(null);
    const [shown, setShown] = useState<Access | null>(null);
    const newMember = access && access.password !== shown?.password ? members.find((member) => member.id === access.id) : undefined;

    return (
        <TeamLayout title="Équipe" active="/equipe" action={<Button onClick={() => setAdding(true)}>Ajouter un membre</Button>}>
            <Table columns={['Membre', 'Adresse e-mail', 'Rôle', 'État', { label: 'Action', hidden: true }]}>
                {members.map((member) => (
                    <tr key={member.id} className="border-b border-line last:border-0">
                        <td className="px-4 py-3 font-semibold whitespace-nowrap">
                            {fullName(member)}
                            {member.id === me?.id && <span className="font-normal text-muted"> (vous)</span>}
                        </td>
                        <td className="px-4 py-3">{member.email}</td>
                        <td className="px-4 py-3 whitespace-nowrap">{member.role_label}</td>
                        <td className="px-4 py-3">
                            <Pill {...status(member)} />
                        </td>
                        <td className="px-4 py-3 text-right">
                            <button
                                type="button"
                                aria-label={`Modifier ${fullName(member)}`}
                                onClick={() => setEditing(member)}
                                className="font-semibold text-brand hover:underline"
                            >
                                Modifier
                            </button>
                        </td>
                    </tr>
                ))}
            </Table>

            {adding && <AddDialog roles={roles} onClose={() => setAdding(false)} />}
            {editing && <EditDialog member={editing} roles={roles} isMe={editing.id === me?.id} onClose={() => setEditing(null)} />}
            {access && newMember && <AccessDialog member={newMember} password={access.password} onClose={() => setShown(access)} />}
        </TeamLayout>
    );
}

function RoleField({ roles, value, error, onChange }: { roles: Role[]; value: string; error?: string; onChange: (role: string) => void }) {
    return (
        <Field label="Rôle" error={error}>
            {(control) => (
                <select {...control} required className={controlClass} value={value} onChange={(event) => onChange(event.target.value)}>
                    <option value="" disabled>
                        Choisir un rôle
                    </option>
                    {roles.map((role) => (
                        <option key={role.key} value={role.key}>
                            {role.label}
                        </option>
                    ))}
                </select>
            )}
        </Field>
    );
}

function AddDialog({ roles, onClose }: { roles: Role[]; onClose: () => void }) {
    const form = useForm({ first_name: '', last_name: '', email: '', role: '' });

    return (
        <Dialog title="Ajouter un membre" onClose={onClose}>
            <form
                className="space-y-4"
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post('/equipe', { onSuccess: onClose });
                }}
            >
                <NameFields data={form.data} errors={form.errors} onChange={form.setData} />
                <TextField
                    label="Adresse e-mail"
                    type="email"
                    required
                    maxLength={255}
                    autoComplete="off"
                    hint="Elle servira à se connecter."
                    value={form.data.email}
                    onChange={(event) => form.setData('email', event.target.value)}
                    error={form.errors.email}
                />
                <RoleField roles={roles} value={form.data.role} error={form.errors.role} onChange={(role) => form.setData('role', role)} />
                <DialogActions onClose={onClose} label="Ajouter" disabled={form.processing} />
            </form>
        </Dialog>
    );
}

function NameFields({
    data,
    errors,
    onChange,
}: {
    data: { first_name: string; last_name: string };
    errors: { first_name?: string; last_name?: string };
    onChange: (field: 'first_name' | 'last_name', value: string) => void;
}) {
    return (
        <div className="grid gap-4 sm:grid-cols-2">
            <TextField
                label="Prénom"
                required
                maxLength={100}
                autoComplete="off"
                value={data.first_name}
                onChange={(event) => onChange('first_name', event.target.value)}
                error={errors.first_name}
            />
            <TextField
                label="Nom"
                required
                maxLength={100}
                autoComplete="off"
                value={data.last_name}
                onChange={(event) => onChange('last_name', event.target.value)}
                error={errors.last_name}
            />
        </div>
    );
}

function EditDialog({ member, roles, isMe, onClose }: { member: Member; roles: Role[]; isMe: boolean; onClose: () => void }) {
    const form = useForm({ first_name: member.first_name, last_name: member.last_name, role: member.role });
    const [confirming, setConfirming] = useState<'reset' | 'disable' | null>(null);
    const url = `/equipe/${member.id}`;

    if (confirming) {
        const reset = confirming === 'reset';

        return (
            <Dialog title={reset ? `Réinitialiser l'accès de ${fullName(member)} ?` : `Désactiver ${fullName(member)} ?`} onClose={onClose}>
                <form
                    onSubmit={(event) => {
                        event.preventDefault();
                        if (reset) router.post(`${url}/reinitialiser`, {}, { onFinish: onClose });
                        else router.patch(url, { active: false }, { onFinish: onClose });
                    }}
                >
                    <p className="text-muted">
                        {reset
                            ? 'À utiliser si le mot de passe ou le téléphone est perdu. Un nouveau mot de passe temporaire sera affiché, et la double authentification sera à refaire.'
                            : 'Cette personne sera déconnectée tout de suite et ne pourra plus se connecter. Ses actions restent dans le journal.'}
                    </p>
                    <DialogActions onClose={onClose} label={reset ? 'Réinitialiser' : 'Désactiver'} danger disabled={false} />
                </form>
            </Dialog>
        );
    }

    return (
        <Dialog title={`Modifier ${fullName(member)}`} onClose={onClose}>
            <form
                className="space-y-4"
                onSubmit={(event) => {
                    event.preventDefault();
                    // Personne ne change son propre rôle : l'API refuserait tout l'envoi.
                    form.transform(({ role, ...names }) => (isMe ? names : { ...names, role }));
                    form.patch(url, { onSuccess: onClose });
                }}
            >
                <NameFields data={form.data} errors={form.errors} onChange={form.setData} />
                {isMe ? (
                    <p className="text-sm text-muted">Seul un autre administrateur peut changer votre rôle ou votre accès.</p>
                ) : (
                    <>
                        <RoleField roles={roles} value={form.data.role} error={form.errors.role} onChange={(role) => form.setData('role', role)} />
                        <div className="flex flex-wrap gap-x-6 gap-y-2 border-t border-line pt-4 text-sm font-semibold">
                            {member.active ? (
                                <>
                                    <button type="button" className="text-brand hover:underline" onClick={() => setConfirming('reset')}>
                                        Réinitialiser l'accès
                                    </button>
                                    <button type="button" className="text-danger hover:underline" onClick={() => setConfirming('disable')}>
                                        Désactiver le compte
                                    </button>
                                </>
                            ) : (
                                <button
                                    type="button"
                                    className="text-brand hover:underline"
                                    onClick={() => router.patch(url, { active: true }, { onFinish: onClose })}
                                >
                                    Réactiver le compte
                                </button>
                            )}
                        </div>
                    </>
                )}
                <DialogActions onClose={onClose} label="Enregistrer" disabled={form.processing} />
            </form>
        </Dialog>
    );
}

function AccessDialog({ member, password, onClose }: { member: Member; password: string; onClose: () => void }) {
    return (
        <Dialog title={`Accès : ${fullName(member)}`} onClose={onClose}>
            <p>Transmettez ce mot de passe temporaire en personne ou par téléphone. Il ne sera plus affiché.</p>
            <dl className="mt-4 space-y-3 rounded-xl bg-sunken p-4">
                <div>
                    <dt className="text-sm text-muted">Adresse e-mail</dt>
                    <dd className="font-semibold break-all">{member.email}</dd>
                </div>
                <div>
                    <dt className="text-sm text-muted">Mot de passe temporaire</dt>
                    <dd className="font-mono text-lg font-semibold break-all select-all">{password}</dd>
                </div>
            </dl>
            <p className="mt-4 text-sm text-muted">
                À la première connexion, il faudra choisir un nouveau mot de passe et activer la double authentification.
            </p>
            <div className="mt-6 text-right">
                <Button onClick={onClose}>C'est noté</Button>
            </div>
        </Dialog>
    );
}
