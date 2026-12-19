<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use Tests\TestCase;

class OrdersTest extends TestCase
{
    private const ID = '01JF8ZQ0Y8T2V4W6X8Z0A2C4E6';

    private const META = ['current_page' => 1, 'last_page' => 1, 'total' => 1];

    private function support(array $routes = [], array $permissions = ['view_orders', 'resolve_disputes']): static
    {
        return $this->signedIn($routes, ['permissions' => $permissions]);
    }

    public function test_a_member_who_only_reads_orders_starts_there(): void
    {
        $this->support(permissions: ['view_orders'])->get('/')->assertRedirect('/commandes');
    }

    public function test_orders_are_listed_with_the_filters(): void
    {
        $this->support(['deliveries?*' => Http::response(['data' => [['id' => self::ID]], 'meta' => self::META])]);

        $this->get('/commandes?state=ongoing&q=golf&from=2026-12-01&to=x')->assertOk()->assertInertia(fn (Page $page) => $page
            ->component('orders/index')->where('orders.0.id', self::ID)->where('pagination.total', 1)
            ->where('filters', ['state' => 'ongoing', 'q' => 'golf', 'from' => '2026-12-01', 'to' => null]));
        $this->get('/commandes?state=nope')->assertInertia(fn (Page $page) => $page->where('filters.state', null));
    }

    public function test_an_order_file_is_shown(): void
    {
        $this->support(['deliveries/'.self::ID => Http::response(['data' => ['id' => self::ID]])])
            ->get('/commandes/'.self::ID)->assertOk()->assertInertia(fn (Page $page) => $page->component('orders/show')->where('order.id', self::ID));

        $this->get('/commandes/abc')->assertNotFound();
    }

    public function test_only_a_photo_is_served(): void
    {
        $this->support([
            'deliveries/'.self::ID.'/photos/pickup' => Http::response('image', 200, ['Content-Type' => 'image/jpeg']),
            'deliveries/'.self::ID.'/photos/delivery' => Http::response('<script>', 200, ['Content-Type' => 'text/html']),
        ]);

        $this->get('/commandes/'.self::ID.'/photos/pickup')->assertOk()->assertHeader('Content-Type', 'image/jpeg')->assertContent('image');
        $this->get('/commandes/'.self::ID.'/photos/delivery')->assertStatus(415);
    }

    public function test_open_disputes_come_first(): void
    {
        $this->support(['disputes?*' => Http::response(['data' => [['id' => 3]], 'meta' => self::META])]);

        $this->get('/litiges')->assertOk()->assertInertia(fn (Page $page) => $page->component('disputes')
            ->where('status', 'open')->where('disputes.0.id', 3));
        $this->get('/litiges?status=resolved')->assertInertia(fn (Page $page) => $page->where('status', 'resolved'));
    }

    public function test_a_dispute_is_resolved(): void
    {
        $this->support(['disputes/3/resolve' => Http::response(['data' => ['id' => 3]])]);

        $this->from('/litiges')->post('/litiges/3/resoudre', ['resolution' => 'Colis remplacé'])
            ->assertRedirect('/litiges')->assertSessionHas('success', 'Litige résolu.');

        $this->assertApiCalled('POST', 'disputes/3/resolve', ['resolution' => 'Colis remplacé']);
    }
}
