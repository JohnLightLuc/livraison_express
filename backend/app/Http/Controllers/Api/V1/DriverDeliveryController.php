<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\CancelledBy;
use App\Enums\OfferStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\DeliveryResource;
use App\Http\Resources\DriverRequestResource;
use App\Http\Resources\UserResource;
use App\Models\Delivery;
use App\Services\DriverAvailability;
use App\Services\Negotiation\Matching;
use App\Services\Negotiation\Negotiation;
use App\Services\Routing\EstimatedRouteProvider;
use App\Support\Coordinates;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;

class DriverDeliveryController extends Controller
{
    public function __construct(
        private DriverAvailability $availability,
        private Matching $matching,
        private Negotiation $negotiation,
        private EstimatedRouteProvider $estimate,
    ) {}

    public function updateAvailability(Request $request): UserResource
    {
        $data = $request->validate([
            'online' => ['required', 'boolean'],
            'lat' => ['required_if_accepted:online', 'numeric', 'between:4,11'],
            'lng' => ['required_if_accepted:online', 'numeric', 'between:-9,-2'],
        ]);

        $request->boolean('online')
            ? $this->availability->goOnline($request->user(), new Coordinates((float) $data['lat'], (float) $data['lng']))
            : $this->availability->goOffline($request->user());

        return UserResource::make($request->user()->fresh());
    }

    public function updateLocation(Request $request): Response
    {
        $data = $request->validate([
            'lat' => ['required', 'numeric', 'between:4,11'],
            'lng' => ['required', 'numeric', 'between:-9,-2'],
        ]);
        $this->availability->locate($request->user(), new Coordinates((float) $data['lat'], (float) $data['lng']));

        return response()->noContent();
    }

    /** Demandes ouvertes reçues par le livreur, les plus proches puis les mieux payées d'abord. */
    public function requests(Request $request): AnonymousResourceCollection
    {
        $driver = $request->user();

        if (! $this->matching->isAvailable($driver)) {
            return DriverRequestResource::collection([]);
        }

        $position = $driver->driverProfile->position();
        $deliveries = Delivery::whereHas('broadcasts', fn ($broadcast) => $broadcast->where('driver_id', $driver->id))
            ->whereIn('status', ['requested', 'negotiating'])
            ->where('respond_until', '>', now())
            ->get()
            ->each(function (Delivery $delivery) use ($driver, $position) {
                $delivery->setAttribute('pickup_distance_m', $this->estimate->route($position, $delivery->pickup())->distanceMeters);
                $delivery->setAttribute('counters_left', $this->negotiation->countersLeft($delivery, $driver));
                $delivery->setAttribute('my_offer', $delivery->offers()
                    ->where('driver_id', $driver->id)->where('status', OfferStatus::Pending)->value('price'));
            })
            ->sortBy([['pickup_distance_m', 'asc'], ['proposed_price', 'desc']])
            ->values();

        return DriverRequestResource::collection($deliveries);
    }

    public function offer(Request $request, string $delivery): JsonResponse
    {
        $data = $request->validate(['price' => ['required', 'integer']]);
        $driver = $request->user();
        $delivery = Delivery::whereHas('broadcasts', fn ($broadcast) => $broadcast->where('driver_id', $driver->id))
            ->findOrFail($delivery);

        $offer = $this->negotiation->offer($driver, $delivery, (int) $data['price']);

        return response()->json(['data' => [
            'id' => $offer->id,
            'price' => $offer->price,
            'is_counter' => $offer->is_counter,
            'counters_left' => $this->negotiation->countersLeft($delivery, $driver),
        ]], 201);
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        return DeliveryResource::collection(
            Delivery::with('client')->where('driver_id', $request->user()->id)->latest('id')->paginate(20),
        );
    }

    public function cancel(Request $request, string $delivery): DeliveryResource
    {
        $delivery = Delivery::where('driver_id', $request->user()->id)->findOrFail($delivery);
        $data = $request->validate(['reason' => ['required', 'string', 'max:255']]);

        return DeliveryResource::make(
            $this->negotiation->cancel($delivery, CancelledBy::Driver, $request->user(), $data['reason']),
        );
    }
}
