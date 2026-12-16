<?php

namespace App\Services;

use App\Enums\CreditType;
use App\Events\CreditUpdated;
use App\Jobs\SendSms;
use App\Models\AuditLog;
use App\Models\Delivery;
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

    public function recharge(User $driver, int $amount): void
    {
        if ($amount <= 0) {
            throw new InvalidArgumentException('Le montant doit être positif.');
        }

        $bonus = $amount >= $this->settings->get('bonus_threshold')
            ? (int) floor($amount * $this->settings->get('bonus_pct') / 100)
            : 0;

        DB::transaction(function () use ($driver, $amount, $bonus) {
            $driver->creditTransactions()->create(['type' => CreditType::Recharge, 'amount' => $amount]);
            if ($bonus > 0) {
                $driver->creditTransactions()->create(['type' => CreditType::Bonus, 'amount' => $bonus]);
            }

            AuditLog::record('credit.recharged', $driver, ['amount' => $amount, 'bonus' => $bonus]);

            CreditUpdated::dispatch($driver->id, $this->balance($driver));

            $format = fn (int $value) => number_format($value, 0, ',', ' ').' F';
            SendSms::dispatch(
                $driver->phone,
                "Express : recharge de {$format($amount)}".($bonus > 0 ? " (+ {$format($bonus)} offerts)" : '')
                    .". Votre crédit : {$format($this->balance($driver))}.",
            )->afterCommit();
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
