import { router, usePage } from '@inertiajs/react';
import { useState } from 'react';
import { Button } from '@/components/button';
import { Dialog, DialogActions } from '@/components/dialog';
import { controlClass } from '@/components/field';
import { PriceSimulator } from '@/components/price-simulator';
import { AppLayout } from '@/layouts/app-layout';
import type { Changes, Setting, SettingGroup, SettingValue } from '@/types';

const display = (setting: Setting, value: SettingValue) =>
    typeof value === 'boolean' ? (value ? 'oui' : 'non') : `${value}${setting.unit ? ` ${setting.unit}` : ''}`;

/** Les clés ont la forme « zone.cocody.price_pct ». */
const options = (groups: SettingGroup[], group: string) =>
    (groups.find((item) => item.key === group)?.settings ?? []).map((setting) => ({ key: setting.key.split('.')[1], label: setting.label }));

export default function Settings({ groups }: { groups: SettingGroup[] }) {
    // Seules les valeurs modifiées sont envoyées : celles qu'un autre membre vient de changer sont gardées.
    const [drafts, setDrafts] = useState<Record<string, SettingValue>>({});
    const [confirming, setConfirming] = useState(false);
    const errors = usePage().props.errors as Record<string, string>;
    const settings = groups.flatMap((group) => group.settings);
    const changed = settings.filter((setting) => setting.key in drafts && drafts[setting.key] !== setting.value);
    const changes: Changes = Object.fromEntries(changed.map((setting) => [setting.key, drafts[setting.key]]));
    const groupOf = (setting: Setting) => groups.find((group) => group.settings.includes(setting))?.label;

    return (
        <AppLayout title="Tarifs">
            <h1 className="text-3xl">Tarifs et réglages</h1>
            <p className="mt-2 max-w-prose text-muted">
                Un changement s'applique aux prochaines demandes. Les prix déjà calculés ou négociés ne bougent pas.
            </p>

            <div className="mt-6">
                <PriceSimulator changes={changes} zones={options(groups, 'zones')} vehicles={options(groups, 'vehicles')} />
            </div>

            <form
                noValidate
                onSubmit={(event) => {
                    event.preventDefault();
                    setConfirming(true);
                }}
            >
                <div className="mt-6 gap-5 lg:columns-2">
                    {groups.map((group) => (
                        <fieldset key={group.key} className="mb-5 break-inside-avoid rounded-2xl border border-line bg-card p-5">
                            <legend className="float-left mb-3 w-full font-display text-lg font-bold">{group.label}</legend>
                            <div className="clear-both divide-y divide-line">
                                {group.settings.map((setting) => (
                                    <SettingRow
                                        key={setting.key}
                                        setting={setting}
                                        value={drafts[setting.key] ?? setting.value}
                                        error={errors[setting.key]}
                                        onChange={(value) => setDrafts({ ...drafts, [setting.key]: value })}
                                    />
                                ))}
                            </div>
                        </fieldset>
                    ))}
                </div>

                {changed.length > 0 && (
                    <div className="sticky bottom-4 z-10 mt-2 flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-line-strong bg-card p-4 shadow-lg">
                        <p className="font-semibold">
                            {changed.length} {changed.length > 1 ? 'changements non enregistrés' : 'changement non enregistré'}
                        </p>
                        <div className="flex gap-3">
                            <Button variant="secondary" onClick={() => setDrafts({})}>
                                Annuler
                            </Button>
                            <Button type="submit">Enregistrer</Button>
                        </div>
                    </div>
                )}
            </form>

            {confirming && (
                <Dialog title="Enregistrer ces réglages ?" onClose={() => setConfirming(false)}>
                    <form
                        onSubmit={(event) => {
                            event.preventDefault();
                            router.put(
                                '/tarifs',
                                { values: changes },
                                { preserveScroll: true, onSuccess: () => setDrafts({}), onFinish: () => setConfirming(false) },
                            );
                        }}
                    >
                        <ul className="max-h-[50vh] space-y-3 overflow-y-auto">
                            {changed.map((setting) => (
                                <li key={setting.key}>
                                    <span className="block text-sm text-muted">{groupOf(setting)}</span>
                                    {setting.label} : {display(setting, setting.value)} → <strong>{display(setting, drafts[setting.key])}</strong>
                                </li>
                            ))}
                        </ul>
                        <DialogActions onClose={() => setConfirming(false)} label="Enregistrer" disabled={false} />
                    </form>
                </Dialog>
            )}
        </AppLayout>
    );
}

type RowProps = { setting: Setting; value: SettingValue; error?: string; onChange: (value: SettingValue) => void };

function SettingRow({ setting, value, error, onChange }: RowProps) {
    const id = `reglage-${setting.key}`;
    const hints = [setting.help, setting.value !== setting.default && `Valeur d'origine : ${display(setting, setting.default)}`].filter(Boolean);
    const control = { id, 'aria-invalid': Boolean(error), 'aria-describedby': error || hints.length > 0 ? `${id}-aide` : undefined };

    return (
        <div className="flex items-start justify-between gap-4 py-2.5">
            <div className="min-w-0 pt-2">
                <label htmlFor={id}>{setting.label}</label>
                {(error || hints.length > 0) && (
                    <p id={`${id}-aide`} role={error ? 'alert' : undefined} className={`text-sm ${error ? 'text-danger' : 'text-muted'}`}>
                        {error ?? hints.join(' ')}
                    </p>
                )}
            </div>
            {setting.type === 'boolean' ? (
                <input
                    {...control}
                    type="checkbox"
                    className="mt-2.5 size-5 shrink-0 accent-brand"
                    checked={value === true}
                    onChange={(event) => onChange(event.target.checked)}
                />
            ) : setting.type === 'text' ? (
                <input
                    {...control}
                    maxLength={50}
                    className={`${controlClass} max-w-40`}
                    value={String(value)}
                    onChange={(event) => onChange(event.target.value)}
                />
            ) : (
                <div className="flex shrink-0 items-center gap-2">
                    <input
                        {...control}
                        inputMode="numeric"
                        className={`${controlClass} max-w-24 text-right tabular-nums`}
                        value={String(value)}
                        onChange={(event) => {
                            const digits = event.target.value.replace(/\D/g, '').slice(0, 7);
                            onChange(digits === '' ? '' : Number(digits));
                        }}
                    />
                    <span className="w-10 text-sm text-muted">{setting.unit}</span>
                </div>
            )}
        </div>
    );
}
