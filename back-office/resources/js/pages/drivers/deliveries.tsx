import { PageLinks } from '@/components/page-links';
import { Stats } from '@/components/stats';
import { Pill, bad, good, waiting } from '@/components/status-pill';
import { DriverLayout } from '@/layouts/driver-layout';
import { formatDateTime, formatMoney } from '@/lib/format';
import type { Driver, DriverDelivery, Pagination } from '@/types';

type Props = { driver: Driver; deliveries: DriverDelivery[]; pagination: Pagination };

const tones: Record<string, string> = { delivered: good, cancelled: bad, disputed: bad };
const cancelledBy = { client: 'par le client', driver: 'par le livreur', expiration: 'demande expirée' };

export default function DriverDeliveries({ driver, deliveries, pagination }: Props) {
    const month = driver.activity?.last_30_days;

    return (
        <DriverLayout driver={driver} tab="deliveries">
            {month && (
                <Stats
                    title="30 derniers jours"
                    items={[
                        ['Courses livrées', String(month.deliveries)],
                        ['Annulées par le livreur', String(month.cancelled)],
                        ['Espèces encaissées', formatMoney(month.cash)],
                        ['Frais Express', formatMoney(month.fees)],
                        ['Gains', formatMoney(month.net)],
                    ]}
                />
            )}

            {deliveries.length === 0 ? (
                <p className="mt-6 font-semibold">Aucune course pour le moment.</p>
            ) : (
                <>
                    <div className="relative mt-6 overflow-x-auto rounded-2xl border border-line bg-card">
                        <table className="w-full text-left">
                            <thead className="text-sm text-muted">
                                <tr className="border-b border-line">
                                    <th className="px-4 py-3 font-semibold">Trajet</th>
                                    <th className="px-4 py-3 font-semibold">Client</th>
                                    <th className="px-4 py-3 text-right font-semibold">Prix</th>
                                    <th className="px-4 py-3 text-right font-semibold">Frais</th>
                                    <th className="px-4 py-3 font-semibold">Statut</th>
                                    <th className="px-4 py-3 font-semibold">Note du client</th>
                                </tr>
                            </thead>
                            <tbody>
                                {deliveries.map((delivery) => (
                                    <tr key={delivery.id} className="border-b border-line align-top last:border-0">
                                        <td className="min-w-56 px-4 py-3">
                                            <span className="block font-semibold">{delivery.pickup}</span>
                                            <span className="block">vers {delivery.dropoff}</span>
                                            {delivery.accepted_at && (
                                                <span className="block text-sm text-muted">{formatDateTime(delivery.delivered_at ?? delivery.accepted_at)}</span>
                                            )}
                                        </td>
                                        <td className="px-4 py-3 whitespace-nowrap">{delivery.client}</td>
                                        <td className="px-4 py-3 text-right font-semibold whitespace-nowrap tabular-nums">
                                            {delivery.price === null ? '–' : formatMoney(delivery.price)}
                                        </td>
                                        <td className="px-4 py-3 text-right whitespace-nowrap tabular-nums">
                                            {/* Une course annulée ne coûte pas de frais. */}
                                            {delivery.fee === null || delivery.status === 'cancelled' ? '–' : formatMoney(delivery.fee)}
                                        </td>
                                        <td className="px-4 py-3">
                                            <Pill label={delivery.status_label} tone={tones[delivery.status] ?? waiting} />
                                            {delivery.cancelled_by && (
                                                <span className="mt-1 block max-w-48 text-sm break-words text-muted">
                                                    {cancelledBy[delivery.cancelled_by]}
                                                    {delivery.cancel_reason && ` : ${delivery.cancel_reason}`}
                                                </span>
                                            )}
                                        </td>
                                        <td className="px-4 py-3">
                                            {delivery.rating === null ? '–' : <span className="font-semibold">{delivery.rating} / 5</span>}
                                            {delivery.rating_comment && (
                                                <span className="block max-w-56 text-sm break-words text-muted">{delivery.rating_comment}</span>
                                            )}
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                    <PageLinks pagination={pagination} label="course" href={(page) => `/livreurs/${driver.id}/courses?page=${page}`} />
                </>
            )}
        </DriverLayout>
    );
}
