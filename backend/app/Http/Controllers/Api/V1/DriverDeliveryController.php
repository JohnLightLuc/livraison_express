<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\CancelledBy;
use App\Enums\DisputeParty;
use App\Enums\OfferStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\DisputeRequest;
use App\Http\Requests\RatingRequest;
use App\Http\Resources\DeliveryResource;
use App\Http\Resources\DriverRequestResource;
use App\Http\Resources\UserResource;
use App\Models\Delivery;
use App\Models\User;
use App\Services\DriverAvailability;
use App\Services\Negotiation\Matching;
use App\Services\Negotiation\Negotiation;
use App\Services\Routing\EstimatedRouteProvider;
use App\Services\Settings;
use App\Services\Tracking\DeliveryProgress;
use App\Services\Tracking\Disputes;
use App\Services\Tracking\Ratings;
use App\Support\Coordinates;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

class DriverDeliveryController extends Controller
{
    private const PHOTO_RULES = ['image', 'mimes:jpg,jpeg,png,webp', 'max:8192'];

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
            'insulated_bag' => ['sometimes', 'boolean'],
        ]);

        if (isset($data['insulated_bag'])) {
            $request->user()->driverProfile->update(['has_insulated_bag' => $request->boolean('insulated_bag')]);
        }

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
        $deliveries = Delivery::with('quote')->whereHas('broadcasts', fn ($broadcast) => $broadcast->where('driver_id', $driver->id))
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
            // Temps laissé au client pour choisir : le livreur attend jusque-là avant d'abandonner.
            'choose_in_s' => max(0, (int) now()->diffInSeconds($delivery->refresh()->expires_at)),
        ]], 201);
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        $state = $request->validate(['state' => ['nullable', Rule::in(['ongoing', 'finished'])]])['state'] ?? null;

        return DeliveryResource::collection(
            Delivery::with('client', 'disputes', 'quote')->where('driver_id', $request->user()->id)
                ->inState($state)->latest('id')->paginate(20)->withQueryString(),
        );
    }

    public function show(Request $request, string $delivery): DeliveryResource
    {
        return DeliveryResource::make($this->find($request->user(), $delivery));
    }

    public function rate(RatingRequest $request, string $delivery, Ratings $ratings): DeliveryResource
    {
        return DeliveryResource::make($ratings->rateClient(
            $this->find($request->user(), $delivery), (int) $request->validated('score'), $request->validated('comment'),
        ));
    }

    public function cancel(Request $request, string $delivery): DeliveryResource
    {
        $delivery = $this->find($request->user(), $delivery);
        $data = $request->validate(['reason' => ['required', 'string', 'max:255']]);

        return DeliveryResource::make(
            $this->negotiation->cancel($delivery, CancelledBy::Driver, $request->user(), $data['reason']),
        );
    }

    public function start(Request $request, string $delivery, DeliveryProgress $progress): DeliveryResource
    {
        return DeliveryResource::make($progress->start($request->user(), $this->find($request->user(), $delivery)));
    }

    public function pickUp(Request $request, string $delivery, DeliveryProgress $progress): DeliveryResource
    {
        $request->validate(['photo' => ['nullable', ...self::PHOTO_RULES]]);

        return DeliveryResource::make(
            $progress->pickUp($request->user(), $this->find($request->user(), $delivery), $request->file('photo')),
        );
    }

    public function depart(Request $request, string $delivery, DeliveryProgress $progress): DeliveryResource
    {
        return DeliveryResource::make($progress->depart($request->user(), $this->find($request->user(), $delivery)));
    }

    public function deliver(Request $request, string $delivery, DeliveryProgress $progress, Settings $settings): DeliveryResource
    {
        $data = $request->validate([
            'photo' => [$settings->get('proof_photo') ? 'required' : 'nullable', ...self::PHOTO_RULES],
            'lat' => ['required', 'numeric', 'between:4,11'],
            'lng' => ['required', 'numeric', 'between:-9,-2'],
            'code' => ['nullable', 'string', 'digits:4'],
        ]);

        return DeliveryResource::make($progress->deliver(
            $request->user(),
            $this->find($request->user(), $delivery),
            new Coordinates((float) $data['lat'], (float) $data['lng']),
            $request->file('photo'),
            $data['code'] ?? null,
        ));
    }

    public function dispute(DisputeRequest $request, string $delivery, Disputes $disputes): DeliveryResource
    {
        return DeliveryResource::make($disputes->open(
            $this->find($request->user(), $delivery),
            DisputeParty::Driver,
            $request->user(),
            $request->category(),
            $request->validated('description'),
        ));
    }

    private function find(User $driver, string $id): Delivery
    {
        return Delivery::where('driver_id', $driver->id)->findOrFail($id);
    }
}
