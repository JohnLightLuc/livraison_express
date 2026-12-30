<?php

namespace App\Services;

use App\Enums\AccountStatus;
use App\Enums\BlockReason;
use App\Enums\DocumentStatus;
use App\Exceptions\DomainException;
use App\Jobs\SendSms;
use App\Models\AuditLog;
use App\Models\DriverDocument;
use App\Models\User;
use App\Services\Push\AccountNotifier;
use Closure;
use Illuminate\Support\Facades\DB;

class DocumentReview
{
    /** Note que le document a été ouvert : condition obligatoire avant sa validation. */
    public function open(DriverDocument $document): void
    {
        if ($document->opened_at === null) {
            $document->update(['opened_at' => now()]);
            AuditLog::record('document.opened', $document, ['type' => $document->type->value]);
        }
    }

    public function approve(DriverDocument $document): void
    {
        $this->review($document, function (DriverDocument $document, User $driver) {
            if ($document->isExpired()) {
                throw new DomainException('document_expired', 'Ce document est expiré.');
            }

            $document->update(['status' => DocumentStatus::Approved, 'rejection_reason' => null, 'reviewed_at' => now()]);
            AuditLog::record('document.approved', $document, ['type' => $document->type->value]);
            // Pendant la première validation, seule l'activation du compte est annoncée.
            if (! $this->activateIfReady($driver) && $driver->status !== AccountStatus::PendingReview) {
                app(AccountNotifier::class)->documentApproved($document);
            }
        });
    }

    public function reject(DriverDocument $document, string $reason): void
    {
        $this->review($document, function (DriverDocument $document) use ($reason) {
            $document->update(['status' => DocumentStatus::Rejected, 'rejection_reason' => $reason, 'reviewed_at' => now()]);
            AuditLog::record('document.rejected', $document, ['type' => $document->type->value, 'reason' => $reason]);
            app(AccountNotifier::class)->documentRejected($document, $reason);
        });
    }

    /** @param Closure(DriverDocument, User): void $decision */
    private function review(DriverDocument $document, Closure $decision): void
    {
        DB::transaction(function () use ($document, $decision) {
            $driver = User::whereKey($document->user_id)->lockForUpdate()->sole();
            $document->refresh();

            if ($driver->driverProfile?->submitted_at === null) {
                throw new DomainException('not_submitted', "Le livreur n'a pas encore envoyé son dossier.");
            }
            if ($document->status !== DocumentStatus::Pending) {
                throw new DomainException('already_reviewed', 'Ce document a déjà été traité.');
            }
            if ($document->opened_at === null) {
                throw new DomainException('document_not_opened', 'Ouvrez le document avant de le traiter.');
            }

            $decision($document, $driver);
        });
    }

    /** Vrai si le compte vient d'être activé. */
    private function activateIfReady(User $driver): bool
    {
        $waiting = $driver->status === AccountStatus::PendingReview
            || ($driver->isBlocked() && $driver->block_reason === BlockReason::DocumentsExpired);

        if (! $waiting || ! DriverDocument::allValidFor($driver)) {
            return false;
        }

        $driver->update([
            'status' => AccountStatus::Active,
            'block_reason' => null,
            'block_note' => null,
            'blocked_at' => null,
        ]);
        AuditLog::record('account.activated', $driver);

        SendSms::dispatch($driver->phone, 'Express : vos documents sont validés, votre compte livreur est actif.')->afterCommit();
        app(AccountNotifier::class)->activated($driver);

        return true;
    }
}
