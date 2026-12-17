<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use Tests\TestCase;

class TeamTest extends TestCase
{
    private const MEMBER = ['id' => 5, 'email' => 'ama@express.ci', 'last_name' => 'Koffi', 'first_name' => 'Ama', 'role' => 'support'];

    private const ROLES = [
        'data' => [['key' => 'support', 'label' => 'Support', 'editable' => true, 'permissions' => ['view_orders']]],
        'permissions' => [['key' => 'view_orders', 'label' => 'Voir les commandes', 'assignable' => true]],
    ];

    private function admin(array $routes = []): static
    {
        return $this->signedIn([
            'staff' => Http::response(['data' => [self::MEMBER]]),
            'roles' => Http::response(self::ROLES),
            ...$routes,
        ], ['permissions' => ['manage_team', 'view_security']]);
    }

    public function test_the_team_is_listed_with_the_roles_to_choose_from(): void
    {
        $this->admin()->get('/equipe')->assertOk()->assertInertia(fn (Page $page) => $page->component('team/index')
            ->where('members.0.id', 5)->where('roles.0.label', 'Support')->where('access', null));
    }

    public function test_the_temporary_password_is_shown_only_once(): void
    {
        $data = ['last_name' => 'Koffi', 'first_name' => 'Ama', 'email' => 'ama@express.ci', 'role' => 'support'];
        $this->signedIn(['staff' => Http::sequence()
            ->push(['data' => self::MEMBER, 'temporary_password' => 'Secret123'], 201)
            ->push(['data' => [self::MEMBER]])->push(['data' => [self::MEMBER]]),
            'roles' => Http::response(self::ROLES)]);

        $this->post('/equipe', $data)->assertRedirect('/equipe');
        $this->assertApiCalled('POST', 'staff', $data);

        $this->get('/equipe')->assertInertia(fn (Page $page) => $page->where('access', ['id' => 5, 'password' => 'Secret123']));
        $this->get('/equipe')->assertInertia(fn (Page $page) => $page->where('access', null));
    }

    public function test_a_member_is_modified(): void
    {
        $this->admin(['staff/5' => Http::response(['data' => self::MEMBER])])
            ->patch('/equipe/5', ['role' => 'finance', 'active' => false, 'email' => 'autre@express.ci'])
            ->assertRedirect('/equipe')->assertSessionHas('success', 'Ama Koffi : modification enregistrée.');

        // L'adresse sert à se connecter et ne se change pas ici.
        $this->assertApiCalled('PATCH', 'staff/5', ['role' => 'finance', 'active' => false]);
    }

    public function test_access_is_reset(): void
    {
        $this->admin(['staff/5/reset' => Http::response(['temporary_password' => 'Nouveau123'])])
            ->post('/equipe/5/reinitialiser')->assertRedirect('/equipe')->assertSessionHas('access', ['id' => 5, 'password' => 'Nouveau123']);
    }

    public function test_the_permissions_of_a_role_are_changed(): void
    {
        $this->admin(['roles/support' => Http::response(self::ROLES)]);

        $this->get('/equipe/roles')->assertOk()->assertInertia(fn (Page $page) => $page->component('team/roles')
            ->where('roles.0.key', 'support')->where('permissions.0.key', 'view_orders'));
        $this->put('/equipe/roles/support', ['permissions' => ['view_orders']])->assertRedirect('/equipe/roles')
            ->assertSessionHas('success', 'Droits enregistrés.');

        $this->assertApiCalled('PUT', 'roles/support', ['permissions' => ['view_orders']]);
    }

    public function test_the_log_is_read_with_its_filters(): void
    {
        $log = ['data' => [['id' => 1, 'label' => 'Connexion']], 'current_page' => 2, 'last_page' => 3, 'total' => 120,
            'actions' => [['key' => 'staff.login', 'label' => 'Connexion']]];
        $this->admin(['audit-logs?*' => Http::response($log)]);

        $this->get('/journal?action=staff.login&from=2026-12-01&to=hier&page=2')->assertOk()->assertInertia(fn (Page $page) => $page
            ->component('log')->where('logs.0.label', 'Connexion')->where('actions.0.key', 'staff.login')
            ->where('filters', ['action' => 'staff.login', 'from' => '2026-12-01', 'to' => null])
            ->where('pagination', ['page' => 2, 'last_page' => 3, 'total' => 120]));

        $this->assertApiCalled('GET', 'audit-logs?action=staff.login&from=2026-12-01&page=2', ['action' => 'staff.login', 'from' => '2026-12-01', 'page' => '2']);
    }
}
