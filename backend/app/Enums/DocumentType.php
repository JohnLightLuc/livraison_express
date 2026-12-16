<?php

namespace App\Enums;

enum DocumentType: string
{
    case Identity = 'identity';
    case DrivingLicense = 'driving_license';
    case VehicleRegistration = 'vehicle_registration';
    case Insurance = 'insurance';
    case ProfilePhoto = 'profile_photo';

    public function label(): string
    {
        return match ($this) {
            self::Identity => "Pièce d'identité",
            self::DrivingLicense => 'Permis de conduire',
            self::VehicleRegistration => 'Carte grise',
            self::Insurance => 'Assurance',
            self::ProfilePhoto => 'Photo de profil',
        };
    }

    /** Documents dont l'expiration bloque automatiquement le livreur. */
    public function expires(): bool
    {
        return in_array($this, [self::DrivingLicense, self::Insurance], true);
    }
}
