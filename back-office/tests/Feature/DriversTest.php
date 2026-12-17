<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use PHPUnit\Framework\Attributes\TestWith;
use Tests\TestCase;

class DriversTest extends TestCase
{
    private const DRIVER = ['id' => 7, 'first_name' => 'Yao', 'last_name' => 'Kouassi', 'status' => 'pending_review', 'code' => 'KY-0727', 'documents' => []];

    public function test_the_home_page_leads_to_the_files_to_review(): void
    {
        $this->signedIn()->get('/')->assertRedirect('/livreurs?status=pending_review');
    }

    public function test_the_home_page_explains_when_no_screen_is_available(): void
    {
        $this->signedIn(staff: ['permissions' => ['view_orders']])->get('/')
            ->assertOk()->assertInertia(fn (Page $page) => $page->component('home')->where('auth.staff.first_name', 'Yves'));
    }

    public function test_drivers_are_listed_with_the_filters(): void
    {
        $this->signedIn(['drivers?*' => Http::response(['data' => [self::DRIVER], 'meta' => ['current_page' => 2, 'last_page' => 3, 'total' => 41]])]);

        $this->get('/livreurs?status=pending_review&q=kouassi&page=2')->assertOk()->assertInertia(fn (Page $page) => $page
            ->component('drivers/index')
            ->where('drivers.0.code', 'KY-0727')
            ->where('pagination', ['page' => 2, 'last_page' => 3, 'total' => 41])
            ->where('filters', ['status' => 'pending_review', 'q' => 'kouassi']));
        $this->assertApiCalled('GET', 'drivers?status=pending_review&q=kouassi&page=2', ['status' => 'pending_review', 'q' => 'kouassi', 'page' => '2']);
    }

    public function test_invalid_filters_are_ignored(): void
    {
        $this->signedIn(['drivers?*' => Http::response(['data' => [], 'meta' => ['current_page' => 1, 'last_page' => 1, 'total' => 0]])]);

        $this->get('/livreurs?status=inconnu&page=abc&q[]=a')->assertOk()
            ->assertInertia(fn (Page $page) => $page->where('filters', ['status' => null, 'q' => null]));
    }

    public function test_a_driver_file_is_shown(): void
    {
        $this->signedIn(['drivers/7' => Http::response(['data' => self::DRIVER])])->get('/livreurs/7')->assertOk()
            ->assertInertia(fn (Page $page) => $page->component('drivers/show')->where('driver.code', 'KY-0727'));
    }

    #[TestWith(['credit', 'transactions', 'drivers/credit', 'movements'])]
    #[TestWith(['courses', 'deliveries', 'drivers/deliveries', 'deliveries'])]
    public function test_the_activity_of_a_driver_is_shown(string $url, string $path, string $component, string $prop): void
    {
        $this->signedIn([
            'drivers/7' => Http::response(['data' => self::DRIVER]),
            "drivers/7/{$path}?page=2" => Http::response(['data' => [['id' => 3]], 'meta' => ['current_page' => 2, 'last_page' => 2, 'total' => 21]]),
        ]);

        $this->get("/livreurs/7/{$url}?page=2")->assertOk()->assertInertia(fn (Page $page) => $page->component($component)
            ->where('driver.code', 'KY-0727')->where("{$prop}.0.id", 3)->where('pagination', ['page' => 2, 'last_page' => 2, 'total' => 21]));
    }

    public function test_deliveries_need_their_own_permission(): void
    {
        $this->signedIn([
            'drivers/7' => Http::response(['data' => self::DRIVER]),
            'drivers/7/deliveries?page=1' => Http::response(['code' => 'permission_denied', 'message' => 'x'], 403),
        ])->get('/livreurs/7/courses')->assertForbidden();
    }

    public function test_a_document_passes_through_the_back_office(): void
    {
        $this->signedIn(['drivers/7/documents/identity' => Http::response('octets', 200, ['Content-Type' => 'image/jpeg'])]);

        $response = $this->get('/livreurs/7/documents/identity')->assertOk()
            ->assertHeader('Content-Type', 'image/jpeg')->assertHeader('X-Content-Type-Options', 'nosniff');

        $this->assertSame('octets', $response->getContent());
        $this->assertStringContainsString('no-store', $response->headers->get('Cache-Control'));
    }

    public function test_a_document_that_is_not_a_photo_is_refused(): void
    {
        $this->signedIn(['drivers/7/documents/identity' => Http::response('<script>', 200, ['Content-Type' => 'text/html'])])
            ->get('/livreurs/7/documents/identity')->assertStatus(415)->assertDontSee('<script>', false);

        $this->get('/livreurs/7/documents/autre')->assertNotFound();
    }

    #[TestWith(['livreurs/7/documents/identity/valider', 'drivers/7/documents/identity/approve', []])]
    #[TestWith(['livreurs/7/documents/identity/refuser', 'drivers/7/documents/identity/reject', ['reason' => 'Photo floue']])]
    #[TestWith(['livreurs/7/bloquer', 'drivers/7/block', ['reason' => 'fraud', 'note' => 'Faux permis']])]
    #[TestWith(['livreurs/7/debloquer', 'drivers/7/unblock', []])]
    public function test_decisions_are_sent_to_the_api(string $url, string $path, array $data): void
    {
        $this->signedIn([$path => Http::response(['data' => self::DRIVER])]);

        $this->from('/livreurs/7')->post($url, $data)->assertRedirect('/livreurs/7')->assertSessionHas('success');

        $this->assertApiCalled('POST', $path, $data);
    }

    public function test_a_refused_decision_shows_the_reason(): void
    {
        $this->signedIn([
            'drivers/7/documents/identity/approve' => Http::response(['code' => 'already_reviewed', 'message' => 'Ce document a déjà été traité.'], 409),
            'drivers/7/documents/identity/reject' => Http::response(['message' => 'x', 'errors' => ['reason' => ['Le motif est obligatoire.']]], 422),
        ])->from('/livreurs/7');

        $this->post('/livreurs/7/documents/identity/valider')->assertRedirect('/livreurs/7')->assertSessionHas('error', 'Ce document a déjà été traité.');
        $this->from('/livreurs/7')->post('/livreurs/7/documents/identity/refuser')->assertRedirect('/livreurs/7')->assertSessionHasErrors('reason');
    }

    #[TestWith([403, 403])]
    #[TestWith([404, 404])]
    #[TestWith([422, 404])]
    #[TestWith([500, 503])]
    public function test_a_page_that_cannot_be_read_shows_an_error_page(int $apiStatus, int $status): void
    {
        $this->signedIn(['drivers/7' => Http::response(['message' => 'détail interne'], $apiStatus)])->get('/livreurs/7')
            ->assertStatus($status)->assertInertia(fn (Page $page) => $page->component('error')->where('status', $status));
    }

    public function test_an_unreachable_api_is_explained(): void
    {
        $this->signedIn(['drivers/7' => Http::failedConnection(), 'drivers/7/unblock' => Http::failedConnection()]);

        $this->get('/livreurs/7')->assertStatus(503)->assertInertia(fn (Page $page) => $page->component('error'));
        $this->from('/livreurs/7')->post('/livreurs/7/debloquer')->assertRedirect('/livreurs/7')->assertSessionHas('error');
    }
}
