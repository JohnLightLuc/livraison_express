import { useForm } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';
import { Button } from '@/components/button';
import { Dialog, DialogActions } from '@/components/dialog';
import { Field, controlClass } from '@/components/field';
import { Pill, bad, good } from '@/components/status-pill';
import { formatDateTime } from '@/lib/format';
import type { Dispute } from '@/types';

/** Litige et sa décision. [children] : la course concernée, si elle n'est pas déjà à l'écran. */
export function DisputeCard({ dispute, canResolve, children }: { dispute: Dispute; canResolve: boolean; children?: ReactNode }) {
    const [resolving, setResolving] = useState(false);

    return (
        <article className="rounded-2xl border border-line bg-card p-5">
            <div className="flex flex-wrap items-center justify-between gap-3">
                <h2 className="text-lg">{dispute.category_label}</h2>
                <Pill label={dispute.resolved_at ? 'Résolu' : 'À traiter'} tone={dispute.resolved_at ? good : bad} />
            </div>
            <p className="mt-1 text-sm text-muted">
                Signalé par : {dispute.opened_by_label.toLowerCase()}, le {formatDateTime(dispute.created_at)}
            </p>
            {dispute.description && <p className="mt-3 max-w-prose break-words whitespace-pre-line">{dispute.description}</p>}
            {children}
            {dispute.resolved_at && (
                <div className="mt-4 border-t border-line pt-3">
                    <p className="text-sm text-muted">Décision du {formatDateTime(dispute.resolved_at)}</p>
                    <p className="max-w-prose break-words whitespace-pre-line">{dispute.resolution}</p>
                </div>
            )}
            {!dispute.resolved_at && canResolve && (
                <Button className="mt-4" onClick={() => setResolving(true)}>
                    Résoudre
                </Button>
            )}
            {resolving && <ResolveDialog dispute={dispute} onClose={() => setResolving(false)} />}
        </article>
    );
}

function ResolveDialog({ dispute, onClose }: { dispute: Dispute; onClose: () => void }) {
    const form = useForm({ resolution: '' });

    return (
        <Dialog title={`Résoudre : ${dispute.category_label}`} onClose={onClose}>
            <form
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post(`/litiges/${dispute.id}/resoudre`, { preserveScroll: true, onSuccess: onClose });
                }}
            >
                <p className="mb-4 text-muted">La course repassera à « Livrée ». Une décision ne se modifie pas.</p>
                <Field label="Décision, visible par le client et le livreur" error={form.errors.resolution}>
                    {(control) => (
                        <textarea
                            {...control}
                            required
                            maxLength={1000}
                            rows={4}
                            className={controlClass}
                            value={form.data.resolution}
                            onChange={(event) => form.setData('resolution', event.target.value)}
                        />
                    )}
                </Field>
                <DialogActions onClose={onClose} label="Enregistrer la décision" disabled={form.processing} />
            </form>
        </Dialog>
    );
}
