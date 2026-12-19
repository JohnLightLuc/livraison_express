import { useHttp } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';
import { Button } from '@/components/button';
import { Field, controlClass } from '@/components/field';
import { Table } from '@/components/table';
import { formatMoney } from '@/lib/format';
import type { Changes } from '@/types';

type Mode = { key: string; label: string; minutes: number; price: number; min: number; max: number; fee: number };
type Simulation = { modes: Mode[]; base: number; surge_pct: number };
type Result = { current: Simulation; proposed: Simulation };
type Option = { key: string; label: string };

const initialTrip = { distance_km: 8, duration_min: 25, hour: 12, vehicle: 'moto', zone: '', weather: 0, requests: 0, drivers: 0 };
type Trip = typeof initialTrip;

/** Prix d'un trajet inventé, aujourd'hui et avec les changements en cours. Rien n'est enregistré. */
export function PriceSimulator({ changes, zones, vehicles }: { changes: Changes; zones: Option[]; vehicles: Option[] }) {
    const [trip, setTrip] = useState(initialTrip);
    const [result, setResult] = useState<{ of: string; data: Result } | null>(null);
    const [error, setError] = useState<string | null>(null);
    const http = useHttp<object, Result>({});
    const set = (values: Partial<Trip>) => setTrip({ ...trip, ...values });
    const input = JSON.stringify([changes, trip]);
    const hasChanges = Object.keys(changes).length > 0;

    const simulate = async () => {
        setError(null);
        http.transform(() => ({ values: changes, trip: { ...trip, zone: trip.zone || null } }));
        try {
            await http.post('/tarifs/simuler', {
                onSuccess: (data: Result) => setResult({ of: input, data }),
                onError: (errors: Record<string, string>) => setError(Object.values(errors)[0] ?? null),
            });
        } catch {
            setError((message) => message ?? 'Le calcul n’a pas abouti. Réessayez.');
        }
    };

    return (
        <section aria-label="Simulateur" className="rounded-2xl border border-line bg-card p-5">
            <h2 className="text-lg">Simulateur</h2>
            <p className="mt-1 text-sm text-muted">Calcule le prix d'un trajet avec vos changements, sans les enregistrer.</p>
            <form
                className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-4"
                onSubmit={(event) => {
                    event.preventDefault();
                    void simulate();
                }}
            >
                <NumberInput
                    label="Distance (km)"
                    min={0.1}
                    max={200}
                    step="0.1"
                    value={trip.distance_km}
                    onChange={(distance_km) => set({ distance_km })}
                />
                <NumberInput label="Durée (min)" min={1} max={600} value={trip.duration_min} onChange={(duration_min) => set({ duration_min })} />
                <NumberInput label="Heure de départ" min={0} max={23} value={trip.hour} onChange={(hour) => set({ hour })} />
                <Select label="Véhicule" value={trip.vehicle} onChange={(vehicle) => set({ vehicle })}>
                    {vehicles.map((vehicle) => (
                        <option key={vehicle.key} value={vehicle.key}>
                            {vehicle.label}
                        </option>
                    ))}
                </Select>
                <Select label="Commune de retrait" value={trip.zone} onChange={(zone) => set({ zone })}>
                    <option value="">Autre</option>
                    {zones.map((zone) => (
                        <option key={zone.key} value={zone.key}>
                            {zone.label}
                        </option>
                    ))}
                </Select>
                <Select label="Météo" value={String(trip.weather)} onChange={(weather) => set({ weather: Number(weather) })}>
                    <option value="0">Temps sec</option>
                    <option value="0.5">Pluie</option>
                    <option value="1">Forte pluie</option>
                </Select>
                <NumberInput label="Demandes en attente" min={0} max={1000} value={trip.requests} onChange={(requests) => set({ requests })} />
                <NumberInput label="Livreurs libres" min={0} max={1000} value={trip.drivers} onChange={(drivers) => set({ drivers })} />
                <div className="col-span-full flex flex-wrap items-center gap-4">
                    <Button type="submit" variant="secondary" disabled={http.processing}>
                        Calculer
                    </Button>
                    {result && result.of !== input && <p className="text-sm text-muted">Une valeur a changé : relancez le calcul.</p>}
                </div>
            </form>
            <div aria-live="polite">
                {error && <p className="mt-4 text-danger">{error}</p>}
                {result?.of === input && !error && <Comparison result={result.data} hasChanges={hasChanges} />}
            </div>
        </section>
    );
}

function Comparison({ result, hasChanges }: { result: Result; hasChanges: boolean }) {
    const { current, proposed } = result;
    const keys = [...new Set([...current.modes, ...proposed.modes].map((mode) => mode.key))];

    return (
        <div className="mt-5">
            <Table
                columns={[
                    'Mode',
                    { label: 'Prix actuel', align: 'right' },
                    ...(hasChanges ? [{ label: 'Avec vos changements', align: 'right' as const }] : []),
                    { label: 'Négociation', align: 'right' },
                    { label: 'Frais Express', align: 'right' },
                ]}
            >
                {keys.map((key) => {
                    const before = current.modes.find((mode) => mode.key === key);
                    const after = proposed.modes.find((mode) => mode.key === key);
                    const difference = (after?.price ?? 0) - (before?.price ?? 0);

                    return (
                        <tr key={key} className="border-b border-line tabular-nums last:border-0">
                            <td className="px-4 py-3 font-semibold">{(after ?? before)?.label}</td>
                            <td className="px-4 py-3 text-right whitespace-nowrap">{before ? formatMoney(before.price) : 'Non proposé'}</td>
                            {hasChanges && (
                                <td className="px-4 py-3 text-right font-semibold whitespace-nowrap">
                                    {after ? formatMoney(after.price) : 'Non proposé'}
                                    {before && after && difference !== 0 && (
                                        <span className="block text-sm font-normal text-muted">
                                            {difference > 0 ? '+ ' : '− '}
                                            {formatMoney(Math.abs(difference))}
                                        </span>
                                    )}
                                </td>
                            )}
                            <td className="px-4 py-3 text-right whitespace-nowrap">
                                {after ? `${formatMoney(after.min)} à ${formatMoney(after.max)}` : '–'}
                            </td>
                            <td className="px-4 py-3 text-right whitespace-nowrap">{after ? formatMoney(after.fee) : '–'}</td>
                        </tr>
                    );
                })}
            </Table>
            <p className="mt-3 text-sm text-muted">
                Hausse appliquée : {proposed.surge_pct} %. Un mode plus lent qui n'est pas moins cher n'est pas proposé.
            </p>
        </div>
    );
}

type NumberInputProps = { label: string; value: number; min: number; max: number; step?: string; onChange: (value: number) => void };

const NumberInput = ({ label, value, onChange, ...limits }: NumberInputProps) => (
    <Field label={label}>
        {(control) => (
            <input
                {...control}
                {...limits}
                type="number"
                required
                className={`${controlClass} tabular-nums`}
                value={Number.isNaN(value) ? '' : value}
                onChange={(event) => onChange(event.target.valueAsNumber)}
            />
        )}
    </Field>
);

const Select = ({ label, value, onChange, children }: { label: string; value: string; onChange: (value: string) => void; children: ReactNode }) => (
    <Field label={label}>
        {(control) => (
            <select {...control} className={controlClass} value={value} onChange={(event) => onChange(event.target.value)}>
                {children}
            </select>
        )}
    </Field>
);
