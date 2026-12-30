<?php

namespace Tests\Feature\Driver;

use App\Enums\PaymentStatus;
use App\Jobs\CheckPayment;
use App\Models\Payment;
use App\Models\User;
use App\Services\DriverCredit;
use App\Services\Settings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Queue;
use Illuminate\Testing\TestResponse;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DriverPaymentTest extends TestCase
{
    use RefreshDatabase;

    private const PROVIDER_ID = 'd22c81f3-ee04-4ec5-8bd2-cd8af5dabcfc';

    private User $driver;

    protected function setUp(): void
    {
        parent::setUp();
        Http::preventStrayRequests();
        config(['express.payments.driver' => 'simulator', 'app.url' => 'https://api.test']);
        $this->driver = User::factory()->driver()->create();
        Sanctum::actingAs($this->driver);
    }

    private function useJeko(): void
    {
        config(['express.payments.driver' => 'jeko', 'express.payments.jeko' => [
            'api_key' => 'cle', 'api_key_id' => 'id-cle', 'store_id' => 'magasin', 'webhook_secret' => 'secret',
        ]]);
    }

    private function pay(int|string|null $amount = 5000, ?string $method = 'wave'): TestResponse
    {
        return $this->postJson('/api/v1/driver/payments', ['amount' => $amount, 'method' => $method]);
    }

    private function jekoPayment(): Payment
    {
        $this->useJeko();
        Queue::fake([CheckPayment::class]);
        Http::fake(['*/partner_api/payment_requests' => Http::response(['id' => self::PROVIDER_ID, 'status' => 'pending', 'redirectUrl' => 'https://pay.jeko.africa/x'], 201)]);

        return Payment::findOrFail($this->pay()->assertCreated()->json('data.id'));
    }

    private function transaction(Payment $payment, array $changes = []): array
    {
        return [
            'id' => 'txn_1', 'amount' => ['amount' => $payment->amount * 100, 'currency' => 'XOF'], 'status' => 'success',
            'transactionType' => 'payment', 'transactionDetails' => ['id' => self::PROVIDER_ID, 'reference' => $payment->id], ...$changes,
        ];
    }

    private function webhook(array $body, ?string $signature = null, string $event = 'TRANSACTION_COMPLETED'): TestResponse
    {
        $raw = json_encode($body);

        return $this->call('POST', '/api/v1/webhooks/jeko', server: [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_ACCEPT' => 'application/json',
            'HTTP_JEKO_SIGNATURE' => $signature ?? hash_hmac('sha256', $raw, 'secret'),
            'HTTP_JEKO_EVENT' => $event,
        ], content: $raw);
    }

    private function balance(): int
    {
        return app(DriverCredit::class)->balance($this->driver);
    }

    public function test_a_simulated_payment_adds_credit_once_with_the_bonus(): void
    {
        $data = $this->pay(10000)->assertCreated()->assertJsonPath('data.status', 'pending')->json('data');
        $this->assertSame("https://api.test/paiement/{$data['id']}", $data['checkout_url']);
        $this->assertSame(0, $this->balance());

        $this->get("/paiement/{$data['id']}")->assertOk()->assertSee('Réussir le paiement')->assertSee('Wave');
        $this->post("/paiement/{$data['id']}", ['result' => 'succeeded'])->assertRedirect();
        $this->post("/paiement/{$data['id']}", ['result' => 'succeeded'])->assertRedirect();

        $this->assertSame(11000, $this->balance());
        $this->getJson("/api/v1/driver/payments/{$data['id']}")->assertOk()->assertJsonPath('data.status', 'succeeded');
        $this->get("/paiement/{$data['id']}")->assertSee('Votre crédit est rechargé')->assertDontSee('Réussir le paiement');
        $this->assertStringContainsString('10 000 F', $this->sms->sent[0]['message']);
    }

    public function test_a_failed_simulated_payment_adds_nothing(): void
    {
        $id = $this->pay()->json('data.id');

        $this->post("/paiement/{$id}", ['result' => 'failed'])->assertRedirect();
        $this->post("/paiement/{$id}", ['result' => 'succeeded'])->assertRedirect();

        $this->getJson("/api/v1/driver/payments/{$id}")->assertJsonPath('data.status', 'failed');
        $this->assertSame(0, $this->balance());
    }

    public function test_the_simulator_is_refused_in_production(): void
    {
        $id = $this->pay()->json('data.id');
        $this->app['env'] = 'production';

        $this->pay()->assertStatus(503)->assertJsonPath('code', 'payment_unavailable');
        $this->getJson('/api/v1/driver/config')->assertJsonPath('recharge.online', null);
        // Un paiement d'essai commencé avant ne peut plus être validé.
        $this->withoutMiddleware()->post("/paiement/{$id}", ['result' => 'succeeded'])->assertNotFound();
        $this->assertSame(0, $this->balance());
    }

    public function test_the_simulator_page_cannot_confirm_a_real_payment(): void
    {
        $payment = $this->jekoPayment();

        $this->post("/paiement/{$payment->id}", ['result' => 'succeeded'])->assertNotFound();
        $this->assertSame(0, $this->balance());
    }

    public function test_an_invalid_payment_is_refused(): void
    {
        foreach ([0, 499, 500001, 'abc', null] as $amount) {
            $this->pay($amount)->assertJsonValidationErrors('amount');
        }
        $this->pay(5000, 'visa')->assertJsonValidationErrors('method');

        config(['express.payments.driver' => null]);
        $this->pay()->assertStatus(503)->assertJsonPath('code', 'payment_unavailable');
        $this->assertDatabaseCount('payments', 0);
    }

    public function test_a_payment_belongs_to_its_active_driver(): void
    {
        $id = $this->pay()->json('data.id');
        Sanctum::actingAs(User::factory()->driver()->create());
        $this->getJson("/api/v1/driver/payments/{$id}")->assertNotFound();

        Sanctum::actingAs(User::factory()->driver()->blocked()->create());
        $this->pay()->assertForbidden();
        Sanctum::actingAs(User::factory()->create());
        $this->pay()->assertForbidden();
    }

    public function test_jeko_receives_the_amount_in_cents_and_a_unique_reference(): void
    {
        $payment = $this->jekoPayment();

        $this->assertSame(self::PROVIDER_ID, $payment->provider_id);
        Http::assertSent(fn (Request $request) => $request->url() === 'https://api.jeko.africa/partner_api/payment_requests'
            && $request->hasHeader('X-API-KEY', 'cle') && $request->hasHeader('X-API-KEY-ID', 'id-cle')
            && $request->data() == [
                'storeId' => 'magasin', 'amountCents' => 500000, 'currency' => 'XOF', 'reference' => $payment->id,
                'paymentDetails' => ['type' => 'redirect', 'data' => [
                    'paymentMethod' => 'wave',
                    'successUrl' => "https://api.test/paiement/{$payment->id}", 'errorUrl' => "https://api.test/paiement/{$payment->id}",
                ]],
            ]);
        Queue::assertPushed(CheckPayment::class, 1);
    }

    public function test_a_refusal_from_jeko_is_explained(): void
    {
        $this->useJeko();
        Http::fake(['*' => Http::response(['id' => 'payment_method_disabled'], 400)]);

        $this->pay()->assertStatus(503)->assertJsonPath('code', 'payment_unavailable');
        $this->assertSame(PaymentStatus::Failed, Payment::sole()->status);
    }

    public function test_a_signed_confirmation_adds_credit_once(): void
    {
        $payment = $this->jekoPayment();

        $this->webhook($this->transaction($payment))->assertOk();
        $this->webhook($this->transaction($payment))->assertOk();

        $this->assertSame(5000, $this->balance());
        $this->assertSame(PaymentStatus::Succeeded, $payment->refresh()->status);
    }

    public function test_a_confirmation_without_a_valid_signature_is_refused(): void
    {
        $payment = $this->jekoPayment();

        $this->webhook($this->transaction($payment), 'faux')->assertUnauthorized();
        $this->webhook($this->transaction($payment), '')->assertUnauthorized();
        config(['express.payments.jeko.webhook_secret' => '']);
        $this->webhook($this->transaction($payment), hash_hmac('sha256', json_encode($this->transaction($payment)), ''))->assertStatus(503);

        $this->assertSame(0, $this->balance());
    }

    public function test_other_messages_from_jeko_add_nothing(): void
    {
        $payment = $this->jekoPayment();

        $this->webhook($this->transaction($payment, ['amount' => ['amount' => 100, 'currency' => 'XOF']]))->assertOk();
        $this->webhook($this->transaction($payment, ['status' => 'pending']))->assertOk();
        $this->webhook($this->transaction($payment, ['transactionType' => 'transfer']))->assertOk();
        $this->webhook($this->transaction($payment, ['transactionDetails' => ['reference' => 'AUTRE-BOUTIQUE']]))->assertOk();
        $this->webhook($this->transaction($payment, ['transactionDetails' => null]))->assertOk();
        $this->webhook($this->transaction($payment), event: 'ESCROW_HELD')->assertOk();

        $this->assertSame(0, $this->balance());
        $this->assertSame(PaymentStatus::Pending, $payment->refresh()->status);
    }

    public function test_a_lost_confirmation_is_found_by_asking_jeko(): void
    {
        $payment = $this->jekoPayment();
        $url = '*/partner_api/payment_requests/'.self::PROVIDER_ID;
        Http::fake([$url => Http::sequence()
            ->push(['status' => 'pending'])
            ->push(['status' => 'success', 'transaction' => ['amount' => ['amount' => 500000, 'currency' => 'XOF']]])]);
        $show = fn () => $this->getJson("/api/v1/driver/payments/{$payment->id}")->assertOk();

        $show()->assertJsonPath('data.status', 'pending');
        // Jeko n'est pas interrogé à chaque relecture du téléphone.
        $show()->assertJsonPath('data.status', 'pending');
        $this->travel(11)->seconds();
        $show()->assertJsonPath('data.status', 'succeeded');

        $this->webhook($this->transaction($payment))->assertOk();
        $this->assertSame(5000, $this->balance());
    }

    public function test_a_payment_that_failed_then_succeeded_is_credited(): void
    {
        $payment = $this->jekoPayment();
        Http::fake(['*/partner_api/payment_requests/'.self::PROVIDER_ID => Http::response(['status' => 'error', 'errorReason' => 'EXPIRED'])]);

        $this->getJson("/api/v1/driver/payments/{$payment->id}")->assertJsonPath('data.status', 'failed');
        $this->webhook($this->transaction($payment))->assertOk();

        $this->assertSame(5000, $this->balance());
    }

    public function test_a_pending_payment_is_checked_with_the_gateway_that_created_it(): void
    {
        $payment = $this->jekoPayment();
        // Le paiement en ligne est coupé pendant que le paiement attend sa confirmation.
        config(['express.payments.driver' => null]);
        Http::fake(['*/partner_api/payment_requests/'.self::PROVIDER_ID => Http::response(
            ['status' => 'success', 'transaction' => ['amount' => ['amount' => 500000, 'currency' => 'XOF']]],
        )]);

        $this->app->call([new CheckPayment($payment), 'handle']);

        $this->assertSame(PaymentStatus::Succeeded, $payment->refresh()->status);
        $this->assertSame(5000, $this->balance());
    }

    public function test_an_incomplete_jeko_configuration_hides_online_payment(): void
    {
        $this->useJeko();
        config(['express.payments.jeko.webhook_secret' => '']);

        $this->getJson('/api/v1/driver/config')->assertOk()->assertJsonPath('recharge.online', null);
        $this->pay()->assertStatus(503)->assertJsonPath('code', 'payment_unavailable');
        $this->assertDatabaseCount('payments', 0);
    }

    public function test_an_unfinished_payment_is_checked_again_later(): void
    {
        $payment = $this->jekoPayment();
        Http::fake(['*/partner_api/payment_requests/'.self::PROVIDER_ID => Http::response(['status' => 'pending'])]);

        $this->app->call([new CheckPayment($payment), 'handle']);
        $this->app->call([new CheckPayment($payment, 4), 'handle']);

        Queue::assertPushed(CheckPayment::class, 2);
        Queue::assertPushed(CheckPayment::class, fn (CheckPayment $job) => $job->step === 1);
    }

    public function test_the_app_learns_how_to_recharge(): void
    {
        app(Settings::class)->set('contact.deposit_numbers', 'Wave: +2250700000000, Orange Money:+2250700000001,invalide,');

        $this->getJson('/api/v1/driver/config')->assertOk()
            ->assertJsonPath('recharge.deposit_numbers', [
                ['label' => 'Wave', 'number' => '+2250700000000'], ['label' => 'Orange Money', 'number' => '+2250700000001'],
            ])
            ->assertJsonPath('recharge.online.min', 500)
            ->assertJsonPath('recharge.online.methods.*.value', ['wave', 'orange', 'mtn', 'moov', 'djamo']);
    }
}
