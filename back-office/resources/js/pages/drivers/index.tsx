import { Link } from '@inertiajs/react';
import { AccountList } from '@/components/account-list';
import { AccountPill, accountStatuses } from '@/components/status-pill';
import { formatDate, formatPhone, fullName } from '@/lib/format';
import type { AccountFilters, AccountStatus, Driver, Pagination } from '@/types';

type Props = { drivers: Driver[]; filters: AccountFilters; pagination: Pagination };

const tabs: { status: AccountStatus | null; label: string }[] = [
    { status: 'pending_review', label: accountStatuses.pending_review.label },
    { status: 'active', label: 'Actifs' },
    { status: 'blocked', label: 'Bloqués' },
    { status: 'onboarding', label: 'En inscription' },
    { status: null, label: 'Tous' },
];

export default function Drivers({ drivers, filters, pagination }: Props) {
    return (
        <AccountList
            title="Livreurs"
            label="livreur"
            url="/livreurs"
            placeholder="Nom, code ou téléphone"
            tabs={tabs}
            filters={filters}
            pagination={pagination}
            emptyText={filters.status === 'pending_review' ? 'Aucun dossier à valider' : 'Aucun livreur ici'}
            columns={['Livreur', 'Téléphone', 'Zone', 'Dossier envoyé', 'Statut']}
        >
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
        </AccountList>
    );
}
