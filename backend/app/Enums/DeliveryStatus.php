<?php

namespace App\Enums;

enum DeliveryStatus: string
{
    case Requested = 'requested';
    case Negotiating = 'negotiating';
    case Accepted = 'accepted';
    case ToPickup = 'to_pickup';
    case PickedUp = 'picked_up';
    case Delivering = 'delivering';
    case Delivered = 'delivered';
    case Cancelled = 'cancelled';
    case Disputed = 'disputed';

    /** Étapes pendant lesquelles un livreur est occupé par la course. */
    public const ONGOING = [self::Accepted, self::ToPickup, self::PickedUp, self::Delivering];

    /** Le client n'a pas encore choisi de livreur. */
    public function isOpen(): bool
    {
        return in_array($this, [self::Requested, self::Negotiating], true);
    }

    public function isOngoing(): bool
    {
        return in_array($this, self::ONGOING, true);
    }

    public function label(): string
    {
        return match ($this) {
            self::Requested => 'Demandée',
            self::Negotiating => 'En négociation',
            self::Accepted => 'Acceptée',
            self::ToPickup => 'En route vers le retrait',
            self::PickedUp => 'Colis récupéré',
            self::Delivering => 'En livraison',
            self::Delivered => 'Livrée',
            self::Cancelled => 'Annulée',
            self::Disputed => 'En litige',
        };
    }
}
