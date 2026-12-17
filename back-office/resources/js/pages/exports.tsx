import { useState } from 'react';
import { Button } from '@/components/button';
import { TextField } from '@/components/field';
import { AppLayout } from '@/layouts/app-layout';

const files = [
    {
        type: 'deliveries',
        label: 'Commandes',
        content: 'Trajet, statut, client, livreur, prix et frais de chaque commande passée pendant la période.',
    },
    { type: 'credit', label: 'Mouvements de crédit', content: 'Recharges, bonus, frais et annulations, avec le livreur et l’agent.' },
    { type: 'drivers', label: 'Livreurs', content: 'Livreurs inscrits pendant la période : téléphone, commune, statut, crédit et courses livrées.' },
    { type: 'clients', label: 'Clients', content: 'Clients inscrits pendant la période : téléphone, statut et courses livrées.' },
];

export default function Exports({ from, to }: { from: string; to: string }) {
    const [period, setPeriod] = useState({ from, to });

    return (
        <AppLayout title="Exports">
            <h1 className="text-3xl">Exports</h1>
            <p className="mt-2 max-w-prose text-muted">
                Fichiers CSV à ouvrir dans Excel ou un autre tableur. Ils contiennent des données personnelles : chaque téléchargement est inscrit au
                journal.
            </p>
            {/* Envoi classique : le navigateur télécharge le fichier et la page reste ouverte. */}
            <form method="get" action="/exports/deliveries" className="mt-6 max-w-3xl">
                <div className="grid max-w-md grid-cols-2 gap-3">
                    <TextField
                        label="Du"
                        type="date"
                        name="from"
                        required
                        max={period.to}
                        value={period.from}
                        onChange={(event) => setPeriod({ ...period, from: event.target.value })}
                    />
                    <TextField
                        label="Au"
                        type="date"
                        name="to"
                        required
                        min={period.from}
                        value={period.to}
                        onChange={(event) => setPeriod({ ...period, to: event.target.value })}
                    />
                </div>
                <ul className="mt-6 divide-y divide-line rounded-2xl border border-line bg-card px-5">
                    {files.map((file) => (
                        <li key={file.type} className="flex flex-wrap items-center justify-between gap-x-6 gap-y-3 py-4">
                            <div className="min-w-0 flex-1 basis-64">
                                <h2 className="text-lg">{file.label}</h2>
                                <p className="text-sm text-muted">{file.content}</p>
                            </div>
                            <Button type="submit" variant="secondary" formAction={`/exports/${file.type}`} aria-label={`Télécharger : ${file.label}`}>
                                Télécharger
                            </Button>
                        </li>
                    ))}
                </ul>
            </form>
        </AppLayout>
    );
}
