<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

/** Membres de l'équipe et droits de chaque rôle. */
class TeamController extends Controller
{
    public function __construct(private ExpressApi $api) {}

    public function index(Request $request): Response
    {
        return Inertia::render('team/index', [
            'members' => $this->api->get('staff')->json('data'),
            'roles' => $this->api->get('roles')->json('data'),
            // Mot de passe temporaire, montré une seule fois après sa création.
            'access' => $request->session()->get('access'),
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $response = $this->api->send('POST', 'staff', $request->only('last_name', 'first_name', 'email', 'role'));

        return $this->showAccess($response->json('data.id'), $response->json('temporary_password'));
    }

    public function update(Request $request, int $id): RedirectResponse
    {
        $member = $this->api->send('PATCH', "staff/{$id}", $request->only('last_name', 'first_name', 'role', 'active'))->json('data');

        return to_route('team.index')->with('success', "{$member['first_name']} {$member['last_name']} : modification enregistrée.");
    }

    public function reset(int $id): RedirectResponse
    {
        return $this->showAccess($id, $this->api->send('POST', "staff/{$id}/reset")->json('temporary_password'));
    }

    public function roles(): Response
    {
        $response = $this->api->get('roles');

        return Inertia::render('team/roles', ['roles' => $response->json('data'), 'permissions' => $response->json('permissions')]);
    }

    public function updateRole(Request $request, string $role): RedirectResponse
    {
        $this->api->send('PUT', "roles/{$role}", $request->only('permissions'));

        return to_route('team.roles')->with('success', 'Droits enregistrés.');
    }

    private function showAccess(int $id, string $password): RedirectResponse
    {
        return to_route('team.index')->with('access', compact('id', 'password'));
    }
}
