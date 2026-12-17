import { Link, useForm } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';
import { Button } from '@/components/button';
import { Dialog, DialogActions } from '@/components/dialog';
import { Field, controlClass } from '@/components/field';
import { AccountPill } from '@/components/status-pill';
import { formatDate, fullName } from '@/lib/format';
import type { Account } from '@/types';

/** Motifs acceptés par l'API (backend/app/Enums/BlockReason.php). */
const blockReasons = {
    behaviour: 'Comportement',
    fraud: 'Fraude suspectée',
    non_payment: 'Non-paiement',
    documents_expired: 'Documents expirés',
    other: 'Autre',
};

type Props = {
    account: Account;
    label: 'client' | 'livreur';
    /** Adresse du dossier. */
    url: string;
    back: { href: string; label: string };
    badge?: ReactNode;
    facts: [label: string, value: string | null | undefined | false | 0][];
};

/** Haut d'un dossier : nom, statut, blocage et informations principales. */
export function AccountHeader({ account, label, url, back, badge, facts }: Props) {
    const [dialog, setDialog] = useState<'block' | 'unblock' | null>(null);
    const dialogProps = { account, url, label, onClose: () => setDialog(null) };

    return (
        <>
            <Link href={back.href} className="text-sm font-semibold text-brand hover:underline">
                {back.label}
            </Link>
            <div className="mt-3 flex flex-wrap items-center justify-between gap-4">
                <div className="flex flex-wrap items-center gap-3">
                    <h1 className="text-3xl">{fullName(account)}</h1>
                    <AccountPill status={account.status} />
                    {badge}
                </div>
                {account.block ? (
                    <Button variant="secondary" onClick={() => setDialog('unblock')}>
                        Débloquer
                    </Button>
                ) : (
                    <Button variant="dangerOutline" onClick={() => setDialog('block')}>
                        Bloquer
                    </Button>
                )}
            </div>

            {account.block && (
                <div className="mt-5 rounded-xl bg-danger-tint px-4 py-3 text-danger">
                    <p className="font-semibold">
                        Bloqué le {formatDate(account.block.at)} : {account.block.label}
                    </p>
                    {account.block.note && <p className="mt-1">{account.block.note}</p>}
                </div>
            )}

            <dl className="mt-6 grid grid-cols-2 gap-x-10 gap-y-4 border-t border-line pt-5 sm:flex sm:flex-wrap">
                {facts.map(([name, value]) => (
                    <div key={name}>
                        <dt className="text-sm text-muted">{name}</dt>
                        <dd className="mt-0.5 font-semibold whitespace-nowrap">{value || '–'}</dd>
                    </div>
                ))}
            </dl>

            {dialog === 'block' && <BlockDialog {...dialogProps} />}
            {dialog === 'unblock' && <UnblockDialog {...dialogProps} />}
        </>
    );
}

type DialogProps = Pick<Props, 'account' | 'url' | 'label'> & { onClose: () => void };

function BlockDialog({ account, url, label, onClose }: DialogProps) {
    const form = useForm({ reason: '', note: '' });

    return (
        <Dialog title={`Bloquer ${fullName(account)}`} onClose={onClose}>
            <form
                className="space-y-4"
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post(`${url}/bloquer`, { onSuccess: onClose });
                }}
            >
                <Field label={`Motif, visible par le ${label}`} error={form.errors.reason}>
                    {(control) => (
                        <select
                            {...control}
                            required
                            className={controlClass}
                            value={form.data.reason}
                            onChange={(event) => form.setData('reason', event.target.value)}
                        >
                            <option value="" disabled>
                                Choisir un motif
                            </option>
                            {Object.entries(blockReasons)
                                .filter(([value]) => label === 'livreur' || value !== 'documents_expired')
                                .map(([value, label]) => (
                                    <option key={value} value={value}>
                                        {label}
                                    </option>
                                ))}
                        </select>
                    )}
                </Field>
                <Field label="Précision (facultative)" hint={`Le ${label} la verra aussi dans son application.`} error={form.errors.note}>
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
                <DialogActions onClose={onClose} label={`Bloquer le ${label}`} danger disabled={form.processing} />
            </form>
        </Dialog>
    );
}

function UnblockDialog({ account, url, label, onClose }: DialogProps) {
    const form = useForm({});

    return (
        <Dialog title={`Débloquer ${fullName(account)} ?`} onClose={onClose}>
            <form
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post(`${url}/debloquer`, { onFinish: onClose });
                }}
            >
                <p className="text-muted">
                    {label === 'livreur'
                        ? 'Le compte redevient actif si tous les documents sont validés et à jour.'
                        : 'Le client pourra de nouveau demander des livraisons.'}
                </p>
                <DialogActions onClose={onClose} label="Débloquer" disabled={form.processing} />
            </form>
        </Dialog>
    );
}
