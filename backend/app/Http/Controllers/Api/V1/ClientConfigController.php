<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\Settings;
use App\Support\Contacts;
use Illuminate\Http\JsonResponse;

/** Réglages dont l'application a besoin avant toute connexion. */
class ClientConfigController extends Controller
{
    public function __invoke(Settings $settings): JsonResponse
    {
        return response()->json([
            'support' => Contacts::support(),
            'price_step' => $settings->get('rounding_step'),
            'modes' => collect(config('express.modes'))
                ->filter(fn (string $key) => $settings->get("mode.{$key}.active"))
                ->map(fn (string $key) => [
                    'key' => $key,
                    'label' => $settings->get("mode.{$key}.label"),
                    'minutes' => $settings->get("mode.{$key}.minutes"),
                    'price_pct' => $settings->get("mode.{$key}.price_pct"),
                ])->values(),
        ]);
    }
}
