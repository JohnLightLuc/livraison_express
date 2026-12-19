import { DeliveriesTable } from '@/components/deliveries-table';
import { PageLinks } from '@/components/page-links';
import { Stats } from '@/components/stats';
import { DriverLayout } from '@/layouts/driver-layout';
import { formatMoney } from '@/lib/format';
import type { Delivery, Driver, Pagination } from '@/types';

type Props = { driver: Driver; deliveries: Delivery[]; pagination: Pagination };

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
                    <DeliveriesTable deliveries={deliveries} of="driver" />
                    <PageLinks pagination={pagination} label="course" href={(page) => `/livreurs/${driver.id}/courses?page=${page}`} />
                </>
            )}
        </DriverLayout>
    );
}
