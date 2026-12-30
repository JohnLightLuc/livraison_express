import { Link, router, useForm, usePage } from '@inertiajs/react';
import { useState } from 'react';
import { Button } from '@/components/button';
import { Dialog, DialogActions } from '@/components/dialog';
import { Field, TextField, controlClass } from '@/components/field';
import { PageLinks } from '@/components/page-links';
import { AccountPill, Pill, bad } from '@/components/status-pill';
import { AppLayout } from '@/layouts/app-layout';
import { formatDateTime, formatMoney, formatNumber } from '@/lib/format';
import type { AccountStatus, Pagination, Recharge, SharedProps } from '@/types';

type Driver = { code: string; name: string; status: AccountStatus; balance: number };
type Props = { code: string; driver: Driver | null; not_found: boolean; recharges: Recharge[]; pagination: Pagination };

const usualAmounts = [2000, 5000, 10000, 20000];

export default function Recharges({ code, driver, not_found, recharges, pagination }: Props) {
    const permissions = usePage<SharedProps>().props.auth.staff?.permissions ?? [];
    const canCancel = permissions.includes('correct_recharges');
    const canOpenFile = permissions.includes('review_drivers');
    const [cancelling, setCancelling] = useState<Recharge | null>(null);

    return (
        <AppLayout title="Recharges">
            <h1 className="text-3xl">Recharges</h1>
            <section aria-label="Nouvelle recharge" className="mt-6 max-w-xl rounded-2xl border border-line bg-card p-5">
                {driver ? <RechargeForm key={driver.code} driver={driver} /> : <CodeForm key={code} code={code} notFound={not_found} />}
            </section>

            <h2 className="mt-9 text-xl">Historique</h2>
            {recharges.length === 0 ? (
                <p className="mt-3 text-muted">Aucune recharge enregistrée.</p>
            ) : (
                <>
                    <div className="relative mt-4 overflow-x-auto rounded-2xl border border-line bg-card">
                        <table className="w-full text-left">
                            <thead className="text-sm text-muted">
                                <tr className="border-b border-line">
                                    <th className="px-4 py-3 font-semibold">Livreur</th>
                                    <th className="px-4 py-3 text-right font-semibold">Montant</th>
                                    <th className="px-4 py-3 text-right font-semibold">Bonus</th>
                                    <th className="px-4 py-3 font-semibold">Date</th>
                                    <th className="px-4 py-3 font-semibold">Origine</th>
                                    <th className="px-4 py-3">
                                        <span className="sr-only">État</span>
                                    </th>
                                </tr>
                            </thead>
                            <tbody>
                                {recharges.map((recharge) => (
                                    <tr key={recharge.id} className="border-b border-line align-top last:border-0">
                                        <td className="px-4 py-3">
                                            {canOpenFile ? (
                                                <Link
                                                    href={`/livreurs/${recharge.driver.id}/credit`}
                                                    className="font-semibold whitespace-nowrap hover:underline"
                                                >
                                                    {recharge.driver.name}
                                                </Link>
                                            ) : (
                                                <span className="font-semibold whitespace-nowrap">{recharge.driver.name}</span>
                                            )}
                                            <span className="block text-sm whitespace-nowrap text-muted">{recharge.driver.code}</span>
                                        </td>
                                        <td
                                            className={`px-4 py-3 text-right font-semibold whitespace-nowrap tabular-nums ${recharge.correction ? 'text-muted line-through' : ''}`}
                                        >
                                            {formatMoney(recharge.amount)}
                                        </td>
                                        <td
                                            className={`px-4 py-3 text-right whitespace-nowrap tabular-nums ${recharge.correction ? 'text-muted line-through' : ''}`}
                                        >
                                            {recharge.bonus > 0 ? formatMoney(recharge.bonus) : '–'}
                                        </td>
                                        <td className="px-4 py-3 whitespace-nowrap">{formatDateTime(recharge.created_at)}</td>
                                        <td className="px-4 py-3">
                                            {recharge.payment_method ? `Application, ${recharge.payment_method}` : (recharge.staff ?? 'Serveur')}
                                            {recharge.deposit_reference && (
                                                <span className="block text-sm break-all text-muted">Dépôt {recharge.deposit_reference}</span>
                                            )}
                                        </td>
                                        <td className="px-4 py-3 text-right">
                                            {recharge.correction ? (
                                                <div className="ml-auto max-w-56 min-w-40 text-left">
                                                    <Pill label="Annulée" tone={bad} />
                                                    <p className="mt-1.5 text-sm break-words">{recharge.correction.reason}</p>
                                                    <p className="text-sm text-muted">
                                                        {recharge.correction.staff}, {formatDateTime(recharge.correction.at)}
                                                    </p>
                                                </div>
                                            ) : (
                                                canCancel && (
                                                    <button
                                                        type="button"
                                                        aria-label={`Annuler la recharge de ${recharge.driver.name}`}
                                                        onClick={() => setCancelling(recharge)}
                                                        className="font-semibold text-danger hover:underline"
                                                    >
                                                        Annuler
                                                    </button>
                                                )
                                            )}
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                    <PageLinks pagination={pagination} label="recharge" href={(page) => `/recharges?page=${page}`} />
                </>
            )}
            {cancelling && <CancelDialog recharge={cancelling} onClose={() => setCancelling(null)} />}
        </AppLayout>
    );
}

function CodeForm({ code, notFound }: { code: string; notFound: boolean }) {
    const [value, setValue] = useState(code);

    return (
        <form
            onSubmit={(event) => {
                event.preventDefault();
                router.get('/recharges', { code: value.trim() });
            }}
        >
            <TextField
                label="Code du livreur"
                placeholder="KY-4408"
                autoComplete="off"
                autoFocus
                required
                maxLength={10}
                className="uppercase placeholder:normal-case"
                value={value}
                onChange={(event) => setValue(event.target.value)}
                error={notFound ? `Aucun livreur avec le code ${code}. Vérifiez-le avec le livreur.` : undefined}
            />
            <Button type="submit" className="mt-4">
                Continuer
            </Button>
        </form>
    );
}

function RechargeForm({ driver }: { driver: Driver }) {
    const form = useForm<{ code: string; amount: number | ''; deposit_reference: string }>({
        code: driver.code,
        amount: '',
        deposit_reference: '',
    });
    const { amount } = form.data;

    return (
        <form
            onSubmit={(event) => {
                event.preventDefault();
                form.post('/recharges');
            }}
        >
            <div className="mb-5 flex items-start justify-between gap-4 border-b border-line pb-4">
                <div>
                    <p className="text-lg font-semibold">
                        {driver.name} <span className="font-normal text-muted">{driver.code}</span>
                    </p>
                    <p className="mt-1">
                        Crédit actuel : <strong>{formatMoney(driver.balance)}</strong>
                    </p>
                    {driver.status !== 'active' && (
                        <p className="mt-2">
                            <AccountPill status={driver.status} />
                        </p>
                    )}
                </div>
                <Link href="/recharges" className="text-sm font-semibold whitespace-nowrap text-brand hover:underline">
                    Changer de livreur
                </Link>
            </div>
            <TextField
                label="Montant du dépôt reçu (F)"
                inputMode="numeric"
                autoComplete="off"
                autoFocus
                required
                className="text-xl font-semibold tabular-nums"
                value={amount === '' ? '' : formatNumber(amount)}
                onChange={(event) => {
                    const digits = event.target.value.replace(/\D/g, '').slice(0, 7);
                    form.setData('amount', digits === '' ? '' : Number(digits));
                }}
                error={form.errors.amount ?? form.errors.code}
            />
            <div className="mt-3 flex flex-wrap gap-2">
                {usualAmounts.map((value) => (
                    <button
                        key={value}
                        type="button"
                        onClick={() => form.setData('amount', value)}
                        className="rounded-full border border-line-strong px-3 py-1.5 text-sm tabular-nums hover:bg-sunken"
                    >
                        {formatMoney(value)}
                    </button>
                ))}
            </div>
            <div className="mt-5">
                <TextField
                    label="Référence du dépôt Mobile Money"
                    autoComplete="off"
                    required
                    maxLength={50}
                    className="uppercase"
                    value={form.data.deposit_reference}
                    onChange={(event) => form.setData('deposit_reference', event.target.value)}
                    error={form.errors.deposit_reference}
                />
                <p className="mt-2 text-sm text-muted">Vérifiez que le dépôt est bien arrivé sur le compte Express avant de créditer.</p>
            </div>
            <Button type="submit" className="mt-5 w-full" disabled={!amount || !form.data.deposit_reference.trim() || form.processing}>
                {amount ? `Créditer ${formatMoney(amount)} à ${driver.name}` : 'Entrez le montant'}
            </Button>
        </form>
    );
}

function CancelDialog({ recharge, onClose }: { recharge: Recharge; onClose: () => void }) {
    const form = useForm({ reason: '' });

    return (
        <Dialog title="Annuler cette recharge ?" onClose={onClose}>
            <form
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post(`/recharges/${recharge.id}/annuler`, { preserveScroll: true, onSuccess: onClose });
                }}
            >
                <p className="mb-5 text-muted">
                    {formatMoney(recharge.amount + recharge.bonus)} seront retirés du crédit de {recharge.driver.name}
                    {recharge.bonus > 0 && ', bonus compris'}. Son crédit peut devenir négatif s'il en a déjà utilisé une partie. Il recevra un SMS.
                </p>
                <Field label="Motif, inscrit au journal" error={form.errors.reason}>
                    {(control) => (
                        <textarea
                            {...control}
                            required
                            maxLength={500}
                            rows={3}
                            placeholder="Exemple : 50 000 F saisis au lieu de 5 000 F"
                            className={controlClass}
                            value={form.data.reason}
                            onChange={(event) => form.setData('reason', event.target.value)}
                        />
                    )}
                </Field>
                <DialogActions onClose={onClose} label="Annuler la recharge" cancelLabel="Fermer" danger disabled={form.processing} />
            </form>
        </Dialog>
    );
}
