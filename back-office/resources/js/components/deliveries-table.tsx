import { Link, usePage } from '@inertiajs/react';
import { Pill, bad, good, waiting } from '@/components/status-pill';
import { formatDateTime, formatMoney } from '@/lib/format';
import type { Delivery, SharedProps } from '@/types';

const tones: Record<string, string> = { delivered: good, cancelled: bad, disputed: bad };
const cancelledBy = { client: 'par le client', driver: 'par le livreur', expiration: 'demande expirée' };

/** Courses d'un client ou d'un livreur : le nom et la note affichés sont ceux de l'autre partie. */
export function DeliveriesTable({ deliveries, of }: { deliveries: Delivery[]; of: 'client' | 'driver' }) {
    const permissions = usePage<SharedProps>().props.auth.staff?.permissions ?? [];
    const isDriver = of === 'driver';
    const otherUrl = isDriver ? '/clients' : '/livreurs';
    const canOpenOther = permissions.includes(isDriver ? 'block_clients' : 'review_drivers');

    return (
        <div className="relative mt-4 overflow-x-auto rounded-2xl border border-line bg-card">
            <table className="w-full text-left">
                <thead className="text-sm text-muted">
                    <tr className="border-b border-line">
                        <th className="px-4 py-3 font-semibold">Trajet</th>
                        <th className="px-4 py-3 font-semibold">{isDriver ? 'Client' : 'Livreur'}</th>
                        <th className="px-4 py-3 text-right font-semibold">Prix</th>
                        {isDriver && <th className="px-4 py-3 text-right font-semibold">Frais</th>}
                        <th className="px-4 py-3 font-semibold">Statut</th>
                        <th className="px-4 py-3 font-semibold">{isDriver ? 'Note du client' : 'Note du livreur'}</th>
                    </tr>
                </thead>
                <tbody>
                    {deliveries.map((delivery) => {
                        const other = isDriver ? delivery.client : delivery.driver;
                        const rating = isDriver ? delivery.rating : delivery.client_rating;
                        const comment = isDriver ? delivery.rating_comment : delivery.client_rating_comment;

                        return (
                            <tr key={delivery.id} className="border-b border-line align-top last:border-0">
                                <td className="min-w-56 px-4 py-3">
                                    <span className="block font-semibold">{delivery.pickup}</span>
                                    <span className="block">vers {delivery.dropoff}</span>
                                    <span className="block text-sm text-muted">
                                        {formatDateTime(delivery.delivered_at ?? delivery.accepted_at ?? delivery.created_at)}
                                    </span>
                                </td>
                                <td className="px-4 py-3 whitespace-nowrap">
                                    {other && canOpenOther ? (
                                        <Link href={`${otherUrl}/${other.id}`} className="font-semibold hover:underline">
                                            {other.name}
                                        </Link>
                                    ) : (
                                        (other?.name ?? '–')
                                    )}
                                </td>
                                <td className="px-4 py-3 text-right font-semibold whitespace-nowrap tabular-nums">
                                    {delivery.price === null ? '–' : formatMoney(delivery.price)}
                                </td>
                                {isDriver && (
                                    <td className="px-4 py-3 text-right whitespace-nowrap tabular-nums">
                                        {/* Une course annulée ne coûte pas de frais. */}
                                        {delivery.fee === null || delivery.status === 'cancelled' ? '–' : formatMoney(delivery.fee)}
                                    </td>
                                )}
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
                                    {rating === null ? '–' : <span className="font-semibold">{rating} / 5</span>}
                                    {comment && <span className="block max-w-56 text-sm break-words text-muted">{comment}</span>}
                                </td>
                            </tr>
                        );
                    })}
                </tbody>
            </table>
        </div>
    );
}
