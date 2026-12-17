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

    public function label(): string
    {
        return match ($this) {
            self::Onboarding => 'Inscription en cours',
            self::PendingReview => 'À valider',
            self::Active => 'Actif',
            self::Blocked => 'Bloqué',
        };
    }
}
