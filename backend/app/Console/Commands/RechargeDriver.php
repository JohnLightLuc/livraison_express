<?php

namespace App\Console\Commands;

use App\Models\DriverProfile;
use App\Services\DriverCredit;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

#[Signature('express:recharge {code : Code livreur, ex. KY-4408} {amount : Montant payé en espèces, en francs CFA}')]
#[Description("Enregistre une recharge payée à l'agence, en attendant le back-office")]
class RechargeDriver extends Command
{
    public function handle(DriverCredit $credit): int
    {
        $driver = DriverProfile::where('code', $this->argument('code'))->first()?->user;
        $amount = filter_var($this->argument('amount'), FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);

        if ($driver === null || $amount === false) {
            $this->error($driver === null ? 'Livreur introuvable.' : 'Montant invalide.');

            return self::FAILURE;
        }

        $credit->recharge($driver, $amount);
        $this->info("Nouveau crédit de {$driver->first_name} {$driver->last_name} : {$credit->balance($driver)} F");

        return self::SUCCESS;
    }
}
