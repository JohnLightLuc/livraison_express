<?php

namespace App\Services;

use App\Events\DriverMoved;
use App\Exceptions\DomainException;
use App\Models\User;
use App\Services\Routing\EstimatedRouteProvider;
use App\Support\Coordinates;

class DriverAvailability
{
    public function __construct(private DriverCredit $credit, private Settings $settings, private EstimatedRouteProvider $estimate) {}

    public function goOnline(User $driver, Coordinates $position): void
    {
        $minimum = $this->settings->get('min_credit');
        $balance = $this->credit->balance($driver);

        if ($balance < $minimum) {
            throw new DomainException('insufficient_credit', 'Votre crédit est insuffisant. Rechargez-le pour recevoir des courses.', 409, [
                'credit' => $balance,
                'minimum' => $minimum,
            ]);
        }

        $driver->driverProfile->update(['is_online' => true]);
        $this->locate($driver, $position);
    }

    public function goOffline(User $driver): void
    {
        $driver->driverProfile->update(['is_online' => false]);
    }

    public function locate(User $driver, Coordinates $position): void
    {
        $driver->driverProfile->update(['lat' => $position->lat, 'lng' => $position->lng, 'located_at' => now()]);

        $delivery = $driver->ongoingDelivery();
        if ($delivery !== null) {
            DriverMoved::dispatch($delivery->id, $delivery->client_id, $position, $this->estimate->route($position, $delivery->nextStop())->durationSeconds);
        }
    }
}
