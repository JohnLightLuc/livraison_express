<?php

namespace App\Enums;

enum AccountStatus: string
{
    /** Profil ou dossier pas encore complété. */
    case Onboarding = 'onboarding';
    /** Dossier livreur envoyé, « Documents en cours de validation ». */
    case PendingReview = 'pending_review';
    case Active = 'active';
    case Blocked = 'blocked';
}
