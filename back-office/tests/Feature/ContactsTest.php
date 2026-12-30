<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use Tests\TestCase;

class ContactsTest extends TestCase
{
    private function pricing(array $routes = []): static
    {
        return $this->signedIn($routes, ['permissions' => ['manage_pricing']]);
    }

    public function test_contacts_have_their_own_page(): void
    {
        $this->pricing(['contacts' => Http::response(['data' => [['key' => 'contacts', 'label' => 'Contacts Express', 'settings' => []]]])]);

        $this->get('/contacts')->assertOk()->assertInertia(fn (Page $page) => $page->component('contacts')->where('groups.0.key', 'contacts'));
    }

    public function test_changes_are_saved(): void
    {
        $values = ['contact.phone' => '+2250700000000', 'contact.agency' => ''];
        $this->pricing(['contacts' => Http::response(['data' => []])])->put('/contacts', ['values' => $values])
            ->assertRedirect('/contacts')->assertSessionHas('success');

        $this->assertApiCalled('PUT', 'contacts', ['values' => ['contact.phone' => '+2250700000000', 'contact.agency' => null]]);
    }

    public function test_a_refused_contact_is_explained_next_to_its_field(): void
    {
        $this->pricing(['contacts' => Http::response(['message' => 'x', 'errors' => ['contact.email' => ['Entrez une adresse e-mail valide.']]], 422)])
            ->from('/contacts')->put('/contacts', ['values' => ['contact.email' => 'x']])->assertRedirect('/contacts')
            ->assertSessionHasErrors(['contact.email' => 'Entrez une adresse e-mail valide.']);
    }

    public function test_the_page_needs_the_pricing_permission(): void
    {
        $this->signedIn(['contacts' => Http::response(['message' => 'Accès refusé.'], 403)], ['permissions' => ['view_orders']])
            ->get('/contacts')->assertForbidden();
    }
}
