<?php

namespace Tests\Feature\Driver;

use App\Enums\AccountStatus;
use App\Enums\BlockReason;
use App\Enums\DocumentStatus;
use App\Exceptions\DomainException;
use App\Models\AuditLog;
use App\Models\User;
use App\Services\DocumentReview;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DocumentReviewTest extends TestCase
{
    use RefreshDatabase;

    private function review(): DocumentReview
    {
        return app(DocumentReview::class);
    }

    private function approveAll(User $driver): void
    {
        foreach ($driver->documents()->where('status', 'pending')->get() as $document) {
            $this->review()->open($document);
            $this->review()->approve($document);
        }
    }

    public function test_a_document_must_be_opened_before_approval(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();

        $this->expectException(DomainException::class);
        $this->review()->approve($driver->documents()->first());
    }

    public function test_approving_every_document_activates_the_driver_and_sends_an_sms(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();

        $this->approveAll($driver);

        $this->assertSame(AccountStatus::Active, $driver->refresh()->status);
        $this->assertCount(1, $this->sms->sent);
        $this->assertSame($driver->phone, $this->sms->sent[0]['phone']);
        $this->assertSame(5, AuditLog::where('action', 'document.approved')->count());
        $this->assertSame(1, AuditLog::where('action', 'account.activated')->count());
    }

    public function test_the_driver_waits_while_a_document_is_not_approved(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $document = $driver->documents()->first();
        $this->review()->open($document);
        $this->review()->reject($document, 'Photo floue');

        $this->approveAll($driver);

        $this->assertSame(AccountStatus::PendingReview, $driver->refresh()->status);
        $this->assertSame('Photo floue', $document->refresh()->rejection_reason);
        $this->assertSame(1, AuditLog::where('action', 'document.rejected')->count());
    }

    public function test_documents_of_an_unsubmitted_file_cannot_be_reviewed(): void
    {
        $driver = User::factory()->driver()->onboarding()->withDocuments()->create();
        $document = $driver->documents()->first();
        $this->review()->open($document);

        $this->expectException(DomainException::class);
        $this->review()->approve($document);
    }

    public function test_an_expired_document_cannot_be_approved(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $document = $driver->documents()->where('type', 'insurance')->sole();
        $document->update(['expires_at' => now()->subDay()]);
        $this->review()->open($document);

        $this->expectException(DomainException::class);
        $this->review()->approve($document);
    }

    public function test_renewing_an_expired_document_unblocks_the_driver(): void
    {
        $driver = User::factory()->driver()->withDocuments(DocumentStatus::Approved)
            ->blocked(BlockReason::DocumentsExpired)->create();
        $driver->documents()->where('type', 'insurance')->sole()->update(['status' => DocumentStatus::Pending]);

        $this->approveAll($driver);

        $this->assertSame(AccountStatus::Active, $driver->refresh()->status);
        $this->assertNull($driver->block_reason);
    }

    public function test_approval_never_lifts_a_fraud_block(): void
    {
        $driver = User::factory()->driver()->withDocuments()->blocked(BlockReason::Fraud)->create();

        $this->approveAll($driver);

        $this->assertSame(AccountStatus::Blocked, $driver->refresh()->status);
    }

    public function test_the_review_command_walks_through_pending_documents(): void
    {
        $driver = User::factory()->driver()->withDocuments(DocumentStatus::Approved)->pendingReview()->create();
        $driver->documents()->where('type', 'identity')->sole()->update(['status' => DocumentStatus::Pending]);

        $this->artisan('express:review-driver', ['code' => $driver->driverProfile->code])
            ->expectsChoice("Pièce d'identité", 'Valider', ['Valider', 'Refuser', 'Passer'])
            ->assertSuccessful();

        $this->assertSame(AccountStatus::Active, $driver->refresh()->status);
    }
}
