<?php

namespace App\Services;

use App\Enums\CreditType;
use App\Events\CreditUpdated;
use App\Exceptions\DomainException;
use App\Jobs\SendSms;
use App\Models\AuditLog;
use App\Models\CreditTransaction;
use App\Models\Delivery;
use App\Models\Staff;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

/** Crédit prépayé du livreur : la somme de ses mouvements, en francs CFA. */
class DriverCredit
{
    public function __construct(private Settings $settings) {}

    public function balance(User $driver): int
    {
        return (int) $driver->creditTransactions()->sum('amount');
    }

    /**
     * Répéter une recharge avec la même référence renvoie la première, sans ajouter de crédit.
     *
     * @param  Staff|null  $by  Agent qui encaisse, null pour la commande du serveur
     * @param  string|null  $reference  Identifiant choisi par le back-office avant l'envoi
     */
    public function recharge(User $driver, int $amount, ?Staff $by = null, ?string $reference = null): CreditTransaction
    {
        if ($amount <= 0) {
            throw new InvalidArgumentException('Le montant doit être positif.');
        }

        $bonus = $amount >= $this->settings->get('bonus_threshold')
            ? (int) floor($amount * $this->settings->get('bonus_pct') / 100)
            : 0;

        return DB::transaction(function () use ($driver, $amount, $bonus, $by, $reference) {
            User::whereKey($driver->id)->lockForUpdate()->sole();
            $previous = $reference === null ? null
                : CreditTransaction::where('reference', $reference)->where('type', CreditType::Recharge)->first();
            if ($previous !== null) {
                if ($previous->driver_id !== $driver->id || $previous->amount !== $amount) {
                    throw new DomainException('reference_reused', 'Cette référence a déjà servi pour une autre recharge.');
                }

                return $previous;
            }

            $origin = ['staff_id' => $by?->id, 'reference' => $reference];
            $recharge = $driver->creditTransactions()->create(['type' => CreditType::Recharge, 'amount' => $amount, ...$origin]);
            if ($bonus > 0) {
                $driver->creditTransactions()->create(['type' => CreditType::Bonus, 'amount' => $bonus, ...$origin]);
            }

            AuditLog::record('credit.recharged', $driver, ['amount' => $amount, 'bonus' => $bonus]);

            CreditUpdated::dispatch($driver->id, $this->balance($driver));

            $format = fn (int $value) => number_format($value, 0, ',', ' ').' F';
            SendSms::dispatch(
                $driver->phone,
                "Express : recharge de {$format($amount)}".($bonus > 0 ? " (+ {$format($bonus)} offerts)" : '')
                    .". Votre crédit : {$format($this->balance($driver))}.",
            )->afterCommit();

            return $recharge;
        });
    }

    /** Prélève les frais de la course, puis met le livreur hors ligne si son crédit ne suffit plus. */
    public function chargeFee(Delivery $delivery): void
    {
        $driver = $delivery->driver;
        $driver->creditTransactions()->create([
            'type' => CreditType::Fee,
            'amount' => -$delivery->fee_amount,
            'delivery_id' => $delivery->id,
        ]);

        $balance = $this->balance($driver);
        CreditUpdated::dispatch($driver->id, $balance);
        if ($balance < $this->settings->get('min_credit')) {
            $driver->driverProfile->update(['is_online' => false]);
            SendSms::dispatch($driver->phone, "Express : votre crédit est de {$balance} F. Rechargez-le pour recevoir de nouvelles courses.")->afterCommit();
        }
    }
}
