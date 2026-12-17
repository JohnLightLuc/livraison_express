<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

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
        $status = $request->query('status');
        $search = $request->query('q');
        $filters = [
            'status' => in_array($status, static::STATUSES, true) ? $status : null,
            'q' => is_string($search) && trim($search) !== '' ? Str::limit(trim($search), 100, '') : null,
        ];

        return [...$this->page($request, static::PATH, array_filter($filters)), $filters];
    }

    /** @return array<string, mixed> */
    protected function account(int $id): array
    {
        return $this->api->get(static::PATH."/{$id}")->json('data');
    }

    /**
     * Une page d'une liste de l'API.
     *
     * @param  array<string, string>  $query
     * @return array{0: list<array<string, mixed>>, 1: array{page: int, last_page: int, total: int}}
     */
    protected function page(Request $request, string $path, array $query = []): array
    {
        $list = $this->api->get($path, [...$query, 'page' => max(1, $request->integer('page'))])->json();

        return [$list['data'], [
            'page' => $list['meta']['current_page'],
            'last_page' => $list['meta']['last_page'],
            'total' => $list['meta']['total'],
        ]];
    }

    /** @param array<string, mixed> $data */
    protected function decide(string $path, string $success, array $data = []): RedirectResponse
    {
        $this->api->send('POST', static::PATH."/{$path}", $data);

        return back()->with('success', $success);
    }
}
