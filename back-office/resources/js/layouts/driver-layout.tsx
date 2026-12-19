import { usePage } from '@inertiajs/react';
import type { ReactNode } from 'react';
import { AccountHeader } from '@/components/account-header';
import { Pill, good } from '@/components/status-pill';
import { Tabs } from '@/components/tabs';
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
    const url = `/livreurs/${driver.id}`;

    return (
        <AppLayout title={fullName(driver)}>
            <AccountHeader
                account={driver}
                label="livreur"
                url={url}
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
            <div className="-mt-2 mb-6">
                <Tabs
                    label="Parties du dossier"
                    preserveScroll
                    active={`${url}${tabs.find((item) => item.key === tab)?.path}`}
                    tabs={tabs
                        .filter((item) => !item.permission || permissions.includes(item.permission))
                        .map((item) => ({ href: `${url}${item.path}`, label: item.label }))}
                />
            </div>
            {children}
        </AppLayout>
    );
}
