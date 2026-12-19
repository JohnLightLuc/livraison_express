<?php

namespace App\Console\Commands;

use App\Enums\StaffRole;
use App\Models\Staff;
use App\Services\Staff\Team;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;
use Illuminate\Support\Str;

#[Signature('express:admin {email} {last_name : Nom de famille} {first_name : Prénom}')]
#[Description("Crée un administrateur du back-office, ou lui redonne l'accès s'il existe déjà")]
class CreateAdmin extends Command
{
    public function handle(Team $team): int
    {
        $email = Str::lower(trim($this->argument('email')));

        if (filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
            $this->error('Adresse invalide.');

            return self::FAILURE;
        }

        $staff = Staff::where('email', $email)->first();
        if ($staff === null) {
            [, $password] = $team->add([
                'email' => $email,
                'last_name' => $this->argument('last_name'),
                'first_name' => $this->argument('first_name'),
                'role' => StaffRole::Admin,
            ]);
        } else {
            $staff->update(['role' => StaffRole::Admin, 'disabled_at' => null]);
            $password = $team->resetAccess(null, $staff);
        }

        $this->info("Mot de passe temporaire de {$email} : {$password}");

        return self::SUCCESS;
    }
}
