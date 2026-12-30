import { router, usePage } from '@inertiajs/react';
import { useState } from 'react';
import { Button } from '@/components/button';
import { controlClass, Field } from '@/components/field';
import { AppLayout } from '@/layouts/app-layout';
import type { SettingGroup } from '@/types';

const inputType: Record<string, string> = { phone: 'tel', whatsapp: 'tel', email: 'email' };

const placeholder: Record<string, string> = {
    phone: '+225 07 00 00 00 00',
    whatsapp: '2250700000000',
    email: 'support@exemple.ci',
    deposits: 'Wave: +2250700000000, Orange Money: +2250700000001',
};

export default function Contacts({ groups }: { groups: SettingGroup[] }) {
    const settings = groups.flatMap((group) => group.settings);
    // Seules les valeurs modifiées sont envoyées.
    const [drafts, setDrafts] = useState<Record<string, string>>({});
    const [saving, setSaving] = useState(false);
    const errors = usePage().props.errors as Record<string, string>;
    const changes = Object.fromEntries(Object.entries(drafts).filter(([key, value]) => settings.find((s) => s.key === key)?.value !== value));
    const count = Object.keys(changes).length;

    return (
        <AppLayout title="Contacts">
            <h1 className="text-3xl">Contacts Express</h1>
            <p className="mt-2 max-w-prose text-muted">
                Coordonnées affichées dans les applications client et livreur : aide, compte suspendu, recharge du crédit. Un champ laissé vide masque le
                bouton correspondant.
            </p>

            <form
                noValidate
                className="mt-6 max-w-2xl space-y-5 rounded-2xl border border-line bg-card p-5"
                onSubmit={(event) => {
                    event.preventDefault();
                    setSaving(true);
                    router.put('/contacts', { values: changes }, { preserveScroll: true, onSuccess: () => setDrafts({}), onFinish: () => setSaving(false) });
                }}
            >
                {settings.map((setting) => {
                    const value = drafts[setting.key] ?? String(setting.value);
                    const onChange = (next: string) => setDrafts({ ...drafts, [setting.key]: next });
                    const format = setting.format ?? 'text';

                    return (
                        <Field key={setting.key} label={setting.label} error={errors[setting.key]} hint={setting.help ?? undefined}>
                            {(control) =>
                                format === 'deposits' ? (
                                    <textarea
                                        {...control}
                                        rows={3}
                                        maxLength={500}
                                        placeholder={placeholder[format]}
                                        className={controlClass}
                                        value={value}
                                        onChange={(event) => onChange(event.target.value)}
                                    />
                                ) : (
                                    <input
                                        {...control}
                                        type={inputType[format] ?? 'text'}
                                        maxLength={100}
                                        placeholder={placeholder[format]}
                                        className={controlClass}
                                        value={value}
                                        onChange={(event) => onChange(event.target.value)}
                                    />
                                )
                            }
                        </Field>
                    );
                })}

                <div className="flex flex-wrap items-center justify-end gap-3 pt-2">
                    {count > 0 && (
                        <Button variant="secondary" onClick={() => setDrafts({})}>
                            Annuler
                        </Button>
                    )}
                    <Button type="submit" disabled={count === 0 || saving}>
                        Enregistrer
                    </Button>
                </div>
            </form>
        </AppLayout>
    );
}
