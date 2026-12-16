<?php

namespace App\Services;

use App\Enums\AccountStatus;
use App\Enums\BlockReason;
use App\Enums\DocumentStatus;
use App\Enums\DocumentType;
use App\Exceptions\DomainException;
use App\Models\DriverDocument;
use App\Models\DriverProfile;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Throwable;

class DriverOnboarding
{
    /** @param array{last_name: string, first_name: string, zone: string, vehicle: string} $data */
    public function saveProfile(User $driver, array $data): void
    {
        DB::transaction(function () use ($driver, $data) {
            $driver = $this->lock($driver);

            if ($driver->status !== AccountStatus::Onboarding) {
                throw new DomainException('profile_locked', 'Votre dossier est déjà envoyé, il ne peut plus être modifié.');
            }

            $driver->update(['last_name' => $data['last_name'], 'first_name' => $data['first_name']]);

            $profile = $driver->driverProfile ?? new DriverProfile(['code' => $this->newCode($driver)]);
            $profile->fill(['zone' => $data['zone'], 'vehicle' => $data['vehicle']]);
            $driver->driverProfile()->save($profile);
        });
    }

    public function storeDocument(User $driver, DocumentType $type, UploadedFile $file, ?string $expiresAt): DriverDocument
    {
        $disk = Storage::disk(config('express.documents_disk'));
        $path = $file->store("driver-documents/{$driver->id}", ['disk' => config('express.documents_disk')]);

        if ($path === false) {
            throw new DomainException('storage_failed', "Le document n'a pas pu être enregistré. Réessayez.", 503);
        }

        try {
            [$document, $oldPath] = DB::transaction(function () use ($driver, $type, $path, $expiresAt) {
                $driver = $this->lock($driver);
                $document = $driver->documents()->firstOrNew(['type' => $type]);
                $this->ensureReplaceable($driver, $document);
                $oldPath = $document->path;

                $document->fill([
                    'path' => $path,
                    'status' => DocumentStatus::Pending,
                    'rejection_reason' => null,
                    'expires_at' => $type->expires() ? $expiresAt : null,
                    'opened_at' => null,
                    'reviewed_at' => null,
                ])->save();

                return [$document, $oldPath];
            });
        } catch (Throwable $e) {
            $disk->delete($path);

            throw $e;
        }

        if ($oldPath !== null) {
            $disk->delete($oldPath);
        }

        return $document;
    }

    public function submit(User $driver): void
    {
        DB::transaction(function () use ($driver) {
            $driver = $this->lock($driver);

            if ($driver->status !== AccountStatus::Onboarding) {
                throw new DomainException('already_submitted', 'Votre dossier est déjà envoyé.');
            }

            $sent = $driver->documents->reject->isExpired()->pluck('type');
            $missing = collect(DocumentType::cases())
                ->reject(fn (DocumentType $type) => $sent->contains($type))
                ->map->value
                ->when($driver->driverProfile === null, fn ($items) => $items->prepend('profile'))
                ->values()->all();

            if ($missing !== []) {
                throw new DomainException('incomplete_application', 'Votre dossier est incomplet.', 422, ['missing' => $missing]);
            }

            $driver->driverProfile->update(['submitted_at' => now()]);
            $driver->update(['status' => AccountStatus::PendingReview]);
        });
    }

    private function ensureReplaceable(User $driver, DriverDocument $document): void
    {
        if ($driver->isBlocked() && $driver->block_reason !== BlockReason::DocumentsExpired) {
            throw new DomainException('account_blocked', 'Votre compte est bloqué.', 403);
        }

        $replaceable = $driver->status === AccountStatus::Onboarding
            || ! $document->exists
            || $document->status === DocumentStatus::Rejected
            || $document->isExpired();

        if (! $replaceable) {
            throw new DomainException('document_locked', 'Ce document est en cours de vérification ou déjà validé.');
        }
    }

    /** Code donné à l'agence pour une recharge : initiales et 4 chiffres (ex. KY-4408). */
    private function newCode(User $driver): string
    {
        $initials = collect([$driver->last_name, $driver->first_name])
            ->map(fn (string $name) => Str::upper(Str::substr(preg_replace('/[^A-Za-z]/', '', Str::ascii($name)), 0, 1)) ?: 'X')
            ->implode('');

        do {
            $code = sprintf('%s-%04d', $initials, random_int(0, 9999));
        } while (DriverProfile::where('code', $code)->exists());

        return $code;
    }

    private function lock(User $driver): User
    {
        return User::whereKey($driver->id)->lockForUpdate()->sole();
    }
}
