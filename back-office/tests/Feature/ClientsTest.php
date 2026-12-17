<?php

namespace Tests\Feature;

use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use PHPUnit\Framework\Attributes\TestWith;
use Tests\TestCase;

class ClientsTest extends TestCase
{
    private const CLIENT = ['id' => 4, 'first_name' => 'Fatou', 'last_name' => 'Bamba', 'status' => 'active'];

    private function support(array $routes = [], array $permissions = ['block_clients', 'view_orders']): static
    {
        return $this->signedIn(['clients/4' => Http::response(['data' => self::CLIENT]), ...$routes], ['permissions' => $permissions]);
    }

    public function test_support_starts_on_the_clients(): void
    {
        $this->support()->get('/')->assertRedirect('/clients');
    }

    public function test_clients_are_listed_with_the_filters(): void
    {
        $this->support(['clients?*' => Http::response(['data' => [self::CLIENT], 'meta' => ['current_page' => 1, 'last_page' => 1, 'total' => 1]])]);

        $this->get('/clients?status=blocked&q=fatou')->assertOk()->assertInertia(fn (Page $page) => $page->component('clients/index')
            ->where('clients.0.id', 4)->where('filters', ['status' => 'blocked', 'q' => 'fatou'])->where('pagination.total', 1));
        // Un client n'a pas de dossier à valider.
        $this->get('/clients?status=pending_review')->assertInertia(fn (Page $page) => $page->where('filters.status', null));
    }

    public function test_a_client_file_shows_the_deliveries(): void
    {
        $this->support(['clients/4/deliveries?page=2' => Http::response(['data' => [['id' => 'x']], 'meta' => ['current_page' => 2, 'last_page' => 2, 'total' => 21]])])
            ->get('/clients/4?page=2')->assertOk()->assertInertia(fn (Page $page) => $page->component('clients/show')
            ->where('client.first_name', 'Fatou')->where('deliveries.0.id', 'x')->where('pagination.page', 2));
    }

    public function test_deliveries_are_not_requested_without_the_permission(): void
    {
        $this->support(permissions: ['block_clients'])->get('/clients/4')->assertOk()
            ->assertInertia(fn (Page $page) => $page->where('deliveries', null)->where('pagination', null));

        Http::assertNotSent(fn (Request $request) => str_contains($request->url(), 'deliveries'));
    }

    #[TestWith(['bloquer', 'block', ['reason' => 'non_payment', 'note' => 'Deux courses'], 'Client bloqué.'])]
    #[TestWith(['debloquer', 'unblock', [], 'Client débloqué.'])]
    public function test_a_client_is_blocked_and_unblocked(string $url, string $path, array $data, string $message): void
    {
        $this->support(["clients/4/{$path}" => Http::response(['data' => self::CLIENT])]);

        $this->from('/clients/4')->post("/clients/4/{$url}", $data)->assertRedirect('/clients/4')->assertSessionHas('success', $message);

        $this->assertApiCalled('POST', "clients/4/{$path}", $data);
    }
}
