<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\CancelledBy;
use App\Enums\DisputeParty;
use App\Exceptions\DomainException;
use App\Http\Controllers\Controller;
use App\Http\Requests\DeliveryRequest;
use App\Http\Requests\DisputeRequest;
use App\Http\Resources\DeliveryResource;
use App\Models\Delivery;
use App\Models\Quote;
use App\Models\User;
use App\Services\Negotiation\Negotiation;
use App\Services\PrivateFiles;
use App\Services\Tracking\Disputes;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\Relation;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ClientDeliveryController extends Controller
{
    public function __construct(private Negotiation $negotiation) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        $state = $request->validate(['state' => ['nullable', Rule::in(['ongoing', 'finished'])]])['state'] ?? null;

        return DeliveryResource::collection(
            Delivery::with($this->relations())
                ->where('client_id', $request->user()->id)
                ->when($state === 'finished', fn (Builder $query) => $query->finished())
                ->when($state === 'ongoing', fn (Builder $query) => $query->whereNot(fn (Builder $query) => $query->finished()))
                ->latest('id')->paginate(20)->withQueryString(),
        );
    }

    public function store(DeliveryRequest $request): DeliveryResource
    {
        $quote = Quote::where('user_id', $request->user()->id)->findOrFail($request->validated('quote_id'));

        return $this->resource($this->negotiation->request(
            $request->user(), $quote, $request->validated('mode'), (int) $request->validated('price'), $request->details(),
        ));
    }

    public function show(Request $request, string $delivery): DeliveryResource
    {
        return $this->resource($this->find($request->user(), $delivery));
    }

    public function choose(Request $request, string $delivery, int $offer): DeliveryResource
    {
        $delivery = $this->find($request->user(), $delivery);

        return $this->resource(
            $this->negotiation->choose($request->user(), $delivery, $delivery->offers()->findOrFail($offer)),
        );
    }

    public function cancel(Request $request, string $delivery): DeliveryResource
    {
        $delivery = $this->find($request->user(), $delivery);
        $data = $request->validate([
            'reason' => [Rule::requiredIf($delivery->status->isOngoing()), 'nullable', 'string', 'max:255'],
        ]);

        return $this->resource(
            $this->negotiation->cancel($delivery, CancelledBy::Client, $request->user(), $data['reason'] ?? null),
        );
    }

    public function dispute(DisputeRequest $request, string $delivery, Disputes $disputes): DeliveryResource
    {
        return $this->resource($disputes->open(
            $this->find($request->user(), $delivery),
            DisputeParty::Client,
            $request->user(),
            $request->category(),
            $request->validated('description'),
        ));
    }

    public function rate(Request $request, string $delivery): DeliveryResource
    {
        $data = $request->validate([
            'score' => ['required', 'integer', 'between:1,5'],
            'comment' => ['nullable', 'string', 'max:500'],
        ]);
        $delivery = $this->find($request->user(), $delivery);

        if ($delivery->delivered_at === null) {
            throw new DomainException('rating_unavailable', 'Vous pourrez noter le livreur après la livraison.');
        }

        // La condition évite deux notes si le client appuie deux fois.
        $saved = Delivery::whereKey($delivery->id)->whereNull('rating')->update([
            'rating' => $data['score'],
            'rating_comment' => $data['comment'] ?? null,
            'rated_at' => now(),
        ]);
        if ($saved === 0) {
            throw new DomainException('already_rated', 'Vous avez déjà noté cette course.');
        }

        return $this->resource($delivery->refresh());
    }

    public function photo(Request $request, string $delivery, string $photo, PrivateFiles $files): StreamedResponse
    {
        $path = $this->find($request->user(), $delivery)->{"{$photo}_photo_path"};
        abort_if($path === null || ! $files->disk()->exists($path), 404);

        return $files->disk()->response($path, headers: ['Cache-Control' => 'private, no-store']);
    }

    private function resource(Delivery $delivery): DeliveryResource
    {
        return DeliveryResource::make($delivery->load($this->relations()));
    }

    /** @return array<int|string, mixed> */
    private function relations(): array
    {
        $driver = fn (Relation $query) => $query->withReputation()->with('driverProfile');

        return ['quote', 'disputes', 'driver' => $driver, 'pendingOffers.driver' => $driver];
    }

    private function find(User $client, string $id): Delivery
    {
        return Delivery::where('client_id', $client->id)->findOrFail($id);
    }
}
