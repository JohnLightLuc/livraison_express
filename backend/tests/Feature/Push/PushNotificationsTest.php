<?php

namespace Tests\Feature\Push;

use App\Contracts\PushSender;
use App\Enums\CancelledBy;
use App\Models\DeviceToken;
use App\Models\User;
use App\Services\Negotiation\Matching;
use App\Services\Negotiation\Negotiation;
use App\Services\Push\PushMessage;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\Support\FakePushSender;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class PushNotificationsTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    private FakePushSender $push;

    protected function setUp(): void
    {
        parent::setUp();
        $this->push = new FakePushSender;
        $this->app->instance(PushSender::class, $this->push);
    }

    private function device(User $user, string $token): void
    {
        Sanctum::actingAs($user);
        $this->putJson('/api/v1/devices', ['token' => $token, 'platform' => 'android'])->assertNoContent();
    }

    public function test_a_phone_registers_then_unregisters_its_token(): void
    {
        $user = User::factory()->create();
        $this->device($user, 'tok-1');
        $this->assertDatabaseHas('device_tokens', ['user_id' => $user->id, 'token' => 'tok-1', 'platform' => 'android']);

        $this->deleteJson('/api/v1/devices', ['token' => 'tok-1'])->assertNoContent();
        $this->assertDatabaseMissing('device_tokens', ['token' => 'tok-1']);
    }

    public function test_a_phone_moves_to_the_account_that_logs_in_on_it(): void
    {
        [$first, $second] = User::factory()->count(2)->create();
        $this->device($first, 'shared');
        $this->device($second, 'shared');

        $this->assertSame([$second->id], DeviceToken::where('token', 'shared')->pluck('user_id')->all());
    }

    public function test_logging_out_forgets_the_phone(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('phone')->plainTextToken;
        $this->withToken($token)->putJson('/api/v1/devices', ['token' => 'tok', 'platform' => 'ios'])->assertNoContent();

        $this->withToken($token)->deleteJson('/api/v1/auth/token')->assertNoContent();

        $this->assertDatabaseCount('device_tokens', 0);
    }

    public function test_a_driver_hears_a_new_request_with_the_ringtone_channel(): void
    {
        $driver = $this->onlineDriver();
        $this->device($driver, 'driver-phone');
        $delivery = $this->newDelivery();

        app(Matching::class)->broadcast($delivery, 0);

        $message = $this->push->sent[0]['message'];
        $this->assertSame(PushMessage::CHANNEL_REQUESTS, $message->channel);
        $this->assertSame('course', $message->sound());
        $this->assertStringStartsWith('Nouvelle course', $message->title);
        $this->assertSame(['type' => 'delivery.requested', 'delivery_id' => $delivery->id, 'status' => 'requested'], $message->data);
    }

    public function test_the_client_hears_offers_and_the_chosen_driver_hears_the_choice(): void
    {
        $driver = $this->onlineDriver();
        $this->device($driver, 'driver-phone');
        $delivery = $this->newDelivery();
        $this->device($delivery->client, 'client-phone');
        app(Matching::class)->broadcast($delivery, 0);

        $offer = app(Negotiation::class)->offer($driver, $delivery, $delivery->proposed_price);
        app(Negotiation::class)->choose($delivery->client, $delivery, $offer);

        $this->assertSame(['Nouvelle offre'], $this->push->titlesFor('client-phone'));
        $this->assertContains('Le client vous a choisi', $this->push->titlesFor('driver-phone'));
    }

    public function test_only_the_other_party_hears_a_cancellation(): void
    {
        $driver = $this->onlineDriver();
        $delivery = $this->newDelivery();
        app(Matching::class)->broadcast($delivery, 0);
        $offer = app(Negotiation::class)->offer($driver, $delivery, $delivery->proposed_price);
        app(Negotiation::class)->choose($delivery->client, $delivery, $offer);
        $this->device($driver, 'driver-phone');
        $this->device($delivery->client, 'client-phone');

        app(Negotiation::class)->cancel($delivery->refresh(), CancelledBy::Client, $delivery->client, 'Plus besoin');

        $this->assertSame(['Course annulée'], $this->push->titlesFor('driver-phone'));
        $this->assertSame([], $this->push->titlesFor('client-phone'));
    }

    public function test_an_expired_token_is_forgotten(): void
    {
        $driver = $this->onlineDriver();
        $this->device($driver, 'old-phone');
        $this->push->expired = ['old-phone'];

        app(Matching::class)->broadcast($this->newDelivery(), 0);

        $this->assertDatabaseMissing('device_tokens', ['token' => 'old-phone']);
    }
}
