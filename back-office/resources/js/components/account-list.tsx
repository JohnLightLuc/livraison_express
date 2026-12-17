import { Link, router } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';
import { Button } from '@/components/button';
import { controlClass } from '@/components/field';
import { PageLinks } from '@/components/page-links';
import { Table } from '@/components/table';
import { Tabs } from '@/components/tabs';
import { AppLayout } from '@/layouts/app-layout';
import { withQuery } from '@/lib/url';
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
    const listUrl = (query: AccountFilters, page = 1) => withQuery(url, { ...query, page });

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

            <Tabs
                label="Filtrer par statut"
                active={listUrl({ status: filters.status, q: filters.q })}
                tabs={tabs.map((tab) => ({ href: listUrl({ status: tab.status, q: filters.q }), label: tab.label }))}
            />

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
                    <div className="mt-5">
                        <Table columns={columns}>{children}</Table>
                    </div>
                    <PageLinks pagination={pagination} label={label} href={(page) => listUrl(filters, page)} />
                </>
            )}
        </AppLayout>
    );
}
