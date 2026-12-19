import { Link } from '@inertiajs/react';
import { TextField } from '@/components/field';
import { DateFilter, Filters } from '@/components/filters';
import { PageLinks } from '@/components/page-links';
import { OrderPill } from '@/components/status-pill';
import { Table } from '@/components/table';
import { Tabs } from '@/components/tabs';
import { AppLayout } from '@/layouts/app-layout';
import { formatDateTime, formatMoney } from '@/lib/format';
import { withQuery } from '@/lib/url';
import type { Delivery, OrderFilters, Pagination } from '@/types';

const states = [
    { key: null, label: 'Toutes' },
    { key: 'open', label: 'En négociation' },
    { key: 'ongoing', label: 'En cours' },
    { key: 'delivered', label: 'Livrées' },
    { key: 'disputed', label: 'En litige' },
    { key: 'cancelled', label: 'Annulées' },
];

export default function Orders({ orders, filters, pagination }: { orders: Delivery[]; filters: OrderFilters; pagination: Pagination }) {
    return (
        <AppLayout title="Commandes">
            <h1 className="text-3xl">Commandes</h1>
            <Filters url="/commandes" filters={filters}>
                {(values, set) => (
                    <>
                        <div className="w-full sm:w-72">
                            <TextField
                                label="Chercher"
                                type="search"
                                maxLength={100}
                                placeholder="Nom, téléphone, code ou adresse"
                                value={values.q ?? ''}
                                onChange={(event) => set('q', event.target.value)}
                            />
                        </div>
                        <DateFilter label="Du" value={values.from} onChange={(value) => set('from', value)} />
                        <DateFilter label="Au" value={values.to} onChange={(value) => set('to', value)} />
                    </>
                )}
            </Filters>
            <Tabs
                label="Filtrer par état"
                active={withQuery('/commandes', filters)}
                tabs={states.map((state) => ({ href: withQuery('/commandes', { ...filters, state: state.key }), label: state.label }))}
            />
            {orders.length === 0 ? (
                <p className="py-14 text-center text-lg font-semibold">Aucune commande pour ces filtres</p>
            ) : (
                <div className="mt-5">
                    <Table columns={['Trajet', 'Client', 'Livreur', { label: 'Prix', align: 'right' }, 'Date', 'Statut']}>
                        {orders.map((order) => (
                            <tr key={order.id} className="relative border-b border-line align-top last:border-0 hover:bg-sunken/50">
                                <td className="min-w-56 px-4 py-3">
                                    {/* Le lien couvre toute la ligne. */}
                                    <Link href={`/commandes/${order.id}`} className="font-semibold after:absolute after:inset-0">
                                        {order.pickup}
                                    </Link>
                                    <span className="block">vers {order.dropoff}</span>
                                </td>
                                <td className="px-4 py-3 whitespace-nowrap">{order.client.name || '–'}</td>
                                <td className="px-4 py-3 whitespace-nowrap">{order.driver?.name ?? '–'}</td>
                                <td className="px-4 py-3 text-right font-semibold whitespace-nowrap tabular-nums">
                                    {order.price === null ? '–' : formatMoney(order.price)}
                                </td>
                                <td className="px-4 py-3 whitespace-nowrap">{formatDateTime(order.created_at)}</td>
                                <td className="px-4 py-3">
                                    <OrderPill order={order} />
                                </td>
                            </tr>
                        ))}
                    </Table>
                    <PageLinks pagination={pagination} label="commande" href={(page) => withQuery('/commandes', { ...filters, page })} />
                </div>
            )}
        </AppLayout>
    );
}
