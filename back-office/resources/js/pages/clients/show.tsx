import { AccountHeader } from '@/components/account-header';
import { DeliveriesTable } from '@/components/deliveries-table';
import { PageLinks } from '@/components/page-links';
import { Stats } from '@/components/stats';
import { AppLayout } from '@/layouts/app-layout';
import { formatDate, formatMoney, formatPhone, formatRating, fullName } from '@/lib/format';
import type { Client, Delivery, Pagination } from '@/types';

type Props = { client: Client; deliveries: Delivery[] | null; pagination: Pagination | null };

export default function ClientFile({ client, deliveries, pagination }: Props) {
    const { activity } = client;
    const month = activity?.last_30_days;

    return (
        <AppLayout title={fullName(client)}>
            <AccountHeader
                account={client}
                label="client"
                url={`/clients/${client.id}`}
                back={{ href: '/clients', label: 'Tous les clients' }}
                facts={[
                    ['Téléphone', formatPhone(client.phone)],
                    ['Inscription', formatDate(client.created_at)],
                    ['Note des livreurs', activity?.rating && `${formatRating(activity.rating)} / 5 (${activity.ratings_count} avis)`],
                    ['Courses livrées', activity && String(activity.deliveries_count)],
                ]}
            />
            <div className="mt-6 border-t border-line pt-6">
                {month && (
                    <Stats
                        title="30 derniers jours"
                        items={[
                            ['Demandes', String(month.requests)],
                            ['Livrées', String(month.deliveries)],
                            ['Annulées par le client', String(month.cancelled)],
                            ['Dépensé', formatMoney(month.spent)],
                        ]}
                    />
                )}
            </div>

            {deliveries && pagination && (
                <>
                    <h2 className="mt-8 text-lg">Courses</h2>
                    {deliveries.length === 0 ? (
                        <p className="mt-3 text-muted">Aucune demande pour le moment.</p>
                    ) : (
                        <>
                            <DeliveriesTable deliveries={deliveries} of="client" />
                            <PageLinks pagination={pagination} label="course" href={(page) => `/clients/${client.id}?page=${page}`} />
                        </>
                    )}
                </>
            )}
        </AppLayout>
    );
}
