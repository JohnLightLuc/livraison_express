<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\DeliveryStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\Admin\DeliveryFileResource;
use App\Http\Resources\Admin\DeliverySummaryResource;
use App\Models\Delivery;
use App\Models\User;
use App\Services\PrivateFiles;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\StreamedResponse;

/** Commandes des clients, de la demande à la livraison. */
class OrderController extends Controller
{
    private const STATES = [
        'open' => [DeliveryStatus::Requested, DeliveryStatus::Negotiating],
        'ongoing' => DeliveryStatus::ONGOING,
        'delivered' => [DeliveryStatus::Delivered],
        'disputed' => [DeliveryStatus::Disputed],
        'cancelled' => [DeliveryStatus::Cancelled],
    ];

    public function index(Request $request): AnonymousResourceCollection
    {
        $data = $request->validate([
            'state' => ['nullable', Rule::in(array_keys(self::STATES))],
            'q' => ['nullable', 'string', 'max:100'],
            'from' => ['nullable', 'date_format:Y-m-d'],
            'to' => ['nullable', 'date_format:Y-m-d'],
        ]);

        return DeliverySummaryResource::collection(
            Delivery::with('client', 'driver')
                ->when($data['state'] ?? null, fn (Builder $query, string $state) => $query->whereIn('status', self::STATES[$state]))
                ->when(trim($data['q'] ?? ''), fn (Builder $query, string $search) => $this->search($query, $search))
                ->when($data['from'] ?? null, fn (Builder $query, string $from) => $query->whereDate('created_at', '>=', $from))
                ->when($data['to'] ?? null, fn (Builder $query, string $to) => $query->whereDate('created_at', '<=', $to))
                ->latest('id')->paginate(20)->withQueryString(),
        );
    }

    public function show(string $id): DeliveryFileResource
    {
        return DeliveryFileResource::make(
            Delivery::with('client', 'driver.driverProfile', 'quote', 'statusChanges', 'offers.driver', 'disputes')->findOrFail($id),
        );
    }

    public function photo(string $id, string $photo, PrivateFiles $files): StreamedResponse
    {
        $path = Delivery::findOrFail($id)->{"{$photo}_photo_path"};
        abort_if($path === null || ! $files->disk()->exists($path), 404);

        return $files->disk()->response($path, headers: ['Cache-Control' => 'private, no-store', 'X-Content-Type-Options' => 'nosniff']);
    }

    private function search(Builder $query, string $search): void
    {
        $pattern = '%'.addcslashes($search, '%_\\').'%';

        $query->where(fn (Builder $query) => $query
            ->whereLike('pickup_address', $pattern)
            ->orWhereLike('dropoff_address', $pattern)
            ->orWhereIn('client_id', User::matching($search)->select('id'))
            ->orWhereIn('driver_id', User::matching($search)->select('id')));
    }
}
