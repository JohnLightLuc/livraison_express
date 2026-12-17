<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use Tests\TestCase;

class ExportsTest extends TestCase
{
    private function finance(array $routes = []): static
    {
        return $this->signedIn($routes, ['permissions' => ['export_data']]);
    }

    public function test_the_page_proposes_the_current_month(): void
    {
        $this->travelTo('2026-12-17 10:00');
        $this->finance()->get('/')->assertRedirect('/exports');

        $this->get('/exports')->assertOk()->assertInertia(fn (Page $page) => $page->component('exports')
            ->where('from', '2026-12-01')->where('to', '2026-12-17'));
    }

    public function test_a_file_is_downloaded_with_a_clear_name(): void
    {
        $this->finance(['exports/credit?*' => Http::response('Date;Montant', 200, ['Content-Type' => 'text/csv; charset=UTF-8'])]);

        $this->get('/exports/credit?from=2026-12-01&to=2026-12-17')->assertOk()->assertContent('Date;Montant')
            ->assertHeader('Content-Type', 'text/csv; charset=UTF-8')
            ->assertDownload('express-credit-2026-12-01-2026-12-17.csv');
    }

    public function test_a_wrong_period_is_explained(): void
    {
        $this->finance()->get('/exports/credit?from=2026-12-17&to=2026-12-01')->assertRedirect('/exports')
            ->assertSessionHas('error', 'Choisissez une période d\'un an au plus, avec une date de début avant la date de fin.');
        $this->get('/exports/credit')->assertRedirect('/exports');
        $this->get('/exports/credit?from=2024-01-01&to=2026-12-01')->assertRedirect('/exports');
    }

    public function test_other_files_do_not_exist(): void
    {
        $this->finance()->get('/exports/staff?from=2026-12-01&to=2026-12-17')->assertNotFound();
    }
}
