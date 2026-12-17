import { router, useForm } from '@inertiajs/react';
import { useEffect, useRef, useState } from 'react';
import { Button } from '@/components/button';
import { Dialog, DialogActions } from '@/components/dialog';
import { Field, controlClass } from '@/components/field';
import { DocumentPill } from '@/components/status-pill';
import { DriverLayout } from '@/layouts/driver-layout';
import { formatDate, formatDateTime, isPast } from '@/lib/format';
import type { Driver, DriverDocument } from '@/types';

const rejectionExamples = ['Photo floue ou illisible', 'Document expiré', 'Le nom ne correspond pas au compte', 'Document incomplet'];

export default function DriverFile({ driver }: { driver: Driver }) {
    const documents = driver.documents ?? [];
    const [openType, setOpenType] = useState<string | null>(null);
    const openDocument = documents.find((document) => document.type === openType);

    return (
        <DriverLayout driver={driver} tab="documents">
            <p className="text-muted">
                {driver.status === 'pending_review'
                    ? 'Une fois tous les documents validés, le compte devient actif et le livreur reçoit un SMS.'
                    : driver.submitted_at
                      ? `Dossier envoyé le ${formatDateTime(driver.submitted_at)}. Ouvrez un document pour le consulter.`
                      : "Le livreur n'a pas encore envoyé son dossier."}
            </p>

            <div className="mt-4 grid items-start gap-6 xl:grid-cols-[22rem_minmax(0,1fr)]">
                {documents.length === 0 ? (
                    <p className="font-semibold">Aucun document reçu.</p>
                ) : (
                    <ul className="overflow-hidden rounded-2xl border border-line bg-card">
                        {documents.map((document) => (
                            <li key={document.type} className="border-b border-line last:border-0">
                                <button
                                    type="button"
                                    aria-pressed={document.type === openType}
                                    onClick={() => setOpenType(document.type)}
                                    className="flex w-full items-start justify-between gap-3 px-4 py-3.5 text-left -outline-offset-2 hover:bg-sunken/50 aria-pressed:bg-sunken"
                                >
                                    <span>
                                        <span className="block font-semibold">{document.label}</span>
                                        {document.expires_at && (
                                            <span
                                                className={`block text-sm ${isPast(document.expires_at) ? 'font-semibold text-danger' : 'text-muted'}`}
                                            >
                                                {isPast(document.expires_at) ? 'Expiré le' : 'Expire le'} {formatDate(document.expires_at)}
                                            </span>
                                        )}
                                        {document.rejection_reason && <span className="block text-sm text-danger">{document.rejection_reason}</span>}
                                    </span>
                                    <DocumentPill status={document.status} />
                                </button>
                            </li>
                        ))}
                    </ul>
                )}
                {openDocument && (
                    <DocumentViewer key={openDocument.type} driverId={driver.id} document={openDocument} canDecide={driver.submitted_at !== null} />
                )}
            </div>
        </DriverLayout>
    );
}

type ViewerProps = { driverId: number; document: DriverDocument; canDecide: boolean };

/** Charger l'image inscrit l'ouverture du document au journal : elle n'est demandée qu'au clic. */
function DocumentViewer({ driverId, document, canDecide }: ViewerProps) {
    const url = `/livreurs/${driverId}/documents/${document.type}`;
    const [image, setImage] = useState<'loading' | 'ready' | 'failed'>('loading');
    const [rejecting, setRejecting] = useState(false);
    const approval = useForm({});
    const ref = useRef<HTMLElement>(null);
    const expired = document.expires_at !== null && isPast(document.expires_at);

    // Sur téléphone, la photo s'ouvre sous la liste : on l'amène à l'écran.
    useEffect(() => {
        ref.current?.scrollIntoView({ block: 'nearest' });
    }, []);

    return (
        <section ref={ref} aria-label={document.label} className="scroll-my-4 rounded-2xl border border-line bg-card p-4">
            <div className="mb-3 flex items-center justify-between gap-4">
                <h2 className="text-lg">{document.label}</h2>
                {image === 'ready' && (
                    <a href={url} target="_blank" rel="noreferrer" className="text-sm font-semibold text-brand hover:underline">
                        Voir en grand
                    </a>
                )}
            </div>
            <div className="flex min-h-64 items-center justify-center overflow-hidden rounded-xl bg-sunken">
                {image === 'loading' && <p className="text-muted">Chargement…</p>}
                {image === 'failed' && (
                    <p className="px-4 text-center text-danger">Cette photo ne s'affiche pas. Rechargez la page pour réessayer.</p>
                )}
                <img
                    src={url}
                    alt={`${document.label} du livreur`}
                    onLoad={() => {
                        setImage('ready');
                        if (!document.opened_at) router.reload({ only: ['driver'] });
                    }}
                    onError={() => setImage('failed')}
                    className={image === 'ready' ? 'max-h-[65vh] max-w-full object-contain' : 'hidden'}
                />
            </div>

            {document.status === 'pending' && canDecide && (
                <div className="mt-4">
                    {expired && <p className="mb-3 text-sm font-semibold text-danger">Ce document est expiré : il ne peut pas être validé.</p>}
                    <div className="flex flex-wrap gap-3">
                        <Button
                            disabled={image !== 'ready' || expired || approval.processing}
                            onClick={() => approval.post(`${url}/valider`, { preserveScroll: true })}
                        >
                            Valider
                        </Button>
                        <Button variant="dangerOutline" disabled={image !== 'ready' || approval.processing} onClick={() => setRejecting(true)}>
                            Refuser
                        </Button>
                    </div>
                </div>
            )}
            {document.reviewed_at && document.status !== 'pending' && (
                <p className="mt-3 text-sm text-muted">
                    {document.status === 'approved' ? 'Validé' : 'Refusé'} le {formatDateTime(document.reviewed_at)}
                </p>
            )}
            {rejecting && <RejectDialog label={document.label} url={`${url}/refuser`} onClose={() => setRejecting(false)} />}
        </section>
    );
}

function RejectDialog({ label, url, onClose }: { label: string; url: string; onClose: () => void }) {
    const form = useForm({ reason: '' });

    return (
        <Dialog title={`Refuser : ${label}`} onClose={onClose}>
            <form
                onSubmit={(event) => {
                    event.preventDefault();
                    form.post(url, { preserveScroll: true, onSuccess: onClose });
                }}
            >
                <Field label="Motif, visible par le livreur" error={form.errors.reason}>
                    {(control) => (
                        <textarea
                            {...control}
                            required
                            maxLength={500}
                            rows={3}
                            className={controlClass}
                            value={form.data.reason}
                            onChange={(event) => form.setData('reason', event.target.value)}
                        />
                    )}
                </Field>
                <div className="mt-3 flex flex-wrap gap-2">
                    {rejectionExamples.map((example) => (
                        <button
                            key={example}
                            type="button"
                            onClick={() => form.setData('reason', example)}
                            className="rounded-full border border-line-strong px-3 py-1.5 text-sm hover:bg-sunken"
                        >
                            {example}
                        </button>
                    ))}
                </div>
                <DialogActions onClose={onClose} label="Refuser le document" danger disabled={form.processing} />
            </form>
        </Dialog>
    );
}
