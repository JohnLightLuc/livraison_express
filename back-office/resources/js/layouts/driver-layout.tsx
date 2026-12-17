import { Link, useForm, usePage } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';
import { Button } from '@/components/button';
import { Dialog, DialogActions } from '@/components/dialog';
import { Field, controlClass } from '@/components/field';
import { AccountPill, Pill, good } from '@/components/status-pill';
import { AppLayout } from '@/layouts/app-layout';
import { formatDate, formatMoney, formatPhone, formatRating, fullName } from '@/lib/format';
import type { Driver, SharedProps } from '@/types';

/** Motifs acceptés par l'API (backend/app/Enums/BlockReason.php). */
const blockReasons = {
    behaviour: 'Comportement',
    fraud: 'Fraude suspectée',
    non_payment: 'Non-paiement',
    documents_expired: 'Documents expirés',
    other: 'Autre',
};

const tabs = [
    { key: 'documents', label: 'Documents', path: '' },
    { key: 'credit', label: 'Crédit', path: '/credit' },
    { key: 'deliveries', label: 'Courses', path: '/courses', permission: 'view_orders' },
];

type Props = { driver: Driver; tab: 'documents' | 'credit' | 'deliveries'; children: ReactNode };

/** En-tête et onglets communs aux pages d'un dossier. */
export function DriverLayout({ driver, tab, children }: Props) {
    const permissions = usePage<SharedProps>().props.auth.staff?.permissions ?? [];
    const [dialog, setDialog] = useState<'block' | 'unblock' | null>(null);
    const { activity } = driver;
    const isPending = driver.status === 'pending_review';

    return (
        <AppLayout title={fullName(driver)}>
            <Link href={isPending ? '/livreurs?status=pending_review' : '/livreurs'} className="text-sm font-semibold text-brand hover:underline">
                {isPending ? 'Retour aux dossiers à valider' : 'Tous les livreurs'}
            </Link>
            <div className="mt-3 flex flex-wrap items-center justify-between gap-4">
                <div className="flex flex-wrap items-center gap-3">
                    <h1 className="text-3xl">{fullName(driver)}</h1>
                    <AccountPill status={driver.status} />
                    {activity?.is_online && <Pill label="En ligne" tone={good} />}
                </div>
                {driver.block ? (
                    <Button variant="secondary" onClick={() => setDialog('unblock')}>
                        Débloquer
                    </Button>
                ) : (
                    <Button variant="dangerOutline" onClick={() => setDialog('block')}>
                        Bloquer
                    </Button>
                )}
            </div>

            {driver.block && (
                <div className="mt-5 rounded-xl bg-danger-tint px-4 py-3 text-danger">
                    <p className="font-semibold">
                        Bloqué le {formatDate(driver.block.at)} : {driver.block.label}
                    </p>
                    {driver.block.note && <p className="mt-1">{driver.block.note}</p>}
                </div>
            )}

            <dl className="mt-6 grid grid-cols-2 gap-x-10 gap-y-4 border-t border-line pt-5 sm:flex sm:flex-wrap">
                {[
                    ['Code', driver.code],
                    ['Téléphone', formatPhone(driver.phone)],
                    ['Véhicule', driver.vehicle_label],
                    ['Zone', driver.zone_label],
                    ['Crédit', activity && formatMoney(activity.credit)],
                    ['Note', activity?.rating && `${formatRating(activity.rating)} / 5 (${activity.ratings_count} avis)`],
                    ['Courses livrées', activity && String(activity.deliveries_count)],
                ].map(([label, value]) => (
                    <div key={label}>
                        <dt className="text-sm text-muted">{label}</dt>
                        <dd className="mt-0.5 font-semibold whitespace-nowrap">{value || '–'}</dd>
                    </div>
                ))}
            </dl>

            <nav aria-label="Parties du dossier" className="mt-4 mb-6 flex gap-1 border-b border-line">
                {tabs
                    .filter((item) => !item.permission || permissions.includes(item.permission))
                    .map((item) => (
                        <Link
                            key={item.key}
                            href={`/livreurs/${driver.id}${item.path}`}
                            preserveScroll
                            aria-current={item.key === tab ? 'page' : undefined}
                            className={`-outline-offset-2 border-b-2 px-3 py-2.5 font-semibold ${item.key === tab ? 'border-brand text-brand' : 'border-transparent text-muted hover:text-ink'}`}
                        >
                            {item.label}
                        </Link>
                    ))}
            </nav>
            {children}

            {dialog === 'block' && <BlockDialog driver={driver} onClose={() => setDialog(null)} />}
            {dialog === 'unblock' && <UnblockDialog driver={driver} onClose={() => setDialog(null)} />}
        </AppLayout>
    );
}

function BlockDialog({ driver, onClose }: { driver: Driver; onClose: () => void }) {
    const form = useForm({ reason: '', note: '' });

    return (
        <Dialog title={`Bloquer ${fullName(driver)}`} onClose={onClose}>
            <form
                className="space-y-4"
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post(`/livreurs/${driver.id}/bloquer`, { onSuccess: onClose });
                }}
            >
                <Field label="Motif, visible par le livreur" error={form.errors.reason}>
                    {(control) => (
                        <select {...control} required className={controlClass} value={form.data.reason} onChange={(event) => form.setData('reason', event.target.value)}>
                            <option value="" disabled>
                                Choisir un motif
                            </option>
                            {Object.entries(blockReasons).map(([value, label]) => (
                                <option key={value} value={value}>
                                    {label}
                                </option>
                            ))}
                        </select>
                    )}
                </Field>
                <Field label="Précision (facultative)" hint="Le livreur la verra aussi dans son application." error={form.errors.note}>
                    {(control) => (
                        <textarea
                            {...control}
                            maxLength={500}
                            rows={3}
                            className={controlClass}
                            value={form.data.note}
                            onChange={(event) => form.setData('note', event.target.value)}
                        />
                    )}
                </Field>
                <DialogActions onClose={onClose} label="Bloquer le livreur" danger disabled={form.processing} />
            </form>
        </Dialog>
    );
}

function UnblockDialog({ driver, onClose }: { driver: Driver; onClose: () => void }) {
    const form = useForm({});

    return (
        <Dialog title={`Débloquer ${fullName(driver)} ?`} onClose={onClose}>
            <form
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post(`/livreurs/${driver.id}/debloquer`, { onFinish: onClose });
                }}
            >
                <p className="text-muted">Le compte redevient actif si tous les documents sont validés et à jour.</p>
                <DialogActions onClose={onClose} label="Débloquer" disabled={form.processing} />
            </form>
        </Dialog>
    );
}
