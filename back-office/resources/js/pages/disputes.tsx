import { Link } from '@inertiajs/react';
import { DisputeCard } from '@/components/dispute-card';
import { PageLinks } from '@/components/page-links';
import { Tabs } from '@/components/tabs';
import { AppLayout } from '@/layouts/app-layout';
import { formatMoney } from '@/lib/format';
import { withQuery } from '@/lib/url';
import type { Delivery, Dispute, Pagination } from '@/types';

type Props = { disputes: (Dispute & { delivery: Delivery })[]; status: 'open' | 'resolved'; pagination: Pagination };

export default function Disputes({ disputes, status, pagination }: Props) {
    return (
        <AppLayout title="Litiges">
            <h1 className="text-3xl">Litiges</h1>
            <Tabs
                label="Filtrer par état"
                active={`/litiges?status=${status}`}
                tabs={[
                    { href: '/litiges?status=open', label: 'À traiter' },
                    { href: '/litiges?status=resolved', label: 'Résolus' },
                ]}
            />
            {disputes.length === 0 ? (
                <p className="py-14 text-center text-lg font-semibold">{status === 'open' ? 'Aucun litige à traiter' : 'Aucun litige résolu'}</p>
            ) : (
                <div className="mt-5 max-w-3xl space-y-4">
                    {disputes.map((dispute) => (
                        <DisputeCard key={dispute.id} dispute={dispute} canResolve>
                            <p className="mt-3">
                                <Link href={`/commandes/${dispute.delivery.id}`} className="font-semibold text-brand hover:underline">
                                    {dispute.delivery.pickup} vers {dispute.delivery.dropoff}
                                </Link>
                                <span className="block text-sm text-muted">
                                    Client : {dispute.delivery.client.name}, livreur : {dispute.delivery.driver?.name ?? '–'}
                                    {dispute.delivery.price !== null && `, prix : ${formatMoney(dispute.delivery.price)}`}
                                </span>
                            </p>
                        </DisputeCard>
                    ))}
                    <PageLinks pagination={pagination} label="litige" href={(page) => withQuery('/litiges', { status, page })} />
                </div>
            )}
        </AppLayout>
    );
}
