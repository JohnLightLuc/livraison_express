<?php

namespace Tests\Feature\Driver;

use App\Enums\AccountStatus;
use App\Enums\BlockReason;
use App\Enums\DocumentStatus;
use App\Enums\DocumentType;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Testing\TestResponse;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DriverOnboardingTest extends TestCase
{
    use RefreshDatabase;

    private const PROFILE = ['last_name' => 'Kouassi', 'first_name' => 'Yao', 'zone' => 'cocody', 'vehicle' => 'motorcycle'];

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');
    }

    private function upload(string $type, array $data = []): TestResponse
    {
        return $this->post("/api/v1/driver/documents/$type", [
            'file' => UploadedFile::fake()->image('photo.jpg'),
            'expires_at' => in_array($type, ['driving_license', 'insurance']) ? now()->addYear()->toDateString() : null,
            ...$data,
        ], ['Accept' => 'application/json']);
    }

    public function test_the_app_can_list_onboarding_options(): void
    {
        $this->getJson('/api/v1/driver/options')->assertOk()
            ->assertJsonFragment(['value' => 'cocody', 'label' => 'Cocody'])
            ->assertJsonPath('vehicles.*.value', ['motorcycle', 'tricycle', 'car'])
            ->assertJsonPath('documents.*.value', ['identity', 'driving_license', 'vehicle_registration', 'insurance', 'profile_photo']);
    }

    public function test_step_one_saves_the_profile_and_assigns_a_driver_code(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->create());

        $response = $this->putJson('/api/v1/driver/profile', self::PROFILE)->assertOk()
            ->assertJsonPath('data.status', 'onboarding')
            ->assertJsonPath('data.driver.zone', 'cocody')
            ->assertJsonPath('data.driver.vehicle', 'motorcycle');

        $this->assertMatchesRegularExpression('/^KY-\d{4}$/', $response->json('data.driver.code'));
    }

    public function test_the_driver_code_never_changes(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->create());
        $first = $this->putJson('/api/v1/driver/profile', self::PROFILE)->json('data.driver.code');

        $second = $this->putJson('/api/v1/driver/profile', [...self::PROFILE, 'last_name' => 'Bamba'])->json('data.driver.code');

        $this->assertSame($first, $second);
    }

    public function test_an_unknown_zone_or_vehicle_is_refused(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->create());

        $this->putJson('/api/v1/driver/profile', [...self::PROFILE, 'zone' => 'paris', 'vehicle' => 'boat'])
            ->assertJsonValidationErrors(['zone', 'vehicle']);
    }

    public function test_the_profile_is_locked_once_submitted(): void
    {
        Sanctum::actingAs(User::factory()->driver()->withDocuments()->pendingReview()->create());

        $this->putJson('/api/v1/driver/profile', self::PROFILE)->assertConflict()->assertJsonPath('code', 'profile_locked');
    }

    public function test_a_document_is_stored_privately(): void
    {
        $driver = User::factory()->driver()->onboarding()->create();
        Sanctum::actingAs($driver);

        $response = $this->upload('identity')->assertCreated()->assertJsonPath('data.status', 'pending');

        Storage::disk('local')->assertExists($driver->documents()->sole()->path);
        $this->assertStringNotContainsString($driver->documents()->sole()->path, $response->getContent());
    }

    public function test_only_photos_are_accepted(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->create());

        $this->upload('identity', ['file' => UploadedFile::fake()->create('id.pdf', 10, 'application/pdf')])
            ->assertJsonValidationErrors('file');
    }

    public function test_license_and_insurance_need_a_future_expiry_date(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->create());

        $this->upload('insurance', ['expires_at' => null])->assertJsonValidationErrors('expires_at');
        $this->upload('driving_license', ['expires_at' => now()->subDay()->toDateString()])->assertJsonValidationErrors('expires_at');
    }

    public function test_an_unknown_document_type_is_not_found(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->create());

        $this->upload('passport')->assertNotFound();
    }

    public function test_sending_a_document_again_replaces_the_file(): void
    {
        $driver = User::factory()->driver()->onboarding()->create();
        Sanctum::actingAs($driver);
        $this->upload('identity');
        $old = $driver->documents()->sole()->path;

        $this->upload('identity')->assertOk();

        Storage::disk('local')->assertMissing($old);
        Storage::disk('local')->assertExists($driver->documents()->sole()->path);
    }

    public function test_an_incomplete_file_cannot_be_submitted(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->create());
        $this->putJson('/api/v1/driver/profile', self::PROFILE);
        $this->upload('identity');

        $this->postJson('/api/v1/driver/submission')->assertUnprocessable()
            ->assertJsonPath('code', 'incomplete_application')
            ->assertJsonPath('missing', ['driving_license', 'vehicle_registration', 'insurance', 'profile_photo']);
    }

    public function test_the_profile_is_required_to_submit(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->withoutProfile()->create());
        foreach (DocumentType::cases() as $type) {
            $this->upload($type->value);
        }

        $this->postJson('/api/v1/driver/submission')->assertUnprocessable()->assertJsonPath('missing', ['profile']);
    }

    public function test_a_complete_file_goes_to_review(): void
    {
        Sanctum::actingAs(User::factory()->driver()->onboarding()->create());
        $this->putJson('/api/v1/driver/profile', self::PROFILE);
        foreach (DocumentType::cases() as $type) {
            $this->upload($type->value);
        }

        $this->postJson('/api/v1/driver/submission')->assertOk()
            ->assertJsonPath('data.status', 'pending_review')
            ->assertJsonCount(5, 'data.driver.documents');
    }

    public function test_a_rejected_document_can_be_sent_again(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $document = $driver->documents()->where('type', 'insurance')->sole();
        $document->update(['status' => DocumentStatus::Rejected, 'rejection_reason' => 'Photo floue']);
        Sanctum::actingAs($driver);
        $this->getJson('/api/v1/me')->assertJsonFragment(['rejection_reason' => 'Photo floue']);

        $this->upload('insurance')->assertOk()->assertJsonPath('data.status', 'pending')->assertJsonPath('data.rejection_reason', null);
    }

    public function test_a_document_under_review_or_approved_is_locked(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $driver->documents()->where('type', 'identity')->sole()->update(['status' => DocumentStatus::Approved]);
        Sanctum::actingAs($driver);

        $this->upload('identity')->assertConflict()->assertJsonPath('code', 'document_locked');
        $this->upload('insurance')->assertConflict();
    }

    public function test_a_driver_blocked_for_expired_documents_can_replace_the_expired_one(): void
    {
        $driver = User::factory()->driver()->withDocuments(DocumentStatus::Approved)
            ->blocked(BlockReason::DocumentsExpired)->create();
        $driver->documents()->where('type', 'insurance')->sole()->update(['expires_at' => now()->subDay()]);
        Sanctum::actingAs($driver);

        $this->upload('insurance')->assertOk();
        $this->upload('identity')->assertConflict();
        $this->assertSame(AccountStatus::Blocked, $driver->refresh()->status);
    }

    public function test_a_driver_blocked_for_another_reason_cannot_send_documents(): void
    {
        Sanctum::actingAs(User::factory()->driver()->blocked()->create());

        $this->upload('identity')->assertForbidden()->assertJsonPath('code', 'account_blocked');
    }

    public function test_a_client_cannot_use_driver_routes(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->putJson('/api/v1/driver/profile', self::PROFILE)->assertForbidden()->assertJsonPath('code', 'wrong_account_type');
    }
}
