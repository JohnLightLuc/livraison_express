<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\Admin\DisputeResource;
use App\Models\Dispute;
use App\Services\Tracking\Disputes;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;

class DisputeController extends Controller
{
    /** Les litiges ouverts commencent par le plus ancien, les autres par le plus récent. */
    public function index(Request $request): AnonymousResourceCollection
    {
        $status = $request->validate(['status' => ['nullable', Rule::in(['open', 'resolved'])]])['status'] ?? null;
        $disputes = Dispute::with('delivery.client', 'delivery.driver');

        return DisputeResource::collection((match ($status) {
            'open' => $disputes->whereNull('resolved_at')->oldest('id'),
            'resolved' => $disputes->whereNotNull('resolved_at')->latest('resolved_at')->latest('id'),
            default => $disputes->latest('id'),
        })->paginate(20)->withQueryString());
    }

    public function resolve(Request $request, int $id, Disputes $disputes): DisputeResource
    {
        $data = $request->validate(['resolution' => ['required', 'string', 'max:1000']]);
        $dispute = Dispute::findOrFail($id);
        $disputes->resolve($dispute, $data['resolution']);

        return DisputeResource::make($dispute->refresh());
    }
}
