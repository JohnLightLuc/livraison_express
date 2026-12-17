<?php

namespace App\Http\Controllers;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

/** Fiches des clients. */
class ClientController extends AccountController
{
    protected const PATH = 'clients';

    protected const STATUSES = ['onboarding', 'active', 'blocked'];

    public function index(Request $request): Response
    {
        [$clients, $pagination, $filters] = $this->search($request);

        return Inertia::render('clients/index', compact('clients', 'pagination', 'filters'));
    }

    public function show(Request $request, int $id): Response
    {
        $canViewOrders = in_array('view_orders', $request->attributes->get('staff')['permissions'], true);
        [$deliveries, $pagination] = $canViewOrders ? $this->page($request, "clients/{$id}/deliveries") : [null, null];

        return Inertia::render('clients/show', ['client' => $this->account($id), ...compact('deliveries', 'pagination')]);
    }

    public function block(Request $request, int $id): RedirectResponse
    {
        return $this->decide("{$id}/block", 'Client bloqué.', $request->only('reason', 'note'));
    }

    public function unblock(int $id): RedirectResponse
    {
        return $this->decide("{$id}/unblock", 'Client débloqué.');
    }
}
