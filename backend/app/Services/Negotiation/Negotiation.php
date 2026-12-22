<?php

namespace App\Services\Negotiation;

use App\Enums\AccountStatus;
use App\Enums\CancelledBy;
use App\Enums\DeliveryStatus;
use App\Enums\OfferStatus;
use App\Events\DeliveryUpdated;
use App\Exceptions\DomainException;
use App\Jobs\BroadcastDelivery;
use App\Jobs\ExpireDelivery;
use App\Models\Delivery;
use App\Models\Offer;
use App\Models\Quote;
use App\Models\User;
use App\Services\Routing\EstimatedRouteProvider;
use App\Services\Settings;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * Négociation du prix (docs/REGLES.md, section 5).
 *
 * Chaque action verrouille d'abord la course, puis le livreur : deux actions simultanées passent l'une après l'autre.
 */
class Negotiation
{
    public function __construct(
        private Settings $settings,
        private Matching $matching,
        private EstimatedRouteProvider $estimate,
    ) {}

    /** @param array<string, mixed> $details Adresses, destinataire et note */
    public function request(User $client, Quote $quote, string $mode, int $price, array $details): Delivery
    {
        return DB::transaction(function () use ($client, $quote, $mode, $price, $details) {
            $quote = Quote::whereKey($quote->id)->lockForUpdate()->sole();

            if ($quote->expires_at->lte(now())) {
                throw new DomainException('quote_expired', 'Ce prix a expiré. Demandez-en un nouveau.');
            }

            $option = collect($quote->modes)->firstWhere('key', $mode)
                ?? throw new DomainException('mode_unavailable', "Ce mode n'est pas disponible pour ce trajet.", 422);
            $this->ensureValidPrice($price, $option['min'], $option['max'], $quote->price_step);

            $previous = Delivery::where('quote_id', $quote->id)->where('status', '<>', DeliveryStatus::Cancelled)->first();
            if ($previous !== null) {
                $this->expire($previous);
                if ($previous->refresh()->status !== DeliveryStatus::Cancelled) {
                    throw new DomainException('already_requested', 'Une demande est déjà en cours pour ce trajet.');
                }
            }

            $this->ensureCanOrder($client);

            $respondUntil = now()->addSeconds($this->settings->get('offer_duration_s'));
            $delivery = new Delivery([
                ...$quote->only([
                    'vehicle', 'pickup_lat', 'pickup_lng', 'dropoff_lat', 'dropoff_lng', 'distance_m', 'duration_s', 'price_step',
                ]),
                ...$details,
                'client_id' => $client->id,
                'quote_id' => $quote->id,
                'mode' => $option['key'],
                'mode_label' => $option['label'],
                'mode_minutes' => $option['minutes'],
                'recommended_price' => $option['price'],
                'min_price' => $option['min'],
                'max_price' => $option['max'],
                'proposed_price' => $price,
                'respond_until' => $respondUntil,
                'expires_at' => $respondUntil,
            ]);
            $delivery->moveTo(DeliveryStatus::Requested, $client);

            BroadcastDelivery::dispatch($delivery->id, 0)->afterCommit();
            ExpireDelivery::dispatch($delivery->id)->delay($respondUntil)->afterCommit();

            return $delivery;
        });
    }

    public function offer(User $driver, Delivery $delivery, int $price): Offer
    {
        return DB::transaction(function () use ($driver, $delivery, $price) {
            $delivery = $this->lock($delivery);

            if (! $delivery->acceptsOffers()) {
                throw $this->closed();
            }
            User::whereKey($driver->id)->lockForUpdate()->sole();
            if (! $this->matching->isAvailable($driver)) {
                throw new DomainException('driver_unavailable', 'Vous devez être en ligne, avec un crédit suffisant et sans course en cours.');
            }
            $this->ensureValidPrice($price, $delivery->min_price, $delivery->max_price, $delivery->price_step);

            $mine = $delivery->offers()->where('driver_id', $driver->id);
            $current = (clone $mine)->where('status', OfferStatus::Pending)->first();
            if ($current?->price === $price) {
                return $current; // Nouvel envoi de la même réponse, par exemple après une coupure réseau
            }

            $isCounter = $price !== $delivery->proposed_price;
            if ($isCounter && $this->countersLeft($delivery, $driver) === 0) {
                throw new DomainException('no_counters_left', 'Vous avez utilisé toutes vos contre-offres. Vous pouvez encore accepter le prix du client.');
            }

            $current?->update(['status' => OfferStatus::Replaced]);
            $route = $this->estimate->route($driver->driverProfile()->sole()->position(), $delivery->pickup());
            $offer = $delivery->offers()->create([
                'driver_id' => $driver->id,
                'price' => $price,
                'is_counter' => $isCounter,
                'status' => OfferStatus::Pending,
                'pickup_distance_m' => $route->distanceMeters,
                'pickup_eta_s' => $route->durationSeconds,
            ]);

            if ($delivery->status === DeliveryStatus::Requested) {
                // Le client garde un délai pour choisir, même si la réponse arrive à la dernière seconde.
                $delivery->moveTo(DeliveryStatus::Negotiating, $driver, [
                    'expires_at' => $delivery->respond_until->addSeconds($this->settings->get('choice_duration_s')),
                ]);
            }
            DeliveryUpdated::dispatch($delivery->id, $delivery->status, [$delivery->client_id]);

            return $offer;
        });
    }

    public function choose(User $client, Delivery $delivery, Offer $offer): Delivery
    {
        return DB::transaction(function () use ($client, $delivery, $offer) {
            $delivery = $this->lock($delivery);

            if (! $delivery->acceptsChoice()) {
                throw $this->closed();
            }

            $driver = User::whereKey($offer->driver_id)->lockForUpdate()->sole();
            $offer->refresh();
            $isFree = $driver->status === AccountStatus::Active
                && $driver->ongoingDelivery() === null;

            if ($offer->status !== OfferStatus::Pending || ! $isFree) {
                throw new DomainException('offer_unavailable', "Cette offre n'est plus disponible.");
            }

            $offer->update(['status' => OfferStatus::Accepted]);
            $this->closeOffers($delivery, OfferStatus::Rejected);
            $delivery->moveTo(DeliveryStatus::Accepted, $client, [
                'driver_id' => $driver->id,
                'final_price' => $offer->price,
                'accepted_at' => now(),
                // Figés maintenant : un changement de réglage ne touche pas les courses en cours.
                'fee_amount' => (int) round($offer->price * $this->settings->get('fee_pct') / 100),
                'delivery_code' => $this->settings->get('proof_code') ? sprintf('%04d', random_int(0, 9999)) : null,
                'tracking_token' => Str::random(32),
            ]);
            $this->withdrawOtherOffers($driver);
            $this->notify($delivery);

            return $delivery;
        });
    }

    public function cancel(Delivery $delivery, CancelledBy $by, User $user, ?string $reason): Delivery
    {
        return DB::transaction(function () use ($delivery, $by, $user, $reason) {
            $delivery = $this->lock($delivery);

            if ($delivery->status === DeliveryStatus::Cancelled) {
                throw new DomainException('already_cancelled', 'Cette course est déjà annulée.');
            }
            if (! $delivery->status->isOpen() && ! $delivery->status->isOngoing()) {
                throw new DomainException('already_delivered', 'Cette course est déjà livrée. Signalez un problème si besoin.');
            }
            // Le livreur a pu être choisi pendant que le client annulait sans motif.
            if ($delivery->status->isOngoing() && $reason === null) {
                throw new DomainException('reason_required', 'Un motif est obligatoire pour annuler une course acceptée.', 422);
            }

            $this->close($delivery, $by, $user, $reason);

            return $delivery;
        });
    }

    /** Ferme une demande dont le délai est passé. Sans effet sinon. */
    public function expire(Delivery $delivery): void
    {
        DB::transaction(function () use ($delivery) {
            $delivery = $this->lock($delivery);

            if ($delivery->status->isOpen() && ! $delivery->acceptsChoice()) {
                $this->close($delivery, CancelledBy::Expiration, null, null);
            }
        });
    }

    /** Nombre de commandes que le client peut encore passer en même temps. */
    public function ordersLeft(User $client): int
    {
        $active = Delivery::where('client_id', $client->id)->inState('ongoing')->count();

        return max(0, $this->settings->get('max_active_orders') - $active);
    }

    /** Le verrou sur le client empêche deux commandes simultanées de passer toutes les deux. */
    private function ensureCanOrder(User $client): void
    {
        User::whereKey($client->id)->lockForUpdate()->sole();
        if ($this->ordersLeft($client) === 0) {
            throw new DomainException('too_many_active_orders', 'Vous avez déjà une course en cours. Terminez-la avant d\'en commander une autre.');
        }
    }

    public function countersLeft(Delivery $delivery, User $driver): int
    {
        $used = $delivery->offers()->where('driver_id', $driver->id)->where('is_counter', true)->count();

        return max(0, $this->settings->get('max_counters') - $used);
    }

    private function close(Delivery $delivery, CancelledBy $by, ?User $user, ?string $reason): void
    {
        $this->closeOffers($delivery, OfferStatus::Expired);
        $delivery->moveTo(DeliveryStatus::Cancelled, $user, [
            'cancelled_at' => now(),
            'cancelled_by' => $by,
            'cancel_reason' => $reason,
        ]);
        $this->notify($delivery);
    }

    private function closeOffers(Delivery $delivery, OfferStatus $status): void
    {
        $delivery->offers()->where('status', OfferStatus::Pending)->update(['status' => $status]);
    }

    private function withdrawOtherOffers(User $driver): void
    {
        $offers = Offer::with('delivery')->where('driver_id', $driver->id)->where('status', OfferStatus::Pending)->get();

        foreach ($offers as $offer) {
            $offer->update(['status' => OfferStatus::Withdrawn]);
            DeliveryUpdated::dispatch($offer->delivery_id, $offer->delivery->status, [$offer->delivery->client_id]);
        }
    }

    /** Prévient le client et tous les livreurs qui ont reçu la demande, pour la retirer de leur écran. */
    private function notify(Delivery $delivery): void
    {
        DeliveryUpdated::dispatch($delivery->id, $delivery->status, [
            $delivery->client_id,
            ...$delivery->broadcasts()->pluck('driver_id'),
        ]);
    }

    private function ensureValidPrice(int $price, int $min, int $max, int $step): void
    {
        if ($price < $min || $price > $max || $price % max(1, $step) !== 0) {
            throw new DomainException('invalid_price', "Le prix doit être compris entre {$min} F et {$max} F, par pas de {$step} F.", 422, [
                'min' => $min,
                'max' => $max,
                'step' => $step,
            ]);
        }
    }

    private function closed(): DomainException
    {
        return new DomainException('request_closed', "Cette demande n'est plus ouverte.");
    }

    private function lock(Delivery $delivery): Delivery
    {
        return Delivery::whereKey($delivery->id)->lockForUpdate()->sole();
    }
}
