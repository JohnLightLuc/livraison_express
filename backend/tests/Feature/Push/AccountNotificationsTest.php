<?php

namespace Tests\Feature\Push;

use App\Contracts\PushSender;
use App\Enums\BlockReason;
use App\Events\AccountUpdated;
use App\Models\DeviceToken;
use App\Models\Staff;
use App\Models\User;
use App\Services\AccountBlocking;
use App\Services\DocumentReview;
use App\Services\DriverCredit;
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
}
