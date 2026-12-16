<?php

namespace App\Console\Commands;

use App\Enums\DocumentStatus;
use App\Exceptions\DomainException;
use App\Models\DriverProfile;
use App\Services\DocumentReview;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Storage;

#[Signature('express:review-driver {code : Code livreur, ex. KY-4408}')]
#[Description("Vérifie les documents d'un livreur, en attendant le back-office")]
class ReviewDriver extends Command
{
    public function handle(DocumentReview $review): int
    {
        $driver = DriverProfile::where('code', $this->argument('code'))->first()?->user;

        if ($driver === null) {
            $this->error('Livreur introuvable.');

            return self::FAILURE;
        }

        $this->info("{$driver->last_name} {$driver->first_name}, {$driver->phone}");

        foreach ($driver->documents()->where('status', DocumentStatus::Pending)->get() as $document) {
            $this->line(Storage::disk(config('express.documents_disk'))->path($document->path));
            $this->line('Expiration : '.($document->expires_at?->format('d/m/Y') ?? 'aucune'));
            $review->open($document);

            try {
                match ($this->choice($document->type->label(), ['Valider', 'Refuser', 'Passer'])) {
                    'Valider' => $review->approve($document),
                    'Refuser' => $review->reject($document, $this->ask('Motif du refus') ?: 'Document non conforme'),
                    default => null,
                };
            } catch (DomainException $e) {
                $this->error($e->getMessage());
            }
        }

        $this->info('Statut du compte : '.$driver->refresh()->status->value);

        return self::SUCCESS;
    }
}
