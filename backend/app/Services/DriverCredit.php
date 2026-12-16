<?php

namespace App\Services;

use App\Enums\CreditType;
use App\Jobs\SendSms;
use App\Models\AuditLog;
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

            $format = fn (int $value) => number_format($value, 0, ',', ' ').' F';
            SendSms::dispatch(
                $driver->phone,
                "Express : recharge de {$format($amount)}".($bonus > 0 ? " (+ {$format($bonus)} offerts)" : '')
                    .". Votre crédit : {$format($this->balance($driver))}.",
            )->afterCommit();
        });
    }
}
