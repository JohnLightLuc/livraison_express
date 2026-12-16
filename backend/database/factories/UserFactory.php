<?php

namespace Database\Factories;

use App\Enums\AccountStatus;
use App\Enums\AccountType;
use App\Enums\BlockReason;
use App\Enums\DocumentStatus;
use App\Enums\DocumentType;
use App\Enums\Vehicle;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<User> */
class UserFactory extends Factory
{
    /** Par défaut, un client actif. */
    public function definition(): array
    {
        return [
            'account_type' => AccountType::Client,
            'phone' => '+22507'.fake()->unique()->numerify('########'),
            'last_name' => fake()->lastName(),
            'first_name' => fake()->firstName(),
            'status' => AccountStatus::Active,
        ];
    }

    public function driver(): static
    {
        return $this->state(['account_type' => AccountType::Driver])
            ->afterCreating(function (User $driver) {
                $driver->driverProfile()->create([
                    'code' => fake()->unique()->numerify('KY-####'),
                    'zone' => 'cocody',
                    'vehicle' => Vehicle::Motorcycle,
                    'submitted_at' => $driver->status === AccountStatus::Onboarding ? null : now(),
                ]);
            });
    }

    /** Compte créé mais pas encore complété. */
    public function onboarding(): static
    {
        return $this->state(['status' => AccountStatus::Onboarding, 'last_name' => null, 'first_name' => null]);
    }

    /** À appeler après driver(). */
    public function withoutProfile(): static
    {
        return $this->afterCreating(fn (User $driver) => $driver->driverProfile()->delete());
    }

    public function pendingReview(): static
    {
        return $this->state(['status' => AccountStatus::PendingReview]);
    }

    public function blocked(BlockReason $reason = BlockReason::Fraud): static
    {
        return $this->state(['status' => AccountStatus::Blocked, 'block_reason' => $reason, 'blocked_at' => now()]);
    }

    public function withDocuments(DocumentStatus $status = DocumentStatus::Pending): static
    {
        return $this->afterCreating(function (User $driver) use ($status) {
            foreach (DocumentType::cases() as $type) {
                $driver->documents()->create([
                    'type' => $type,
                    'path' => "driver-documents/{$driver->id}/{$type->value}.jpg",
                    'status' => $status,
                    'expires_at' => $type->expires() ? today()->addYear() : null,
                ]);
            }
        });
    }
}
