import { Link, usePage } from '@inertiajs/react';
import { PageLinks } from '@/components/page-links';
import { DriverLayout } from '@/layouts/driver-layout';
import { formatDateTime, formatMoney } from '@/lib/format';
import type { CreditMovement, Driver, Pagination, SharedProps } from '@/types';

type Props = { driver: Driver; movements: CreditMovement[]; pagination: Pagination };

export default function DriverCredit({ driver, movements, pagination }: Props) {
    const canRecharge = usePage<SharedProps>().props.auth.staff?.permissions.includes('recharge_drivers');
    const { activity } = driver;

    return (
        <DriverLayout driver={driver} tab="credit">
            <div className="flex flex-wrap items-center justify-between gap-4">
                {activity && (
                    <p>
                        Crédit actuel : <strong className={activity.credit < 0 ? 'text-danger' : ''}>{formatMoney(activity.credit)}</strong>
                        {activity.credit < activity.min_credit && (
                            <span className="block text-danger">
                                Sous le minimum de {formatMoney(activity.min_credit)} : il ne peut pas recevoir de demandes.
                            </span>
                        )}
                    </p>
                )}
                {canRecharge && driver.code && (
                    <Link href={`/recharges?code=${encodeURIComponent(driver.code)}`} className="font-semibold text-brand hover:underline">
                        Faire une recharge
                    </Link>
                )}
            </div>

            {movements.length === 0 ? (
                <p className="mt-5 font-semibold">Aucun mouvement de crédit.</p>
            ) : (
                <>
                    <div className="relative mt-5 overflow-x-auto rounded-2xl border border-line bg-card">
                        <table className="w-full text-left">
                            <thead className="text-sm text-muted">
                                <tr className="border-b border-line">
                                    <th className="px-4 py-3 font-semibold">Mouvement</th>
                                    <th className="px-4 py-3 text-right font-semibold">Montant</th>
                                    <th className="px-4 py-3 font-semibold">Date</th>
                                    <th className="px-4 py-3 font-semibold">Agent</th>
                                </tr>
                            </thead>
                            <tbody>
                                {movements.map((movement) => (
                                    <tr key={movement.id} className="border-b border-line align-top last:border-0">
                                        <td className="px-4 py-3">
                                            <span className="font-semibold">{movement.label}</span>
                                            {movement.reason && (
                                                <span className="block max-w-sm text-sm break-words text-muted">{movement.reason}</span>
                                            )}
                                        </td>
                                        <td
                                            className={`px-4 py-3 text-right font-semibold whitespace-nowrap tabular-nums ${movement.amount > 0 ? 'text-brand' : ''}`}
                                        >
                                            {movement.amount > 0 && '+'}
                                            {formatMoney(movement.amount)}
                                        </td>
                                        <td className="px-4 py-3 whitespace-nowrap">{formatDateTime(movement.created_at)}</td>
                                        <td className="px-4 py-3">{movement.staff ?? '–'}</td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                    <PageLinks pagination={pagination} label="mouvement" href={(page) => `/livreurs/${driver.id}/credit?page=${page}`} />
                </>
            )}
        </DriverLayout>
    );
}
