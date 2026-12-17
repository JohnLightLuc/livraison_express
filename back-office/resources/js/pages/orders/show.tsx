import { Link, usePage } from '@inertiajs/react';
import type { ReactNode } from 'react';
import { cancelledBy } from '@/components/deliveries-table';
import { DisputeCard } from '@/components/dispute-card';
import { OrderPill } from '@/components/status-pill';
import { AppLayout } from '@/layouts/app-layout';
import { formatDateTime, formatDistance, formatDuration, formatMoney, formatPhone } from '@/lib/format';
import type { Order, SharedProps } from '@/types';

const factorLabels: Record<string, string> = {
    demand: 'Forte demande',
    weather: 'Météo',
    rush: 'Heure de pointe',
    night: 'Nuit',
    traffic: 'Trafic',
};

export default function OrderFile({ order }: { order: Order }) {
    const permissions = usePage<SharedProps>().props.auth.staff?.permissions ?? [];
    const factors = Object.entries(order.price_details?.factors ?? {}).filter(([, pct]) => pct > 0);

    return (
        <AppLayout title="Commande">
            <Link href="/commandes" className="text-sm font-semibold text-brand hover:underline">
                Toutes les commandes
            </Link>
            <div className="mt-3 flex flex-wrap items-center gap-3">
                <h1 className="text-3xl">{order.dropoff}</h1>
                <OrderPill order={order} />
            </div>
            <p className="mt-1 text-muted">
                Depuis {order.pickup}, demandée le {formatDateTime(order.created_at)}
            </p>
            {order.cancelled_by && (
                <p className="mt-4 rounded-xl bg-danger-tint px-4 py-3 text-danger">
                    Annulée : {cancelledBy[order.cancelled_by]}
                    {order.cancel_reason && `. ${order.cancel_reason}`}
                </p>
            )}

            <div className="mt-6 grid items-start gap-5 xl:grid-cols-2">
                {order.disputes.length > 0 && (
                    <div className="space-y-4 xl:col-span-2">
                        {order.disputes.map((dispute) => (
                            <DisputeCard key={dispute.id} dispute={dispute} canResolve={permissions.includes('resolve_disputes')} />
                        ))}
                    </div>
                )}

                <Panel title="Contacts">
                    <Lines
                        items={[
                            [
                                'Client',
                                <Person
                                    key="client"
                                    name={order.client.name}
                                    phone={order.client.phone}
                                    href={permissions.includes('block_clients') ? `/clients/${order.client.id}` : undefined}
                                />,
                            ],
                            [
                                'Livreur',
                                order.driver ? (
                                    <Person
                                        key="driver"
                                        name={`${order.driver.name} (${order.driver.code})`}
                                        phone={order.driver.phone}
                                        href={permissions.includes('review_drivers') ? `/livreurs/${order.driver.id}` : undefined}
                                    />
                                ) : (
                                    'Pas encore choisi'
                                ),
                            ],
                            ['Destinataire', <Person key="recipient" name={order.recipient.name} phone={order.recipient.phone} />],
                        ]}
                    />
                </Panel>

                <Panel title="Prix">
                    <Lines
                        items={[
                            ['Prix final', order.price === null ? 'Pas encore fixé' : <strong key="price">{formatMoney(order.price)}</strong>],
                            ['Proposé par le client', formatMoney(order.proposed_price)],
                            ['Recommandé', formatMoney(order.recommended_price)],
                            ['Frais Express', order.fee === null || order.status === 'cancelled' ? '–' : formatMoney(order.fee)],
                            [
                                'Hausses appliquées',
                                factors.length === 0 ? 'Aucune' : factors.map(([key, pct]) => `${factorLabels[key] ?? key} + ${pct} %`).join(', '),
                            ],
                        ]}
                    />
                </Panel>

                <Panel title="Course">
                    <Lines
                        items={[
                            ['Trajet', `${formatDistance(order.distance_m)}, environ ${formatDuration(order.duration_s)}`],
                            ['Mode et véhicule', `${order.mode_label}, ${order.vehicle_label.toLowerCase()}`],
                            ...(order.needs_insulated_bag ? ([['Matériel', 'Sac isotherme demandé']] as Line[]) : []),
                            ...(order.note ? ([['Message du client', order.note]] as Line[]) : []),
                            ...(order.requires_code ? ([['Remise', 'Code à 4 chiffres demandé']] as Line[]) : []),
                            ...(order.recipient_confirmed_at
                                ? ([['Reçu par le destinataire', formatDateTime(order.recipient_confirmed_at)]] as Line[])
                                : []),
                            ...(order.rating
                                ? ([['Note donnée au livreur', <Rating key="r" score={order.rating} comment={order.rating_comment} />]] as Line[])
                                : []),
                            ...(order.client_rating
                                ? ([
                                      ['Note donnée au client', <Rating key="c" score={order.client_rating} comment={order.client_rating_comment} />],
                                  ] as Line[])
                                : []),
                        ]}
                    />
                    {(order.photos.pickup || order.photos.delivery) && (
                        <div className="mt-4 flex flex-wrap gap-5 border-t border-line pt-4 font-semibold text-brand">
                            {order.photos.pickup && <PhotoLink id={order.id} photo="pickup" label="Photo du retrait" />}
                            {order.photos.delivery && <PhotoLink id={order.id} photo="delivery" label="Photo de la remise" />}
                        </div>
                    )}
                </Panel>

                <Panel title="Étapes">
                    <ol className="space-y-2">
                        {order.timeline.map((step, index) => (
                            <li key={index} className="flex justify-between gap-4">
                                <span>{step.label}</span>
                                <span className="text-right text-muted tabular-nums">{formatDateTime(step.at)}</span>
                            </li>
                        ))}
                    </ol>
                </Panel>

                <Panel title="Réponses des livreurs">
                    {order.offers.length === 0 ? (
                        <p className="text-muted">Aucune réponse reçue.</p>
                    ) : (
                        <ul className="space-y-3">
                            {order.offers.map((offer) => (
                                <li key={offer.id} className="flex justify-between gap-4">
                                    <span>
                                        {offer.driver.name}
                                        <span className="block text-sm text-muted">
                                            {offer.is_counter ? 'Contre-offre' : 'Accord sur le prix'}, {offer.status_label.toLowerCase()}
                                        </span>
                                    </span>
                                    <span className="font-semibold whitespace-nowrap tabular-nums">{formatMoney(offer.price)}</span>
                                </li>
                            ))}
                        </ul>
                    )}
                </Panel>
            </div>
        </AppLayout>
    );
}

type Line = [label: string, value: ReactNode];

const Panel = ({ title, children }: { title: string; children: ReactNode }) => (
    <section className="rounded-2xl border border-line bg-card p-5">
        <h2 className="mb-4 text-lg">{title}</h2>
        {children}
    </section>
);

const Lines = ({ items }: { items: Line[] }) => (
    <dl className="space-y-3">
        {items.map(([label, value]) => (
            <div key={label} className="grid gap-x-4 sm:grid-cols-[11rem_minmax(0,1fr)]">
                <dt className="text-muted">{label}</dt>
                <dd className="break-words">{value}</dd>
            </div>
        ))}
    </dl>
);

const Person = ({ name, phone, href }: { name: string | null; phone: string; href?: string }) => (
    <>
        {href ? (
            <Link href={href} className="font-semibold hover:underline">
                {name || 'Nom non renseigné'}
            </Link>
        ) : (
            <span className="font-semibold">{name || 'Nom non renseigné'}</span>
        )}
        <a href={`tel:${phone}`} className="block text-brand tabular-nums hover:underline">
            {formatPhone(phone)}
        </a>
    </>
);

const Rating = ({ score, comment }: { score: number; comment: string | null }) => (
    <>
        {score} / 5{comment && <span className="block text-muted">{comment}</span>}
    </>
);

const PhotoLink = ({ id, photo, label }: { id: string; photo: string; label: string }) => (
    <a href={`/commandes/${id}/photos/${photo}`} target="_blank" rel="noreferrer" className="hover:underline">
        {label}
    </a>
);
