import { Link } from '@inertiajs/react';
import { DateFilter, Filters, SelectFilter } from '@/components/filters';
import { PageLinks } from '@/components/page-links';
import { Table } from '@/components/table';
import { AppLayout } from '@/layouts/app-layout';
import { formatDateTime } from '@/lib/format';
import { withQuery } from '@/lib/url';
import type { LogEntry, Pagination } from '@/types';

type Props = {
    logs: LogEntry[];
    actions: { key: string; label: string }[];
    filters: { action: string | null; from: string | null; to: string | null };
    pagination: Pagination;
};

const subjectUrls = { client: '/clients', driver: '/livreurs', delivery: '/commandes' };

export default function Log({ logs, actions, filters, pagination }: Props) {
    return (
        <AppLayout title="Journal">
            <h1 className="text-3xl">Journal</h1>
            <Filters url="/journal" filters={filters}>
                {(values, set) => (
                    <>
                        <SelectFilter
                            label="Action"
                            value={values.action}
                            onChange={(value) => set('action', value)}
                            all="Toutes"
                            options={actions}
                        />
                        <DateFilter label="Du" value={values.from} onChange={(value) => set('from', value)} />
                        <DateFilter label="Au" value={values.to} onChange={(value) => set('to', value)} />
                    </>
                )}
            </Filters>
            {logs.length === 0 ? (
                <p className="py-14 text-center text-lg font-semibold">Aucune action pour ces filtres</p>
            ) : (
                <div className="mt-5">
                    <Table columns={['Date', 'Membre', 'Action', 'Concerne', 'Adresse IP']}>
                        {logs.map((log) => (
                            <tr key={log.id} className="border-b border-line align-top last:border-0">
                                <td className="px-4 py-3 whitespace-nowrap tabular-nums">{formatDateTime(log.created_at)}</td>
                                <td className="px-4 py-3 whitespace-nowrap">{log.actor ?? (log.ip_address ? 'Non connecté' : 'Serveur')}</td>
                                <td className="min-w-64 px-4 py-3">
                                    <span className="font-semibold">{log.label}</span>
                                    {log.details && <span className="block max-w-prose text-sm break-words text-muted">{log.details}</span>}
                                </td>
                                <td className="px-4 py-3">
                                    <Subject subject={log.subject} />
                                </td>
                                <td className="px-4 py-3 text-sm whitespace-nowrap text-muted tabular-nums">{log.ip_address ?? '–'}</td>
                            </tr>
                        ))}
                    </Table>
                    <PageLinks pagination={pagination} label="action" href={(page) => withQuery('/journal', { ...filters, page })} />
                </div>
            )}
        </AppLayout>
    );
}

function Subject({ subject }: { subject: LogEntry['subject'] }) {
    if (subject === null) return '–';
    if (subject.kind === 'staff') return subject.name;

    return (
        <Link href={`${subjectUrls[subject.kind]}/${subject.id}`} className="font-semibold hover:underline">
            {subject.name}
        </Link>
    );
}
