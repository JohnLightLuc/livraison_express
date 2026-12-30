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
use App\Services\Push\AccountNotifier;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use InvalidArgumentException;

/** Crédit prépayé du livreur : la somme de ses mouvements, en francs CFA. */
class DriverCredit
{
    public function __construct(private Settings $settings, private AccountNotifier $notifier) {}

    public function balance(User $driver): int
    {
        return (int) $driver->creditTransactions()->sum('amount');
    }

    /**
     * Répéter une recharge avec la même référence renvoie la première, sans ajouter de crédit.
     *
     * @param  Staff|null  $by  Agent qui encaisse, null pour la commande du serveur
     * @param  string|null  $reference  Identifiant choisi par le back-office avant l'envoi, créé ici sinon
     */
    public function recharge(User $driver, int $amount, ?Staff $by = null, ?string $reference = null): CreditTransaction
    {
        if ($amount <= 0) {
            throw new InvalidArgumentException('Le montant doit être positif.');
        }

        $reference ??= (string) Str::uuid();
        $bonus = $amount >= $this->settings->get('bonus_threshold')
            ? (int) floor($amount * $this->settings->get('bonus_pct') / 100)
            : 0;

        return DB::transaction(function () use ($driver, $amount, $bonus, $by, $reference) {
            User::whereKey($driver->id)->lockForUpdate()->sole();
            $previous = CreditTransaction::where('reference', $reference)->where('type', CreditType::Recharge)->first();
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

            SendSms::dispatch(
                $driver->phone,
                "Express : recharge de {$this->format($amount)}".($bonus > 0 ? " (+ {$this->format($bonus)} offerts)" : '')
                    .". Votre crédit : {$this->format($this->balance($driver))}.",
            )->afterCommit();
            $this->notifier->recharged($driver, $amount, $bonus, $this->balance($driver));

            return $recharge;
        });
    }

    /**
     * Annule une recharge saisie par erreur, avec son bonus. La recharge d'origine reste dans l'historique.
     * Le crédit peut devenir négatif si le livreur en a déjà utilisé une partie.
     */
    public function correct(CreditTransaction $recharge, string $reason, Staff $by): void
    {
        DB::transaction(function () use ($recharge, $reason, $by) {
            $driver = User::whereKey($recharge->driver_id)->lockForUpdate()->sole();
            if ($recharge->correction()->exists()) {
                throw new DomainException('already_corrected', 'Cette recharge a déjà été annulée.');
            }

            $amount = -($recharge->amount + ($recharge->bonus?->amount ?? 0));
            $driver->creditTransactions()->create([
                'type' => CreditType::Correction,
                'amount' => $amount,
                'staff_id' => $by->id,
                'corrects_id' => $recharge->id,
                'reason' => $reason,
            ]);
            AuditLog::record('credit.corrected', $driver, ['recharge_id' => $recharge->id, 'amount' => $amount, 'reason' => $reason]);

            $balance = $this->balance($driver);
            CreditUpdated::dispatch($driver->id, $balance);
            $this->goOfflineIfTooLow($driver, $balance);
            SendSms::dispatch(
                $driver->phone,
                "Express : votre recharge de {$this->format($recharge->amount)} a été annulée. Votre crédit : {$this->format($balance)}. Une question ? Contactez l'agence.",
            )->afterCommit();
            $this->notifier->rechargeCancelled($driver, $recharge->amount, $balance);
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
        if ($this->goOfflineIfTooLow($driver, $balance)) {
            SendSms::dispatch($driver->phone, "Express : votre crédit est de {$balance} F. Rechargez-le pour recevoir de nouvelles courses.")->afterCommit();
            $this->notifier->creditTooLow($driver, $balance);
        }
    }

    private function goOfflineIfTooLow(User $driver, int $balance): bool
    {
        $tooLow = $balance < $this->settings->get('min_credit');
        if ($tooLow) {
            $driver->driverProfile->update(['is_online' => false]);
        }

        return $tooLow;
    }

    private function format(int $amount): string
    {
        return number_format($amount, 0, ',', ' ').' F';
    }
}
