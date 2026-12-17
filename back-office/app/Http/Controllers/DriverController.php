<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response as HttpResponse;
use Illuminate\Support\Str;
use Inertia\Inertia;
use Inertia\Response;

/** Dossiers des livreurs. Les règles et les droits sont vérifiés par l'API. */
class DriverController extends Controller
{
    private const STATUSES = ['onboarding', 'pending_review', 'active', 'blocked'];

    private const PHOTO_TYPES = ['image/jpeg', 'image/png', 'image/webp'];

    public function __construct(private ExpressApi $api) {}

    public function index(Request $request): Response
    {
        $status = $request->query('status');
        $search = $request->query('q');
        $filters = [
            'status' => in_array($status, self::STATUSES, true) ? $status : null,
            'q' => is_string($search) && trim($search) !== '' ? Str::limit(trim($search), 100, '') : null,
        ];
        $list = $this->api->get('drivers', [...array_filter($filters), 'page' => max(1, $request->integer('page'))])->json();

        return Inertia::render('drivers/index', [
            'drivers' => $list['data'],
            'pagination' => $this->pagination($list['meta']),
            'filters' => $filters,
        ]);
    }

    public function show(int $id): Response
    {
        return Inertia::render('drivers/show', ['driver' => $this->api->get("drivers/{$id}")->json('data')]);
    }

    public function credit(Request $request, int $id): Response
    {
        return $this->activity($request, $id, 'drivers/credit', 'movements', 'transactions');
    }

    public function deliveries(Request $request, int $id): Response
    {
        return $this->activity($request, $id, 'drivers/deliveries', 'deliveries', 'deliveries');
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
        return $this->decide("drivers/{$id}/documents/{$type}/approve", 'Document validé.');
    }

    public function reject(Request $request, int $id, string $type): RedirectResponse
    {
        return $this->decide("drivers/{$id}/documents/{$type}/reject", 'Document refusé.', $request->only('reason'));
    }

    public function block(Request $request, int $id): RedirectResponse
    {
        return $this->decide("drivers/{$id}/block", 'Livreur bloqué.', $request->only('reason', 'note'));
    }

    public function unblock(int $id): RedirectResponse
    {
        return $this->decide("drivers/{$id}/unblock", 'Livreur débloqué.');
    }

    /** Onglet du dossier : une liste de l'API, page par page. */
    private function activity(Request $request, int $id, string $page, string $prop, string $path): Response
    {
        $list = $this->api->get("drivers/{$id}/{$path}", ['page' => max(1, $request->integer('page'))])->json();

        return Inertia::render($page, [
            'driver' => $this->api->get("drivers/{$id}")->json('data'),
            $prop => $list['data'],
            'pagination' => $this->pagination($list['meta']),
        ]);
    }

    /** @param array<string, mixed> $meta @return array{page: int, last_page: int, total: int} */
    private function pagination(array $meta): array
    {
        return ['page' => $meta['current_page'], 'last_page' => $meta['last_page'], 'total' => $meta['total']];
    }

    /** @param array<string, mixed> $data */
    private function decide(string $path, string $success, array $data = []): RedirectResponse
    {
        $this->api->send('POST', $path, $data);

        return back()->with('success', $success);
    }
}
