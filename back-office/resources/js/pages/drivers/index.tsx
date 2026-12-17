import { Link, router } from '@inertiajs/react';
import { useState } from 'react';
import { Button } from '@/components/button';
import { controlClass } from '@/components/field';
import { AccountPill, accountStatuses } from '@/components/status-pill';
import { AppLayout } from '@/layouts/app-layout';
import { formatDate, formatPhone, fullName } from '@/lib/format';
import type { AccountStatus, Driver } from '@/types';

type Filters = { status: AccountStatus | null; q: string | null };
type Props = { drivers: Driver[]; filters: Filters; pagination: { page: number; last_page: number; total: number } };

const tabs: { status: AccountStatus | null; label: string }[] = [
    { status: 'pending_review', label: accountStatuses.pending_review.label },
    { status: 'active', label: 'Actifs' },
    { status: 'blocked', label: 'Bloqués' },
    { status: 'onboarding', label: 'En inscription' },
    { status: null, label: 'Tous' },
];

function listUrl({ status, q }: Filters, page = 1) {
    const query = new URLSearchParams();
    if (status) query.set('status', status);
    if (q) query.set('q', q);
    if (page > 1) query.set('page', String(page));

    return `/livreurs${query.size ? `?${query}` : ''}`;
}

export default function Drivers({ drivers, filters, pagination }: Props) {
    const [search, setSearch] = useState(filters.q ?? '');

    return (
        <AppLayout title="Livreurs">
            <div className="flex flex-wrap items-end justify-between gap-4">
                <h1 className="text-3xl">Livreurs</h1>
                <form
                    role="search"
                    className="flex w-full gap-2 sm:w-auto"
                    onSubmit={(event) => {
                        event.preventDefault();
                        router.get(listUrl({ ...filters, q: search.trim() || null }));
                    }}
                >
                    <input
                        type="search"
                        aria-label="Chercher un livreur"
                        placeholder="Nom, code ou téléphone"
                        maxLength={100}
                        value={search}
                        onChange={(event) => setSearch(event.target.value)}
                        className={`${controlClass} sm:w-72`}
                    />
                    <Button type="submit" variant="secondary">
                        Chercher
                    </Button>
                </form>
            </div>

            <nav aria-label="Filtrer par statut" className="mt-6 flex gap-1 overflow-x-auto border-b border-line">
                {tabs.map((tab) => {
                    const active = tab.status === filters.status;

                    return (
                        <Link
                            key={tab.label}
                            href={listUrl({ status: tab.status, q: filters.q })}
                            aria-current={active ? 'true' : undefined}
                            className={`-outline-offset-2 border-b-2 px-3 py-2.5 font-semibold whitespace-nowrap ${active ? 'border-brand text-brand' : 'border-transparent text-muted hover:text-ink'}`}
                        >
                            {tab.label}
                        </Link>
                    );
                })}
            </nav>

            {drivers.length === 0 ? (
                <div className="py-14 text-center">
                    <p className="text-lg font-semibold">
                        {filters.q ? `Aucun résultat pour « ${filters.q} »` : filters.status === 'pending_review' ? 'Aucun dossier à valider' : 'Aucun livreur ici'}
                    </p>
                    {filters.q && filters.status && (
                        <Link href={listUrl({ status: null, q: filters.q })} className="mt-2 inline-block font-semibold text-brand hover:underline">
                            Chercher parmi tous les livreurs
                        </Link>
                    )}
                </div>
            ) : (
                <>
                    <div className="mt-5 overflow-x-auto rounded-2xl border border-line bg-card">
                        <table className="w-full text-left">
                            <thead className="text-sm text-muted">
                                <tr className="border-b border-line">
                                    <th className="px-4 py-3 font-semibold">Livreur</th>
                                    <th className="px-4 py-3 font-semibold">Téléphone</th>
                                    <th className="px-4 py-3 font-semibold">Zone</th>
                                    <th className="px-4 py-3 font-semibold">Dossier envoyé</th>
                                    <th className="px-4 py-3 font-semibold">Statut</th>
                                </tr>
                            </thead>
                            <tbody>
                                {drivers.map((driver) => (
                                    <tr key={driver.id} className="relative border-b border-line last:border-0 hover:bg-sunken/50">
                                        <td className="px-4 py-3">
                                            {/* Le lien couvre toute la ligne. */}
                                            <Link href={`/livreurs/${driver.id}`} className="font-semibold after:absolute after:inset-0">
                                                {fullName(driver)}
                                            </Link>
                                            {driver.code && <span className="block text-sm whitespace-nowrap text-muted">{driver.code}</span>}
                                        </td>
                                        <td className="px-4 py-3 whitespace-nowrap tabular-nums">{formatPhone(driver.phone)}</td>
                                        <td className="px-4 py-3">{driver.zone_label ?? '–'}</td>
                                        <td className="px-4 py-3 whitespace-nowrap">{driver.submitted_at ? formatDate(driver.submitted_at) : '–'}</td>
                                        <td className="px-4 py-3">
                                            <AccountPill status={driver.status} />
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                    <div className="mt-4 flex items-center justify-between gap-4 text-sm text-muted">
                        <p>
                            {pagination.total} livreur{pagination.total > 1 ? 's' : ''}
                            {pagination.last_page > 1 && `, page ${pagination.page} sur ${pagination.last_page}`}
                        </p>
                        <div className="flex gap-5 font-semibold text-brand">
                            {pagination.page > 1 && <Link href={listUrl(filters, pagination.page - 1)}>Précédent</Link>}
                            {pagination.page < pagination.last_page && <Link href={listUrl(filters, pagination.page + 1)}>Suivant</Link>}
                        </div>
                    </div>
                </>
            )}
        </AppLayout>
    );
}
