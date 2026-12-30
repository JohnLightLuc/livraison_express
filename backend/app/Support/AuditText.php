<?php

namespace App\Support;

use App\Enums\BlockReason;
use App\Enums\DocumentType;
use App\Enums\Permission;
use App\Enums\StaffRole;
use App\Models\AuditLog;

/** Le journal en français : le nom de chaque action et ses détails en une phrase. */
class AuditText
{
    public const LABELS = [
        'staff.login' => 'Connexion',
        'staff.login_failed' => 'Connexion échouée',
        'staff.password_changed' => 'Mot de passe changé',
        'staff.created' => 'Membre ajouté',
        'staff.updated' => 'Membre modifié',
        'staff.access_reset' => 'Accès réinitialisé',
        'role.updated' => 'Droits d\'un rôle modifiés',
        'document.opened' => 'Document ouvert',
        'document.approved' => 'Document validé',
        'document.rejected' => 'Document refusé',
        'account.activated' => 'Livreur activé',
        'account.blocked' => 'Compte bloqué',
        'account.unblocked' => 'Compte débloqué',
        'credit.recharged' => 'Recharge enregistrée',
        'credit.corrected' => 'Recharge annulée',
        'dispute.resolved' => 'Litige résolu',
        'setting.updated' => 'Paramètre modifié',
        'data.exported' => 'Données exportées',
    ];

    private const EXPORTS = ['deliveries' => 'Commandes', 'credit' => 'Mouvements de crédit', 'drivers' => 'Livreurs', 'clients' => 'Clients'];

    public static function details(AuditLog $log): ?string
    {
        $data = $log->properties ?? [];
        $parts = match ($log->action) {
            'staff.login_failed' => [($data['email'] ?? 'Adresse inconnue').', '.(($data['step'] ?? '') === 'code' ? 'code incorrect' : 'mot de passe incorrect')],
            'staff.created' => [$data['email'] ?? null, self::role($data['role'] ?? null)],
            'staff.updated' => self::memberChanges($data),
            'role.updated' => [
                self::role($data['role'] ?? null),
                self::permissions('Ajouté', array_diff($data['new'] ?? [], $data['old'] ?? [])),
                self::permissions('Retiré', array_diff($data['old'] ?? [], $data['new'] ?? [])),
            ],
            'document.opened', 'document.approved', 'document.rejected' => [
                DocumentType::tryFrom($data['type'] ?? '')?->label(), $data['reason'] ?? null,
            ],
            'account.blocked' => [BlockReason::tryFrom($data['reason'] ?? '')?->label(), $data['note'] ?? null],
            'credit.recharged' => [self::money($data['amount'] ?? 0).(($data['bonus'] ?? 0) > 0 ? ', plus '.self::money($data['bonus']).' offerts' : ''), isset($data['deposit']) ? "dépôt {$data['deposit']}" : null],
            'credit.corrected' => [self::money(abs($data['amount'] ?? 0)).' retirés', $data['reason'] ?? null],
            'dispute.resolved' => [$data['resolution'] ?? null],
            'setting.updated' => [self::settingChange($data)],
            'data.exported' => [(self::EXPORTS[$data['type'] ?? ''] ?? '').', du '.self::day($data['from'] ?? '').' au '.self::day($data['to'] ?? '')],
            default => [],
        };

        return implode('. ', array_filter($parts)) ?: null;
    }

    /**
     * @param  array<string, array{mixed, mixed}>  $changes
     * @return list<string>
     */
    private static function memberChanges(array $changes): array
    {
        $parts = [];
        foreach ($changes as $field => [$old, $new]) {
            $parts[] = match ($field) {
                'role' => 'Rôle : '.self::role($old).' → '.self::role($new),
                'last_name' => "Nom : {$old} → {$new}",
                'first_name' => "Prénom : {$old} → {$new}",
                'disabled_at' => $new === null ? 'Compte réactivé' : 'Compte désactivé',
                default => $field,
            };
        }

        return $parts;
    }

    /** @param array<string> $keys */
    private static function permissions(string $label, array $keys): ?string
    {
        return $keys === [] ? null : "{$label} : ".implode(', ', array_map(
            fn (string $key) => Permission::tryFrom($key)?->label() ?? $key,
            $keys,
        ));
    }

    private static function role(?string $key): ?string
    {
        return StaffRole::tryFrom($key ?? '')?->label() ?? $key;
    }

    /** @param array<string, mixed> $data */
    private static function settingChange(array $data): string
    {
        $key = $data['key'] ?? '';
        $label = SettingsCatalog::name($key);

        return "{$label} : ".SettingsCatalog::format($key, $data['old'] ?? null).' → '.SettingsCatalog::format($key, $data['new'] ?? null);
    }

    private static function day(string $date): string
    {
        return implode('/', array_reverse(explode('-', $date)));
    }

    private static function money(int $amount): string
    {
        return number_format($amount, 0, ',', ' ').' F';
    }
}
