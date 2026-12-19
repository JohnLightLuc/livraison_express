<?php

namespace App\Services;

use App\Enums\CancelledBy;
use App\Models\Delivery;
use App\Models\User;

/** Résumé de l'activité d'un compte, pour son dossier dans le back-office. */
class AccountActivity
{
    private const RECENT_DAYS = 30;

    public function __construct(private DriverCredit $credit, private Settings $settings) {}

    /** @return array<string, mixed> */
    public function ofDriver(User $driver): array
    {
        $total = $driver->drivenDeliveries()->whereNotNull('delivered_at')
            ->selectRaw('count(*) as deliveries, count(rating) as ratings, avg(rating) as rating')->toBase()->first();
        $since = now()->subDays(self::RECENT_DAYS);
        $recent = $driver->drivenDeliveries()->where('delivered_at', '>=', $since)
            ->selectRaw('count(*) as deliveries, coalesce(sum(final_price), 0) as cash, coalesce(sum(fee_amount), 0) as fees')->toBase()->first();

        return [
            'credit' => $this->credit->balance($driver),
            'min_credit' => $this->settings->get('min_credit'),
            'is_online' => (bool) $driver->driverProfile?->is_online,
            'rating' => $total->rating === null ? null : round((float) $total->rating, 1),
            'ratings_count' => (int) $total->ratings,
            'deliveries_count' => (int) $total->deliveries,
            'last_30_days' => [
                'deliveries' => (int) $recent->deliveries,
                'cash' => (int) $recent->cash,
                'fees' => (int) $recent->fees,
                'net' => $recent->cash - $recent->fees,
                'cancelled' => $driver->drivenDeliveries()->where('cancelled_by', CancelledBy::Driver)->where('cancelled_at', '>=', $since)->count(),
            ],
        ];
    }

    /** @return array<string, mixed> */
    public function ofClient(User $client): array
    {
        $total = Delivery::where('client_id', $client->id)->whereNotNull('delivered_at')
            ->selectRaw('count(*) as deliveries, count(client_rating) as ratings, avg(client_rating) as rating')->toBase()->first();
        $recent = Delivery::where('client_id', $client->id)->where('created_at', '>=', now()->subDays(self::RECENT_DAYS))
            ->selectRaw('count(*) as requests, count(delivered_at) as deliveries')
            ->selectRaw('coalesce(sum(final_price) filter (where delivered_at is not null), 0) as spent')
            ->selectRaw('count(*) filter (where cancelled_by = ?) as cancelled', [CancelledBy::Client->value])->toBase()->first();

        return [
            'rating' => $total->rating === null ? null : round((float) $total->rating, 1),
            'ratings_count' => (int) $total->ratings,
            'deliveries_count' => (int) $total->deliveries,
            'last_30_days' => array_map(intval(...), (array) $recent),
        ];
    }
}
