<?php

namespace App\Enums;

/** Permissions du back-office (docs/REGLES.md, section 12). */
enum Permission: string
{
    case ViewOrders = 'view_orders';
    case ResolveDisputes = 'resolve_disputes';
    case ManagePricing = 'manage_pricing';
    case ReviewDrivers = 'review_drivers';
    case RechargeDrivers = 'recharge_drivers';
    case CorrectRecharges = 'correct_recharges';
    case BlockClients = 'block_clients';
    case ExportData = 'export_data';
    case ManageTeam = 'manage_team';
    case ViewSecurity = 'view_security';

    /** Réservées à l'administrateur : droits de l'équipe, journal, et annulation d'une recharge encaissée. */
    private const ADMIN_ONLY = [self::CorrectRecharges, self::ManageTeam, self::ViewSecurity];

    /** @return list<self> */
    public static function assignable(): array
    {
        return array_values(array_filter(self::cases(), fn (self $permission) => ! in_array($permission, self::ADMIN_ONLY, true)));
    }

    public function label(): string
    {
        return match ($this) {
            self::ViewOrders => 'Voir les commandes',
            self::ResolveDisputes => 'Traiter les litiges',
            self::ManagePricing => 'Modifier les prix, seuils et contacts',
            self::ReviewDrivers => 'Valider les livreurs et leurs documents',
            self::RechargeDrivers => 'Enregistrer une recharge livreur',
            self::CorrectRecharges => 'Annuler une recharge',
            self::BlockClients => 'Bloquer un client',
            self::ExportData => 'Exporter les données',
            self::ManageTeam => "Gérer l'équipe et les rôles",
            self::ViewSecurity => 'Accéder à la sécurité et au journal',
        };
    }
}
