<?php

namespace Tests\Support;

use App\Enums\DeliveryStatus;
use App\Enums\DocumentStatus;
use App\Models\Delivery;
use App\Models\Quote;
use App\Models\User;
use App\Services\DriverCredit;
use App\Services\Negotiation\Matching;
use Illuminate\Http\UploadedFile;
use Illuminate\Testing\TestResponse;
use Laravel\Sanctum\Sanctum;

trait InteractsWithDeliveries
{
    /** Livreur actif, crédité et en ligne, à $km kilomètres au nord du retrait. */
    protected function onlineDriver(float $km = 0.5, int $credit = 5000): User
    {
        $driver = User::factory()->driver()->withDocuments(DocumentStatus::Approved)->create();
        if ($credit > 0) {
            app(DriverCredit::class)->recharge($driver, $credit);
        }
        $driver->driverProfile->update([
            'is_online' => true, 'lat' => 5.3230 + $km / 111.19, 'lng' => -4.0180, 'located_at' => now(),
        ]);

        return $driver;
    }

    /** Devis fixe : standard 2 200 F (1 550 à 3 300 F), urgent 2 850 F. */
    protected function quoteFor(User $client, array $data = []): Quote
    {
        return Quote::create([
            'user_id' => $client->id,
            'pickup_lat' => 5.3230, 'pickup_lng' => -4.0180, 'pickup_zone' => 'plateau',
            'dropoff_lat' => 5.3500, 'dropoff_lng' => -3.9800,
            'vehicle' => 'motorcycle', 'distance_m' => 8400, 'duration_s' => 1320, 'route_source' => 'estimate',
            'price_step' => 50,
            'modes' => [
                ['key' => 'urgent', 'label' => 'Urgent', 'minutes' => 30, 'price' => 2850, 'min' => 2000, 'max' => 4250],
                ['key' => 'standard', 'label' => 'Standard', 'minutes' => 60, 'price' => 2200, 'min' => 1550, 'max' => 3300],
            ],
            'breakdown' => [], 'expires_at' => now()->addMinutes(10), ...$data,
        ]);
    }

    protected function requestDelivery(User $client, Quote $quote, array $data = []): TestResponse
    {
        Sanctum::actingAs($client);

        return $this->postJson('/api/v1/client/deliveries', [
            'quote_id' => $quote->id, 'mode' => 'standard', 'price' => 2000,
            'pickup_address' => 'Avenue Chardy, Plateau', 'dropoff_address' => 'Riviera 2, Cocody',
            'recipient_name' => 'Awa Koné', 'recipient_phone' => '05 01 02 03 04', ...$data,
        ]);
    }

    protected function newDelivery(?User $client = null, array $data = []): Delivery
    {
        $client ??= User::factory()->create();

        return Delivery::findOrFail($this->requestDelivery($client, $this->quoteFor($client), $data)->assertCreated()->json('data.id'));
    }

    protected function offer(User $driver, Delivery $delivery, int $price): TestResponse
    {
        Sanctum::actingAs($driver);

        return $this->postJson("/api/v1/driver/requests/{$delivery->id}/offers", ['price' => $price]);
    }

    protected function choose(Delivery $delivery, string|int $offerId): TestResponse
    {
        Sanctum::actingAs($delivery->client);

        return $this->postJson("/api/v1/client/deliveries/{$delivery->id}/offers/{$offerId}/accept");
    }

    /** Course acceptée à 2 000 F, menée jusqu'au statut demandé. */
    protected function deliveryAt(DeliveryStatus $status, ?User $driver = null): Delivery
    {
        $driver ??= $this->onlineDriver();
        $delivery = $this->newDelivery();
        app(Matching::class)->broadcast($delivery, 0);
        $this->choose($delivery, $this->offer($driver, $delivery, 2000)->json('data.id'))->assertOk();

        foreach (['start' => 'to_pickup', 'pickup' => 'picked_up', 'depart' => 'delivering', 'deliver' => 'delivered'] as $action => $reached) {
            if ($delivery->refresh()->status === $status) {
                break;
            }
            $this->act($delivery, $action, $action === 'deliver' ? $this->proof() : [])->assertOk()->assertJsonPath('data.status', $reached);
        }

        return $delivery->refresh();
    }

    /** Action du livreur de la course. */
    protected function act(Delivery $delivery, string $action, array $data = []): TestResponse
    {
        Sanctum::actingAs($delivery->refresh()->driver);

        return $this->post("/api/v1/driver/deliveries/{$delivery->id}/{$action}", $data, ['Accept' => 'application/json']);
    }

    /** Photo et position à une centaine de mètres de la destination. */
    protected function proof(array $data = []): array
    {
        return ['photo' => UploadedFile::fake()->image('colis.jpg'), 'lat' => 5.3509, 'lng' => -3.9800, ...$data];
    }
}
