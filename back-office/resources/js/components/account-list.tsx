import { Link, router } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';
import { Button } from '@/components/button';
import { controlClass } from '@/components/field';
import { PageLinks } from '@/components/page-links';
import { AppLayout } from '@/layouts/app-layout';
import type { AccountFilters, AccountStatus, Pagination } from '@/types';

type Props = {
    title: string;
    /** « client » ou « livreur ». */
    label: string;
    url: string;
    placeholder: string;
    tabs: { status: AccountStatus | null; label: string }[];
    filters: AccountFilters;
    pagination: Pagination;
    emptyText: string;
    columns: string[];
    /** Lignes du tableau, vide s'il n'y a aucun résultat. */
    children: ReactNode[];
};

/** Page de recherche des clients ou des livreurs. */
export function AccountList({ title, label, url, placeholder, tabs, filters, pagination, emptyText, columns, children }: Props) {
    const [search, setSearch] = useState(filters.q ?? '');
    const listUrl = ({ status, q }: AccountFilters, page = 1) => {
        const query = new URLSearchParams();
        if (status) query.set('status', status);
        if (q) query.set('q', q);
        if (page > 1) query.set('page', String(page));

        return `${url}${query.size ? `?${query}` : ''}`;
    };

    return (
        <AppLayout title={title}>
            <div className="flex flex-wrap items-end justify-between gap-4">
                <h1 className="text-3xl">{title}</h1>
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
                        aria-label={`Chercher un ${label}`}
                        placeholder={placeholder}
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

            {children.length === 0 ? (
                <div className="py-14 text-center">
                    <p className="text-lg font-semibold">{filters.q ? `Aucun résultat pour « ${filters.q} »` : emptyText}</p>
                    {filters.q && filters.status && (
                        <Link href={listUrl({ status: null, q: filters.q })} className="mt-2 inline-block font-semibold text-brand hover:underline">
                            Chercher parmi tous les {label}s
                        </Link>
                    )}
                </div>
            ) : (
                <>
                    <div className="relative mt-5 overflow-x-auto rounded-2xl border border-line bg-card">
                        <table className="w-full text-left">
                            <thead className="text-sm text-muted">
                                <tr className="border-b border-line">
                                    {columns.map((column) => (
                                        <th key={column} className="px-4 py-3 font-semibold">
                                            {column}
                                        </th>
                                    ))}
                                </tr>
                            </thead>
                            <tbody>{children}</tbody>
                        </table>
                    </div>
                    <PageLinks pagination={pagination} label={label} href={(page) => listUrl(filters, page)} />
                </>
            )}
        </AppLayout>
    );
}
