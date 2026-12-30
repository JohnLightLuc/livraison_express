<?php

namespace Tests\Feature;

use App\Enums\AccountStatus;
use App\Enums\AccountType;
use App\Enums\BlockReason;
use App\Enums\CancelledBy;
use App\Enums\CreditType;
use App\Enums\DeliveryStatus;
use App\Enums\DisputeCategory;
use App\Enums\DisputeParty;
use App\Enums\DocumentStatus;
use App\Enums\DocumentType;
use App\Enums\OfferStatus;
use App\Enums\PaymentMethod;
use App\Enums\PaymentStatus;
use App\Enums\StaffRole;
use App\Enums\Vehicle;
use App\Models\AuditLog;
use App\Models\User;
use App\Services\AccountBlocking;
use App\Services\DocumentReview;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class DatabaseIntegrityTest extends TestCase
{
    use RefreshDatabase;

    /** Échoue aussi quand un enum PHP change sans migration. */
    #[DataProvider('enumColumns')]
    public function test_the_database_accepts_exactly_the_enum_values(string $table, string $column, string $enum): void
    {
        $definition = DB::scalar(
            'select pg_get_constraintdef(oid) from pg_constraint where conname = ?',
            ["{$table}_{$column}_check"],
        );

        $this->assertNotNull($definition, "Aucune contrainte sur {$table}.{$column}");
        preg_match_all("/'([^']+)'/", $definition, $matches);
        $this->assertEqualsCanonicalizing(array_column($enum::cases(), 'value'), $matches[1]);
    }

    public static function enumColumns(): array
    {
        return [
            'users.account_type' => ['users', 'account_type', AccountType::class],
            'users.status' => ['users', 'status', AccountStatus::class],
            'users.block_reason' => ['users', 'block_reason', BlockReason::class],
            'driver_profiles.vehicle' => ['driver_profiles', 'vehicle', Vehicle::class],
            'driver_documents.type' => ['driver_documents', 'type', DocumentType::class],
            'driver_documents.status' => ['driver_documents', 'status', DocumentStatus::class],
            'deliveries.vehicle' => ['deliveries', 'vehicle', Vehicle::class],
            'deliveries.status' => ['deliveries', 'status', DeliveryStatus::class],
            'deliveries.cancelled_by' => ['deliveries', 'cancelled_by', CancelledBy::class],
            'delivery_status_changes.status' => ['delivery_status_changes', 'status', DeliveryStatus::class],
            'offers.status' => ['offers', 'status', OfferStatus::class],
            'credit_transactions.type' => ['credit_transactions', 'type', CreditType::class],
            'payments.method' => ['payments', 'method', PaymentMethod::class],
            'payments.status' => ['payments', 'status', PaymentStatus::class],
            'disputes.opened_by' => ['disputes', 'opened_by', DisputeParty::class],
            'disputes.category' => ['disputes', 'category', DisputeCategory::class],
            'quotes.vehicle' => ['quotes', 'vehicle', Vehicle::class],
            'staff.role' => ['staff', 'role', StaffRole::class],
            'otp_codes.account_type' => ['otp_codes', 'account_type', AccountType::class],
        ];
    }

    public function test_an_unknown_status_is_refused(): void
    {
        $user = User::factory()->create();

        $this->expectException(QueryException::class);
        DB::table('users')->where('id', $user->id)->update(['status' => 'nope']);
    }

    public function test_an_account_cannot_be_blocked_without_a_reason(): void
    {
        $user = User::factory()->create();

        $this->expectException(QueryException::class);
        DB::table('users')->where('id', $user->id)->update(['status' => 'blocked']);
    }

    public function test_an_active_account_cannot_keep_a_block_reason(): void
    {
        $user = User::factory()->blocked()->create();

        $this->expectException(QueryException::class);
        DB::table('users')->where('id', $user->id)->update(['status' => 'active']);
    }

    public function test_polymorphic_links_do_not_store_class_names(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $driver->createToken('Pixel 9');
        $document = $driver->documents()->first();
        app(DocumentReview::class)->open($document);
        app(DocumentReview::class)->approve($document);
        app(AccountBlocking::class)->block($driver, BlockReason::Fraud);

        $this->assertSame(['driver_document', 'driver_document', 'user'], AuditLog::orderBy('id')->pluck('subject_type')->all());
        $this->assertSame('user', $driver->tokens()->sole()->tokenable_type);
    }

    public function test_a_long_rejection_reason_is_kept(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $document = $driver->documents()->first();
        $reason = str_repeat('a', 300);
        app(DocumentReview::class)->open($document);

        app(DocumentReview::class)->reject($document, $reason);

        $this->assertSame($reason, $document->refresh()->rejection_reason);
    }
}
