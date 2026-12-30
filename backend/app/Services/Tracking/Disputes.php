<?php

namespace App\Services\Tracking;

use App\Enums\DeliveryStatus;
use App\Enums\DisputeCategory;
use App\Enums\DisputeParty;
use App\Events\DeliveryUpdated;
use App\Exceptions\DomainException;
use App\Models\AuditLog;
use App\Models\Delivery;
use App\Models\Dispute;
use App\Models\User;
use App\Services\Settings;
use Illuminate\Support\Facades\DB;

class Disputes
{
    public function __construct(private Settings $settings) {}

    /** @param User|null $user Auteur, null pour le destinataire qui n'a pas de compte */
    public function open(Delivery $delivery, DisputeParty $party, ?User $user, DisputeCategory $category, ?string $description): Delivery
    {
        return DB::transaction(function () use ($delivery, $party, $user, $category, $description) {
            $delivery = Delivery::whereKey($delivery->id)->lockForUpdate()->sole();

            if ($delivery->status !== DeliveryStatus::Delivered
                || $delivery->delivered_at->lt(now()->subHours($this->settings->get('dispute_window_h')))) {
                throw new DomainException('dispute_unavailable', 'Un problème ne peut plus, ou pas encore, être signalé sur cette course.');
            }

            $delivery->disputes()->create([
                'opened_by' => $party,
                'user_id' => $user?->id,
                'category' => $category,
                'description' => $description,
            ]);
            $delivery->moveTo(DeliveryStatus::Disputed, $user);
            $this->notify($delivery);

            return $delivery;
        });
    }

    public function resolve(Dispute $dispute, string $resolution): void
    {
        DB::transaction(function () use ($dispute, $resolution) {
            $delivery = Delivery::whereKey($dispute->delivery_id)->lockForUpdate()->sole();

            if ($dispute->refresh()->resolved_at !== null) {
                throw new DomainException('already_resolved', 'Ce litige est déjà résolu.');
            }

            $dispute->update(['resolution' => $resolution, 'resolved_at' => now()]);
            $delivery->moveTo(DeliveryStatus::Delivered, null);
            AuditLog::record('dispute.resolved', $dispute, ['resolution' => $resolution]);
            $this->notify($delivery, DeliveryUpdated::DISPUTE_RESOLVED);
        });
    }

    private function notify(Delivery $delivery, ?string $context = null): void
    {
        DeliveryUpdated::dispatch($delivery->id, $delivery->status, [$delivery->client_id, $delivery->driver_id], $context);
    }
}
