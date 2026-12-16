<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\CancelledBy;
use App\Enums\DeliveryStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\DeliveryRequest;
use App\Http\Resources\DeliveryResource;
use App\Models\Delivery;
use App\Models\Quote;
use App\Models\User;
use App\Services\Negotiation\Negotiation;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;

class ClientDeliveryController extends Controller
{
    public function __construct(private Negotiation $negotiation) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        return DeliveryResource::collection(
            Delivery::with('pendingOffers.driver.driverProfile', 'driver')
                ->where('client_id', $request->user()->id)->latest('id')->paginate(20),
        );
    }

    public function store(DeliveryRequest $request): DeliveryResource
    {
        $quote = Quote::where('user_id', $request->user()->id)->findOrFail($request->validated('quote_id'));

        return DeliveryResource::make($this->negotiation->request(
            $request->user(), $quote, $request->validated('mode'), (int) $request->validated('price'), $request->details(),
        ));
    }

    public function show(Request $request, string $delivery): DeliveryResource
    {
        return DeliveryResource::make($this->find($request->user(), $delivery));
    }

    public function choose(Request $request, string $delivery, int $offer): DeliveryResource
    {
        $delivery = $this->find($request->user(), $delivery);

        return DeliveryResource::make(
            $this->negotiation->choose($request->user(), $delivery, $delivery->offers()->findOrFail($offer)),
        );
    }

    public function cancel(Request $request, string $delivery): DeliveryResource
    {
        $delivery = $this->find($request->user(), $delivery);
        $data = $request->validate([
            'reason' => [Rule::requiredIf($delivery->status === DeliveryStatus::Accepted), 'nullable', 'string', 'max:255'],
        ]);

        return DeliveryResource::make(
            $this->negotiation->cancel($delivery, CancelledBy::Client, $request->user(), $data['reason'] ?? null),
        );
    }

    private function find(User $client, string $id): Delivery
    {
        return Delivery::where('client_id', $client->id)->findOrFail($id);
    }
}
