<?php

namespace App\Http\Controllers;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response as HttpResponse;
use Inertia\Inertia;
use Inertia\Response;

/** Dossiers des livreurs. */
class DriverController extends AccountController
{
    protected const PATH = 'drivers';

    protected const STATUSES = ['onboarding', 'pending_review', 'active', 'blocked'];

    private const PHOTO_TYPES = ['image/jpeg', 'image/png', 'image/webp'];

    public function index(Request $request): Response
    {
        [$drivers, $pagination, $filters] = $this->search($request);

        return Inertia::render('drivers/index', compact('drivers', 'pagination', 'filters'));
    }

    public function show(int $id): Response
    {
        return Inertia::render('drivers/show', ['driver' => $this->account($id)]);
    }

    public function credit(Request $request, int $id): Response
    {
        [$movements, $pagination] = $this->page($request, "drivers/{$id}/transactions");

        return Inertia::render('drivers/credit', ['driver' => $this->account($id), ...compact('movements', 'pagination')]);
    }

    public function deliveries(Request $request, int $id): Response
    {
        [$deliveries, $pagination] = $this->page($request, "drivers/{$id}/deliveries");

        return Inertia::render('drivers/deliveries', ['driver' => $this->account($id), ...compact('deliveries', 'pagination')]);
    }

    public function document(int $id, string $type): HttpResponse
    {
        $photo = $this->api->get("drivers/{$id}/documents/{$type}");
        // Seule une photo est servie : un autre contenu pourrait s'exécuter dans la session de l'agent.
        abort_unless(in_array($photo->header('Content-Type'), self::PHOTO_TYPES, true), 415);

        return response($photo->body(), headers: ['Content-Type' => $photo->header('Content-Type')]);
    }

    public function approve(int $id, string $type): RedirectResponse
    {
        return $this->decide("{$id}/documents/{$type}/approve", 'Document validé.');
    }

    public function reject(Request $request, int $id, string $type): RedirectResponse
    {
        return $this->decide("{$id}/documents/{$type}/reject", 'Document refusé.', $request->only('reason'));
    }

    public function block(Request $request, int $id): RedirectResponse
    {
        return $this->decide("{$id}/block", 'Livreur bloqué.', $request->only('reason', 'note'));
    }

    public function unblock(int $id): RedirectResponse
    {
        return $this->decide("{$id}/unblock", 'Livreur débloqué.');
    }
}
