<?php

namespace App\Services\Push;

use App\Enums\CancelledBy;
use App\Enums\DeliveryStatus;
use App\Enums\DisputeParty;
use App\Enums\OfferStatus;
use App\Events\DeliveryRequested;
use App\Events\DeliveryUpdated;
use App\Jobs\SendPush;
use App\Models\Delivery;

/**
 * Traduit les événements d'une course en notifications.
 *
 * Seule l'autre partie est prévenue : celui qui agit voit déjà le résultat à l'écran.
 */
class DeliveryNotifier
{
    /** Une offre plus ancienne n'est pas nouvelle : c'est un retrait ou une mise à jour. */
    private const FRESH_OFFER_S = 15;

    public function requested(DeliveryRequested $event): void
    {
        $delivery = Delivery::find($event->deliveryId);
        if ($delivery === null) {
            return;
        }

        SendPush::dispatch($event->driverId, new PushMessage(
            title: 'Nouvelle course · '.$this->money($delivery->proposed_price),
            body: "{$delivery->pickup_address} → {$delivery->dropoff_address}",
            data: $this->data('delivery.requested', $delivery),
            channel: PushMessage::CHANNEL_REQUESTS,
        ));
    }

    public function updated(DeliveryUpdated $event): void
    {
        $delivery = Delivery::with('driver')->find($event->deliveryId);
        if ($delivery === null) {
            return;
        }

        foreach ($event->userIds as $userId) {
            $message = match (true) {
                $event->context === DeliveryUpdated::DISPUTE_RESOLVED => new PushMessage(
                    'Litige résolu',
                    'L\'équipe Express a traité le problème signalé sur votre course.',
                    $this->data('delivery.updated', $delivery),
                ),
                $userId === $delivery->client_id => $this->forClient($delivery, $event->status),
                default => $this->forDriver($delivery, $event->status, $userId),
            };
            if ($message !== null) {
                SendPush::dispatch($userId, $message);
            }
        }
    }

    private function forClient(Delivery $delivery, DeliveryStatus $status): ?PushMessage
    {
        $driver = $delivery->driver?->first_name ?? 'Votre livreur';
        [$title, $body] = match ($status) {
            DeliveryStatus::Negotiating => $this->newOffer($delivery),
            DeliveryStatus::ToPickup => ['Votre livreur arrive', "{$driver} est en route vers le point de retrait."],
            DeliveryStatus::PickedUp => ['Colis récupéré', "{$driver} a récupéré le colis."],
            DeliveryStatus::Delivering => ['Livraison en cours', "{$driver} est en route vers le destinataire."],
            DeliveryStatus::Delivered => ['Colis livré', 'Votre colis a été remis. Merci d\'avoir choisi Express.'],
            DeliveryStatus::Disputed => $this->disputeOpenedBy($delivery) === DisputeParty::Client
                ? [null, null]
                : ['Problème signalé', 'Un problème a été signalé sur votre course. L\'équipe Express s\'en occupe et peut vous contacter.'],
            DeliveryStatus::Cancelled => match ($delivery->cancelled_by) {
                CancelledBy::Driver => ['Course annulée', "{$driver} a annulé la course."],
                CancelledBy::Expiration => ['Aucun livreur trouvé', 'Votre demande a expiré. Réessayez, ou proposez un prix plus élevé.'],
                default => [null, null],
            },
            default => [null, null],
        };

        return $title === null ? null : new PushMessage($title, $body, $this->data('delivery.updated', $delivery));
    }

    /**
     * Toutes les personnes qui ont reçu la demande sont prévenues en temps réel pour la retirer
     * de leur écran ; la notification, elle, ne va qu'à ceux que la décision concerne.
     */
    private function forDriver(Delivery $delivery, DeliveryStatus $status, int $userId): ?PushMessage
    {
        $assigned = $userId === $delivery->driver_id;
        $offered = $assigned || $delivery->offers()->where('driver_id', $userId)->exists();
        [$title, $body] = match ($status) {
            DeliveryStatus::Accepted => match (true) {
                $assigned => ['Le client vous a choisi', 'Course à '.$this->money($delivery->final_price).' : rendez-vous au point de retrait.'],
                $offered => ['Course attribuée', 'Le client a choisi un autre livreur. D\'autres demandes arrivent.'],
                default => [null, null],
            },
            DeliveryStatus::Cancelled => $delivery->cancelled_by === CancelledBy::Client && $offered
                ? ['Course annulée', 'Le client a annulé la course.']
                : [null, null],
            DeliveryStatus::Disputed => $assigned && $this->disputeOpenedBy($delivery) !== DisputeParty::Driver
                ? ['Problème signalé', 'Un problème a été signalé sur votre course. L\'équipe Express s\'en occupe et peut vous contacter.']
                : [null, null],
            default => [null, null],
        };

        return $title === null ? null : new PushMessage($title, $body, $this->data('delivery.updated', $delivery));
    }

    private function disputeOpenedBy(Delivery $delivery): ?DisputeParty
    {
        return $delivery->disputes()->latest('id')->first()?->opened_by;
    }

    /** @return array{0: ?string, 1: ?string} */
    private function newOffer(Delivery $delivery): array
    {
        $offer = $delivery->offers()->where('status', OfferStatus::Pending)
            ->where('updated_at', '>=', now()->subSeconds(self::FRESH_OFFER_S))
            ->latest('updated_at')->first();

        return $offer === null
            ? [null, null]
            : ['Nouvelle offre', 'Un livreur propose '.$this->money($offer->price).'. Ouvrez Express pour choisir.'];
    }

    /** @return array<string, string> */
    private function data(string $type, Delivery $delivery): array
    {
        return ['type' => $type, 'delivery_id' => (string) $delivery->id, 'status' => $delivery->status->value];
    }

    private function money(?int $amount): string
    {
        return number_format((int) $amount, 0, ',', "\u{202F}").' F';
    }
}
