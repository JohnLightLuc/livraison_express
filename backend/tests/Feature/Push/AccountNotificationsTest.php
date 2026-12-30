<?php

namespace Tests\Feature\Push;

use App\Contracts\PushSender;
use App\Enums\BlockReason;
use App\Enums\DocumentStatus;
use App\Enums\PaymentMethod;
use App\Enums\PaymentStatus;
use App\Events\AccountUpdated;
use App\Models\DeviceToken;
use App\Models\Payment;
use App\Models\Staff;
use App\Models\User;
use App\Services\AccountBlocking;
use App\Services\DocumentReview;
use App\Services\DriverCredit;
use App\Services\Payments\Payments;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Tests\Support\FakePushSender;
use Tests\TestCase;

/** Validation, refus, blocage et crédit : le livreur est prévenu sur son téléphone. */
class AccountNotificationsTest extends TestCase
{
    use RefreshDatabase;

    private FakePushSender $push;

    protected function setUp(): void
    {
        parent::setUp();
        $this->push = new FakePushSender;
        $this->app->instance(PushSender::class, $this->push);
    }

    private function phone(User $user): string
    {
        DeviceToken::create(['user_id' => $user->id, 'token' => "tok-{$user->id}", 'platform' => 'android']);

        return "tok-{$user->id}";
    }

    /** @return list<string> */
    private function types(string $token): array
    {
        return array_values(array_map(
            fn (array $item) => $item['message']->data['type'] ?? '',
            array_filter($this->push->sent, fn (array $item) => $item['token'] === $token),
        ));
    }

    public function test_a_validated_application_notifies_and_refreshes_the_app(): void
    {
        Event::fake([AccountUpdated::class]);
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $token = $this->phone($driver);

        foreach ($driver->documents()->get() as $document) {
            app(DocumentReview::class)->open($document);
            app(DocumentReview::class)->approve($document);
        }

        $this->assertSame(['Compte activé'], $this->push->titlesFor($token));
        $this->assertSame(['account.updated'], $this->types($token));
        Event::assertDispatched(AccountUpdated::class, fn (AccountUpdated $e) => $e->userId === $driver->id);
    }

    public function test_a_rejected_document_tells_the_driver_why(): void
    {
        $driver = User::factory()->driver()->withDocuments()->pendingReview()->create();
        $token = $this->phone($driver);
        $document = $driver->documents()->first();

        app(DocumentReview::class)->open($document);
        app(DocumentReview::class)->reject($document, 'Photo floue');

        $this->assertSame(['Document refusé'], $this->push->titlesFor($token));
        $this->assertStringContainsString('Photo floue', $this->push->sent[0]['message']->body);
    }

    public function test_a_recharge_and_its_cancellation_notify_the_driver(): void
    {
        $driver = User::factory()->driver()->create();
        $token = $this->phone($driver);
        $credit = app(DriverCredit::class);

        $recharge = $credit->recharge($driver, 2000);
        $this->assertSame(['Crédit rechargé'], $this->push->titlesFor($token));
        $this->assertSame(['credit.updated'], $this->types($token));
        $this->assertStringContainsString('2 000 F', $this->push->sent[0]['message']->body);

        $staff = Staff::factory()->create();
        $credit->correct($recharge, 'Erreur de saisie', $staff);
        $this->assertContains('Recharge annulée', $this->push->titlesFor($token));
    }

    public function test_blocking_and_unblocking_notify_the_account(): void
    {
        $driver = User::factory()->driver()->create();
        $token = $this->phone($driver);

        app(AccountBlocking::class)->block($driver, BlockReason::Behaviour, 'Plaintes');
        app(AccountBlocking::class)->unblock($driver->refresh());

        $this->assertSame(['Compte suspendu', 'Compte réactivé'], $this->push->titlesFor($token));
    }

    public function test_a_blocked_driver_is_set_offline(): void
    {
        $driver = User::factory()->driver()->create();
        $driver->driverProfile->update(['is_online' => true]);

        app(AccountBlocking::class)->block($driver, BlockReason::Behaviour);

        $this->assertFalse($driver->driverProfile->refresh()->is_online);
    }

    public function test_a_document_approved_on_an_open_account_is_announced(): void
    {
        $driver = User::factory()->driver()->withDocuments()->create();
        $token = $this->phone($driver);
        $document = $driver->documents()->first();
        $document->update(['status' => DocumentStatus::Pending, 'opened_at' => null]);

        app(DocumentReview::class)->open($document);
        app(DocumentReview::class)->approve($document);

        $this->assertSame(['Document validé'], $this->push->titlesFor($token));
    }

    public function test_a_failed_online_payment_is_announced_once(): void
    {
        $driver = User::factory()->driver()->create();
        $token = $this->phone($driver);
        $payment = new Payment(['amount' => 5000, 'method' => PaymentMethod::Wave, 'provider' => 'simulator', 'status' => PaymentStatus::Pending]);
        $payment->driver()->associate($driver)->save();

        app(Payments::class)->settle($payment, PaymentStatus::Failed);
        app(Payments::class)->settle($payment, PaymentStatus::Failed);

        $this->assertSame(['Paiement non abouti'], $this->push->titlesFor($token));
        $this->assertSame(['credit.updated'], $this->types($token));
    }
}
