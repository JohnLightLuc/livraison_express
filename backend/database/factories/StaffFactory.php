<?php

namespace Database\Factories;

use App\Enums\StaffRole;
use App\Models\Staff;
use App\Support\Totp;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<Staff> */
class StaffFactory extends Factory
{
    /** Par défaut, un administrateur avec la double authentification et le mot de passe « password ». */
    public function definition(): array
    {
        return [
            'email' => fake()->unique()->userName().'@express.ci',
            'last_name' => fake()->lastName(),
            'first_name' => fake()->firstName(),
            'role' => StaffRole::Admin,
            'password' => 'password',
            'must_change_password' => false,
            'two_factor_secret' => Totp::newSecret(),
        ];
    }

    public function role(StaffRole $role): static
    {
        return $this->state(['role' => $role]);
    }

    public function withoutTwoFactor(): static
    {
        return $this->state(['two_factor_secret' => null]);
    }

    public function disabled(): static
    {
        return $this->state(['disabled_at' => now()]);
    }
}
