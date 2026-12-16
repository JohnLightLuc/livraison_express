<?php

namespace App\Enums;

/** Les étapes suivantes (retrait, livraison, litige) s'ajouteront avec le suivi de course. */
enum DeliveryStatus: string
{
    case Requested = 'requested';
    case Negotiating = 'negotiating';
    case Accepted = 'accepted';
    case Cancelled = 'cancelled';

    /** Le client n'a pas encore choisi de livreur. */
    public function isOpen(): bool
    {
        return in_array($this, [self::Requested, self::Negotiating], true);
    }
}
