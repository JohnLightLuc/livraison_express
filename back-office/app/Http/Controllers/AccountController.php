<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

/** Ce que les pages des clients et des livreurs ont en commun. Les règles et les droits sont vérifiés par l'API. */
abstract class AccountController extends Controller
{
    /** Début des routes de l'API. */
    protected const PATH = '';

    /** @var list<string> */
    protected const STATUSES = [];

    public function __construct(protected ExpressApi $api) {}

    /** @return array{0: list<array<string, mixed>>, 1: array<string, int>, 2: array{status: string|null, q: string|null}} */
    protected function search(Request $request): array
    {
        $filters = ['status' => $this->choice($request, 'status', static::STATUSES), 'q' => $this->searched($request)];

        [$accounts, $pagination] = $this->api->page(static::PATH, array_filter($filters));

        return [$accounts, $pagination, $filters];
    }

    /** @return array<string, mixed> */
    protected function account(int $id): array
    {
        return $this->api->get(static::PATH."/{$id}")->json('data');
    }

    /** @param array<string, mixed> $data */
    protected function decide(string $path, string $success, array $data = []): RedirectResponse
    {
        $this->api->send('POST', static::PATH."/{$path}", $data);

        return back()->with('success', $success);
    }
}
