<?php

namespace Tests\Feature\Tracking;

use App\Enums\DeliveryStatus;
use App\Jobs\SendSms;
use App\Models\Delivery;
use App\Models\Dispute;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Queue;
use Illuminate\Support\Facades\Storage;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class RecipientTrackingTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Queue::fake();
        Storage::fake('local');
    }

    private function url(Delivery $delivery): string
    {
        return "/suivi/{$delivery->tracking_token}";
    }

    public function test_the_recipient_receives_the_link_on_departure_and_on_delivery(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);

        $messages = Queue::pushed(SendSms::class, fn ($job) => $job->phone === '+2250501020304')->pluck('message');

        $this->assertCount(2, $messages);
        foreach ($messages as $message) {
            $this->assertStringContainsString($this->url($delivery), $message);
        }
    }

    public function test_the_page_shows_progress_without_personal_data(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);

        $this->get($this->url($delivery))->assertOk()
            ->assertSee('En livraison')->assertSee($delivery->driver->first_name)
            ->assertDontSee($delivery->driver->phone)->assertDontSee('0501020304')->assertDontSee('Awa Koné')
            ->assertDontSee('J’ai reçu le colis');
    }

    public function test_an_unknown_link_is_not_found(): void
    {
        $this->get('/suivi/'.str_repeat('a', 32))->assertNotFound();
    }

    public function test_the_link_stops_working_a_week_after_delivery(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        $this->travel(8)->days();

        $this->get($this->url($delivery))->assertNotFound();
    }

    public function test_the_recipient_confirms_reception(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        $this->get($this->url($delivery))->assertSee('J’ai reçu le colis');

        $this->post($this->url($delivery).'/recu')->assertRedirect($this->url($delivery));

        $this->assertNotNull($delivery->refresh()->recipient_confirmed_at);
        $this->get($this->url($delivery))->assertDontSee('J’ai reçu le colis');
    }

    public function test_reception_cannot_be_confirmed_before_delivery(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivering);

        $this->post($this->url($delivery).'/recu')->assertRedirect();

        $this->assertNull($delivery->refresh()->recipient_confirmed_at);
    }

    public function test_the_recipient_reports_a_problem(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);

        $this->post($this->url($delivery).'/probleme', ['category' => 'not_received', 'description' => 'Rien reçu'])->assertRedirect();

        $this->assertSame(DeliveryStatus::Disputed, $delivery->refresh()->status);
        $this->assertSame('recipient', Dispute::sole()->opened_by->value);
        $this->assertSame('Rien reçu', Dispute::sole()->description);
    }
}
