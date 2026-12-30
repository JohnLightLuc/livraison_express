<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

/** Coordonnées d'Express affichées dans les applications : support, agence, numéros de dépôt. */
class ContactController extends Controller
{
    public function __construct(private ExpressApi $api) {}

    public function index(): Response
    {
        return Inertia::render('contacts', ['groups' => $this->api->get('contacts')->json('data')]);
    }

    public function update(Request $request): RedirectResponse
    {
        $this->api->send('PUT', 'contacts', $request->only('values'));

        return to_route('contacts')->with('success', 'Contacts enregistrés. Les applications les affichent dès leur prochaine ouverture.');
    }
}
