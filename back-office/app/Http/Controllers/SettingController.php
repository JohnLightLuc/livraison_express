<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

/** Prix, seuils et autres paramètres réglables. */
class SettingController extends Controller
{
    public function __construct(private ExpressApi $api) {}

    public function index(): Response
    {
        return Inertia::render('settings', ['groups' => $this->api->get('settings')->json('data')]);
    }

    public function update(Request $request): RedirectResponse
    {
        $this->api->send('PUT', 'settings', $request->only('values'));

        return to_route('settings')->with('success', 'Réglages enregistrés.');
    }

    /** Réponse lue par le simulateur, sans changer de page. */
    public function simulate(Request $request): JsonResponse
    {
        return response()->json($this->api->send('POST', 'settings/simulate', $request->only('values', 'trip'))->json());
    }
}
