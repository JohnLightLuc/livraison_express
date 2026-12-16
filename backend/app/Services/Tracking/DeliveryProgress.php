<?php

namespace App\Services\Tracking;

use App\Enums\DeliveryStatus;
use App\Events\DeliveryUpdated;
use App\Exceptions\DomainException;
use App\Jobs\SendSms;
use App\Models\Delivery;
use App\Models\User;
use App\Services\DriverCredit;
use App\Services\PrivateFiles;
use App\Services\Settings;
use App\Support\Coordinates;
use Closure;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\RateLimiter;

/**
 * Étapes d'une course après l'accord (docs/REGLES.md, sections 9 et 10).
 *
 * Répéter une étape déjà faite ne change rien : l'application peut renvoyer une requête après une coupure réseau.
 */
class DeliveryProgress
{
    private const CODE_ATTEMPTS = 5;

    private const CODE_LOCK_SECONDS = 600;

    public function __construct(
        private Settings $settings,
        private DriverCredit $credit,
        private PrivateFiles $files,
    ) {}

    public function start(User $driver, Delivery $delivery): Delivery
    {
        return $this->advance($driver, $delivery, DeliveryStatus::Accepted, DeliveryStatus::ToPickup);
    }

    public function pickUp(User $driver, Delivery $delivery, ?UploadedFile $photo): Delivery
    {
        return $this->withPhoto($delivery, $photo, DeliveryStatus::PickedUp, fn (?string $path) => $this->advance(
            $driver, $delivery, DeliveryStatus::ToPickup, DeliveryStatus::PickedUp, ['pickup_photo_path' => $path],
        ));
    }

    public function depart(User $driver, Delivery $delivery): Delivery
    {
        return $this->advance($driver, $delivery, DeliveryStatus::PickedUp, DeliveryStatus::Delivering, then: function (Delivery $delivery) {
            $code = $delivery->delivery_code === null ? '' : " Code à donner au livreur : {$delivery->delivery_code}.";
            $this->tellRecipient($delivery, "Express : votre colis est en route.{$code} Suivi : ");
        });
    }

    public function deliver(User $driver, Delivery $delivery, Coordinates $position, ?UploadedFile $photo, ?string $code): Delivery
    {
        // Les contrôles passent avant l'enregistrement de la photo. advance() revérifie l'étape sous verrou.
        if ($delivery->status === DeliveryStatus::Delivering) {
            $this->ensureNearDestination($delivery, $position);
            $this->ensureValidCode($delivery, $code);
        }

        return $this->withPhoto($delivery, $photo, DeliveryStatus::Delivered, fn (?string $path) => $this->advance(
            $driver,
            $delivery,
            DeliveryStatus::Delivering,
            DeliveryStatus::Delivered,
            ['delivery_photo_path' => $path, 'delivered_at' => now()],
            function (Delivery $delivery) {
                $this->credit->chargeFee($delivery);
                $this->tellRecipient($delivery, 'Express : votre colis est livré. Confirmez ou signalez un problème : ');
            },
        ));
    }

    /**
     * @param  array<string, mixed>  $attributes
     * @param  (Closure(Delivery): void)|null  $then
     */
    private function advance(
        User $driver,
        Delivery $delivery,
        DeliveryStatus $from,
        DeliveryStatus $to,
        array $attributes = [],
        ?Closure $then = null,
    ): Delivery {
        return DB::transaction(function () use ($driver, $delivery, $from, $to, $attributes, $then) {
            $delivery = Delivery::whereKey($delivery->id)->lockForUpdate()->sole();

            if ($delivery->status !== $from) {
                throw new DomainException('invalid_step', "Cette étape n'est pas possible : la course est « {$delivery->status->label()} ».", 409, [
                    'status' => $delivery->status->value,
                ]);
            }

            $delivery->moveTo($to, $driver, $attributes);
            if ($then !== null) {
                $then($delivery);
            }
            DeliveryUpdated::dispatch($delivery->id, $to, [$delivery->client_id, $driver->id]);

            return $delivery;
        });
    }

    /** @param Closure(?string): Delivery $save */
    private function withPhoto(Delivery $delivery, ?UploadedFile $photo, DeliveryStatus $target, Closure $save): Delivery
    {
        if ($delivery->status === $target) {
            return $delivery;
        }

        return $photo === null ? $save(null) : $this->files->store($photo, "deliveries/{$delivery->id}", $save);
    }

    private function ensureNearDestination(Delivery $delivery, Coordinates $position): void
    {
        $distance = (int) round($position->distanceTo($delivery->dropoff()));
        $maximum = $this->settings->get('geofence_m');

        if ($distance > $maximum) {
            throw new DomainException('too_far', "Vous êtes à {$distance} m de la destination. Approchez-vous à moins de {$maximum} m.", 422, [
                'distance_m' => $distance,
                'maximum_m' => $maximum,
            ]);
        }
    }

    private function ensureValidCode(Delivery $delivery, ?string $code): void
    {
        if ($delivery->delivery_code === null) {
            return;
        }

        $key = "delivery-code:{$delivery->id}";
        if (RateLimiter::tooManyAttempts($key, self::CODE_ATTEMPTS)) {
            throw new DomainException('code_locked', 'Trop de codes incorrects. Réessayez plus tard.', 429, [
                'retry_after' => RateLimiter::availableIn($key),
            ]);
        }

        // La tentative est comptée avant la comparaison, pour bloquer aussi les essais simultanés.
        RateLimiter::hit($key, self::CODE_LOCK_SECONDS);
        if ($code === null || ! hash_equals($delivery->delivery_code, $code)) {
            throw new DomainException('wrong_code', 'Code de remise incorrect.', 422);
        }
    }

    private function tellRecipient(Delivery $delivery, string $message): void
    {
        SendSms::dispatch($delivery->recipient_phone, $message.route('tracking', $delivery->tracking_token))->afterCommit();
    }
}
