<?php

namespace App\Services;

use App\Exceptions\ActionRefused;
use App\Exceptions\SessionEnded;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Http\Client\Response;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Validation\ValidationException;

/** Appels à l'API du back-office (backend/, /api/v1/admin) au nom du membre connecté. */
class ExpressApi
{
    private const UNAVAILABLE = 'Le serveur Express ne répond pas. Vérifiez si l\'action a été faite avant de recommencer.';

    public function __construct(private Request $request) {}

    /** @param array<string, mixed> $query */
    public function get(string $path, array $query = []): Response
    {
        try {
            $response = $this->client()->get($path, $query);
        } catch (ConnectionException $exception) {
            report($exception);
            abort(503);
        }

        if ($response->status() === 401) {
            throw new SessionEnded;
        }
        if ($response->failed()) {
            // Une lecture refusée pour ses paramètres vient d'une adresse fausse : la page n'existe pas.
            abort(match ($response->status()) {
                403 => 403,
                404, 422 => 404,
                429 => 429,
                default => 503,
            });
        }

        return $response;
    }

    /** @param array<string, mixed> $data */
    public function send(string $method, string $path, array $data = []): Response
    {
        try {
            $response = $this->client()->send($method, $path, ['json' => $data]);
        } catch (ConnectionException $exception) {
            report($exception);
            throw new ActionRefused(self::UNAVAILABLE);
        }

        if ($response->status() === 401) {
            throw new SessionEnded;
        }
        if ($response->status() === 422 && is_array($response->json('errors'))) {
            throw ValidationException::withMessages($response->json('errors'));
        }
        if ($response->failed()) {
            $code = $response->clientError() ? $response->json('code') : null;

            throw new ActionRefused(match (true) {
                $code !== null => $response->json('message'),
                $response->status() === 404 => 'Cet élément n\'existe plus.',
                default => self::UNAVAILABLE,
            }, $code);
        }

        return $response;
    }

    private function client(): PendingRequest
    {
        $token = $this->request->session()->get('api_token');

        return Http::baseUrl(rtrim(config('api.url'), '/').'/api/v1/admin')
            ->acceptJson()
            ->timeout(config('api.timeout_s'))
            ->withHeaders(['X-Forwarded-For' => $this->request->ip()])
            ->when($token !== null, fn (PendingRequest $client) => $client->withToken($token));
    }
}
