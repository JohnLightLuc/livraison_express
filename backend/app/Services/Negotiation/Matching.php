<?php

namespace App\Services\Negotiation;

use App\Enums\AccountStatus;
use App\Enums\AccountType;
use App\Enums\DeliveryStatus;
use App\Events\DeliveryRequested;
use App\Jobs\BroadcastDelivery;
use App\Models\CreditTransaction;
use App\Models\Delivery;
use App\Models\User;
use App\Services\Settings;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/** Choisit les livreurs qui reçoivent une demande (docs/REGLES.md, section 6). */
class Matching
{
    /** Une demande urgente part d'un coup, avec cette limite de sécurité. */
    private const URGENT_WAVE_SIZE = 50;

    public function __construct(private Settings $settings) {}

    /** Envoie la demande à une vague de livreurs, puis programme la suivante. */
    public function broadcast(Delivery $delivery, int $wave): void
    {
        $drivers = DB::transaction(function () use ($delivery, $wave) {
            $delivery = Delivery::whereKey($delivery->id)->lockForUpdate()->sole();

            if (! $delivery->acceptsOffers()) {
                return null;
            }

            // Tant qu'une réponse attend le client, on ne sollicite pas d'autres livreurs.
            // Les vagues continuent pour reprendre si cette réponse est retirée.
            if ($delivery->pendingOffers()->exists()) {
                return collect();
            }

            $drivers = $this->nextDrivers($delivery, $wave);
            foreach ($drivers as $driver) {
                $delivery->broadcasts()->create(['driver_id' => $driver->id, 'wave' => $wave]);
            }

            return $drivers;
        });

        if ($drivers === null) {
            return;
        }

        foreach ($drivers as $driver) {
            DeliveryRequested::dispatch($delivery->id, $driver->id);
        }

        $interval = max(1, $this->settings->get('wave_interval_s'));
        if (($wave + 1) * $interval < $this->settings->get('offer_duration_s')) {
            BroadcastDelivery::dispatch($delivery->id, $wave + 1)->delay($interval);
        }
    }

    /** Le livreur peut répondre à une demande ou en recevoir. */
    public function isAvailable(User $driver): bool
    {
        return $this->availableDrivers()->whereKey($driver->id)->exists();
    }

    /** @return Collection<int, User> */
    private function nextDrivers(Delivery $delivery, int $wave): Collection
    {
        $radius = 1000 * min(
            max($this->settings->get('radius_km'), $this->settings->get('radius_max_km')),
            $this->settings->get('radius_km') + $wave * $this->settings->get('radius_step_km'),
        );
        $pickup = $delivery->pickup();
        $margin = $radius / 110_000; // Degrés : premier tri grossier en SQL, distance exacte ensuite

        return $this->availableDrivers()
            ->with('driverProfile')
            ->whereHas('driverProfile', fn (Builder $profile) => $profile
                ->where('vehicle', $delivery->vehicle)
                ->when($delivery->needs_insulated_bag, fn (Builder $profile) => $profile->where('has_insulated_bag', true))
                ->whereBetween('lat', [$pickup->lat - $margin, $pickup->lat + $margin])
                ->whereBetween('lng', [$pickup->lng - $margin * 1.1, $pickup->lng + $margin * 1.1]))
            ->whereNotIn('id', $delivery->broadcasts()->select('driver_id'))
            ->get()
            ->map(fn (User $driver) => [$driver, $driver->driverProfile->position()->distanceTo($pickup)])
            ->filter(fn (array $item) => $item[1] <= $radius)
            ->sortBy(fn (array $item) => $item[1])
            ->take($delivery->mode === 'urgent' ? self::URGENT_WAVE_SIZE : $this->settings->get('wave_size'))
            ->map(fn (array $item) => $item[0])
            ->values();
    }

    /** @return Builder<User> */
    private function availableDrivers(): Builder
    {
        $credit = CreditTransaction::selectRaw('coalesce(sum(amount), 0)')->whereColumn('driver_id', 'users.id');

        return User::where('account_type', AccountType::Driver)
            ->where('status', AccountStatus::Active)
            ->whereHas('driverProfile', fn (Builder $profile) => $profile
                ->where('is_online', true)
                ->where('located_at', '>', now()->subSeconds($this->settings->get('location_ttl_s'))))
            ->where($credit, '>=', $this->settings->get('min_credit'))
            // Une course à la fois, tant que les courses groupées (section 7) ne sont pas construites.
            ->whereDoesntHave('drivenDeliveries', fn (Builder $delivery) => $delivery->whereIn('status', DeliveryStatus::ONGOING));
    }
}
