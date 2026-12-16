<?php

namespace App\Enums;

enum OfferStatus: string
{
    case Pending = 'pending';
    case Accepted = 'accepted';
    /** Le client a choisi un autre livreur. */
    case Rejected = 'rejected';
    /** Le livreur a envoyé un nouveau prix. */
    case Replaced = 'replaced';
    /** Le livreur a été choisi sur une autre course. */
    case Withdrawn = 'withdrawn';
    /** La demande a été annulée ou a expiré. */
    case Expired = 'expired';
}
