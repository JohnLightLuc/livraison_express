import { Link } from '@inertiajs/react';
import { AccountList } from '@/components/account-list';
import { AccountPill } from '@/components/status-pill';
import { formatDate, formatPhone, fullName } from '@/lib/format';
import type { AccountFilters, AccountStatus, Client, Pagination } from '@/types';

type Props = { clients: Client[]; filters: AccountFilters; pagination: Pagination };

const tabs: { status: AccountStatus | null; label: string }[] = [
    { status: null, label: 'Tous' },
    { status: 'active', label: 'Actifs' },
    { status: 'blocked', label: 'Bloqués' },
    { status: 'onboarding', label: 'En inscription' },
];

export default function Clients({ clients, filters, pagination }: Props) {
    return (
        <AccountList
            title="Clients"
            label="client"
            url="/clients"
            placeholder="Nom ou téléphone"
            tabs={tabs}
            filters={filters}
            pagination={pagination}
            emptyText="Aucun client ici"
            columns={['Client', 'Téléphone', 'Inscription', 'Statut']}
        >
            {clients.map((client) => (
                <tr key={client.id} className="relative border-b border-line last:border-0 hover:bg-sunken/50">
                    <td className="px-4 py-3">
                        {/* Le lien couvre toute la ligne. */}
                        <Link href={`/clients/${client.id}`} className="font-semibold after:absolute after:inset-0">
                            {fullName(client)}
                        </Link>
                    </td>
                    <td className="px-4 py-3 whitespace-nowrap tabular-nums">{formatPhone(client.phone)}</td>
                    <td className="px-4 py-3 whitespace-nowrap">{formatDate(client.created_at)}</td>
                    <td className="px-4 py-3">
                        <AccountPill status={client.status} />
                    </td>
                </tr>
            ))}
        </AccountList>
    );
}
