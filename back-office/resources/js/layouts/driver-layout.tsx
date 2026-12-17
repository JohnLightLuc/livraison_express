import { Link, usePage } from '@inertiajs/react';
import type { ReactNode } from 'react';
import { AccountHeader } from '@/components/account-header';
import { Pill, good } from '@/components/status-pill';
import { AppLayout } from '@/layouts/app-layout';
import { formatMoney, formatPhone, formatRating, fullName } from '@/lib/format';
import type { Driver, SharedProps } from '@/types';

const tabs = [
    { key: 'documents', label: 'Documents', path: '' },
    { key: 'credit', label: 'Crédit', path: '/credit' },
    { key: 'deliveries', label: 'Courses', path: '/courses', permission: 'view_orders' },
];

type Props = { driver: Driver; tab: 'documents' | 'credit' | 'deliveries'; children: ReactNode };

/** En-tête et onglets communs aux pages d'un dossier. */
export function DriverLayout({ driver, tab, children }: Props) {
    const permissions = usePage<SharedProps>().props.auth.staff?.permissions ?? [];
    const { activity } = driver;

    return (
        <AppLayout title={fullName(driver)}>
            <AccountHeader
                account={driver}
                label="livreur"
                url={`/livreurs/${driver.id}`}
                back={
                    driver.status === 'pending_review'
                        ? { href: '/livreurs?status=pending_review', label: 'Retour aux dossiers à valider' }
                        : { href: '/livreurs', label: 'Tous les livreurs' }
                }
                badge={activity?.is_online && <Pill label="En ligne" tone={good} />}
                facts={[
                    ['Code', driver.code],
                    ['Téléphone', formatPhone(driver.phone)],
                    ['Véhicule', driver.vehicle_label],
                    ['Zone', driver.zone_label],
                    ['Crédit', activity && formatMoney(activity.credit)],
                    ['Note', activity?.rating && `${formatRating(activity.rating)} / 5 (${activity.ratings_count} avis)`],
                    ['Courses livrées', activity && String(activity.deliveries_count)],
                ]}
            />
            <nav aria-label="Parties du dossier" className="mt-4 mb-6 flex gap-1 border-b border-line">
                {tabs
                    .filter((item) => !item.permission || permissions.includes(item.permission))
                    .map((item) => (
                        <Link
                            key={item.key}
                            href={`/livreurs/${driver.id}${item.path}`}
                            preserveScroll
                            aria-current={item.key === tab ? 'page' : undefined}
                            className={`-outline-offset-2 border-b-2 px-3 py-2.5 font-semibold ${item.key === tab ? 'border-brand text-brand' : 'border-transparent text-muted hover:text-ink'}`}
                        >
                            {item.label}
                        </Link>
                    ))}
            </nav>
            {children}
        </AppLayout>
    );
}
