<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response as HttpResponse;
use Inertia\Inertia;
use Inertia\Response;

/** Commandes et litiges. */
class OrderController extends Controller
{
    private const STATES = ['open', 'ongoing', 'delivered', 'disputed', 'cancelled'];

    public function __construct(private ExpressApi $api) {}

    public function index(Request $request): Response
    {
        $filters = [
            'state' => $this->choice($request, 'state', self::STATES),
            'q' => $this->searched($request),
            'from' => $this->date($request, 'from'),
            'to' => $this->date($request, 'to'),
        ];
        [$orders, $pagination] = $this->api->page('deliveries', array_filter($filters));

        return Inertia::render('orders/index', compact('orders', 'pagination', 'filters'));
    }

    public function show(string $id): Response
    {
        return Inertia::render('orders/show', ['order' => $this->api->get("deliveries/{$id}")->json('data')]);
    }

    public function photoOf(string $id, string $photo): HttpResponse
    {
        return $this->photo($this->api->get("deliveries/{$id}/photos/{$photo}"));
    }

    public function disputes(Request $request): Response
    {
        $status = $this->choice($request, 'status', ['open', 'resolved']) ?? 'open';
        [$disputes, $pagination] = $this->api->page('disputes', compact('status'));

        return Inertia::render('disputes', compact('disputes', 'pagination', 'status'));
    }

    public function resolve(Request $request, int $id): RedirectResponse
    {
        $this->api->send('POST', "disputes/{$id}/resolve", $request->only('resolution'));

        return back()->with('success', 'Litige résolu.');
    }
}
