<?php

namespace App\Services;

use App\Enums\AccountType;
use App\Models\CreditTransaction;
use App\Models\Delivery;
use App\Models\User;
use Carbon\CarbonImmutable;
use DateTimeInterface;
use Illuminate\Database\Eloquent\Builder;

/** Fichiers CSV pour un tableur en français : séparateur « ; », accents lisibles par Excel. */
class DataExport
{
    public const TYPES = ['deliveries', 'credit', 'drivers', 'clients'];

    private const EXCEL_ACCENTS = "\xEF\xBB\xBF";

    /** Écrit le fichier ligne par ligne, sans le garder en mémoire. */
    public function write(string $type, CarbonImmutable $from, CarbonImmutable $to): void
    {
        [$query, $columns] = match ($type) {
            'deliveries' => $this->deliveries(),
            'credit' => $this->credit(),
            'drivers' => $this->drivers(),
            'clients' => $this->clients(),
        };

        $file = fopen('php://output', 'w');
        fwrite($file, self::EXCEL_ACCENTS);
        fputcsv($file, array_keys($columns), ';', escape: '');

        $rows = $query->where('created_at', '>=', $from->startOfDay())->where('created_at', '<', $to->addDay()->startOfDay())->lazyById(500);
        foreach ($rows as $row) {
            fputcsv($file, array_map(fn (callable $value) => $this->cell($value($row)), $columns), ';', escape: '');
        }
        fclose($file);
    }

    /** @return array{Builder<Delivery>, array<string, callable(Delivery): mixed>} */
    private function deliveries(): array
    {
        return [Delivery::with('client', 'driver.driverProfile'), [
            'Commande' => fn (Delivery $delivery) => $delivery->id,
            'Demandée le' => fn (Delivery $delivery) => $delivery->created_at,
            'Livrée le' => fn (Delivery $delivery) => $delivery->delivered_at,
            'Statut' => fn (Delivery $delivery) => $delivery->status->label(),
            'Mode' => fn (Delivery $delivery) => $delivery->mode_label,
            'Véhicule' => fn (Delivery $delivery) => $delivery->vehicle->label(),
            'Retrait' => fn (Delivery $delivery) => $delivery->pickup_address,
            'Livraison' => fn (Delivery $delivery) => $delivery->dropoff_address,
            'Distance (m)' => fn (Delivery $delivery) => $delivery->distance_m,
            'Client' => fn (Delivery $delivery) => $delivery->client->shortName(),
            'Code livreur' => fn (Delivery $delivery) => $delivery->driver?->driverProfile->code,
            'Livreur' => fn (Delivery $delivery) => $delivery->driver?->shortName(),
            'Prix recommandé' => fn (Delivery $delivery) => $delivery->recommended_price,
            'Prix final' => fn (Delivery $delivery) => $delivery->final_price,
            // Les frais ne sont pris qu'à la livraison.
            'Frais Express' => fn (Delivery $delivery) => $delivery->delivered_at === null ? null : $delivery->fee_amount,
            'Note du client' => fn (Delivery $delivery) => $delivery->rating,
        ]];
    }

    /** @return array{Builder<CreditTransaction>, array<string, callable(CreditTransaction): mixed>} */
    private function credit(): array
    {
        return [CreditTransaction::with('driver.driverProfile', 'staff', 'payment'), [
            'Date' => fn (CreditTransaction $movement) => $movement->created_at,
            'Code livreur' => fn (CreditTransaction $movement) => $movement->driver->driverProfile?->code,
            'Livreur' => fn (CreditTransaction $movement) => $movement->driver->shortName(),
            'Mouvement' => fn (CreditTransaction $movement) => $movement->type->label(),
            'Montant' => fn (CreditTransaction $movement) => $movement->amount,
            'Agent' => fn (CreditTransaction $movement) => $movement->staff?->fullName(),
            'Référence du dépôt' => fn (CreditTransaction $movement) => $movement->deposit_reference,
            'Paiement en ligne' => fn (CreditTransaction $movement) => $movement->payment?->method->label(),
            'Motif' => fn (CreditTransaction $movement) => $movement->reason,
            'Commande' => fn (CreditTransaction $movement) => $movement->delivery_id,
        ]];
    }

    /** @return array{Builder<User>, array<string, callable(User): mixed>} */
    private function drivers(): array
    {
        return [
            User::where('account_type', AccountType::Driver)->with('driverProfile')->withSum('creditTransactions as balance', 'amount')
                ->withCount(['drivenDeliveries as delivered' => fn (Builder $query) => $query->whereNotNull('delivered_at')]),
            [
                'Code livreur' => fn (User $driver) => $driver->driverProfile?->code,
                ...$this->accountColumns(),
                'Commune' => fn (User $driver) => config('express.zones')[$driver->driverProfile?->zone] ?? null,
                'Véhicule' => fn (User $driver) => $driver->driverProfile?->vehicle?->label(),
                'Crédit' => fn (User $driver) => (int) $driver->balance,
                'Courses livrées' => fn (User $driver) => $driver->delivered,
            ],
        ];
    }

    /** @return array{Builder<User>, array<string, callable(User): mixed>} */
    private function clients(): array
    {
        return [
            User::where('account_type', AccountType::Client)->addSelect(['delivered' => Delivery::selectRaw('count(*)')
                ->whereColumn('client_id', 'users.id')->whereNotNull('delivered_at')]),
            [
                'Numéro' => fn (User $client) => $client->id,
                ...$this->accountColumns(),
                'Courses livrées' => fn (User $client) => $client->delivered,
            ],
        ];
    }

    /** @return array<string, callable(User): mixed> */
    private function accountColumns(): array
    {
        return [
            'Prénom' => fn (User $user) => $user->first_name,
            'Nom' => fn (User $user) => $user->last_name,
            // Sans « +225 » : un tableur prendrait le numéro pour un nombre.
            'Téléphone' => fn (User $user) => trim(chunk_split(preg_replace('/^\+225/', '', $user->phone), 2, ' ')),
            'Statut' => fn (User $user) => $user->status->label(),
            'Inscription' => fn (User $user) => $user->created_at,
        ];
    }

    private function cell(mixed $value): string|int|null
    {
        return match (true) {
            $value instanceof DateTimeInterface => $value->format('d/m/Y H:i'),
            // Un texte saisi qui commence ainsi serait exécuté comme une formule par le tableur.
            is_string($value) && preg_match('/^[=+\-@\t\r]/', $value) === 1 => "'{$value}",
            default => $value,
        };
    }
}
