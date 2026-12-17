<?php

namespace Tests\Feature;

use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use Tests\TestCase;

class LoginTest extends TestCase
{
    public function test_visitors_are_sent_to_the_login_page(): void
    {
        foreach (['/', '/livreurs', '/livreurs/1', '/livreurs/1/documents/identity', '/mot-de-passe'] as $url) {
            $this->get($url)->assertRedirect('/connexion');
        }
        $this->get('/connexion')->assertOk()->assertInertia(fn (Page $page) => $page->component('login'));
    }

    public function test_the_password_leads_to_the_code_step(): void
    {
        $this->api(['auth/login' => Http::response(['step' => 'code', 'challenge' => 'defi-secret'])]);

        $this->post('/connexion', ['email' => 'chef@express.ci', 'password' => 'secret'])->assertRedirect('/connexion/code');

        $this->assertApiCalled('POST', 'auth/login', ['email' => 'chef@express.ci', 'password' => 'secret']);
        $this->get('/connexion/code')
            ->assertInertia(fn (Page $page) => $page->component('login-code')->where('setup', null))
            ->assertDontSee('defi-secret');
        $this->get('/livreurs')->assertRedirect('/connexion');
    }

    public function test_the_first_login_shows_a_qr_code(): void
    {
        $this->api(['auth/login' => Http::response([
            'step' => 'setup', 'challenge' => 'defi', 'secret' => 'JBSWY3DPEHPK3PXP',
            'otpauth_url' => 'otpauth://totp/Express:chef?secret=JBSWY3DPEHPK3PXP',
        ])]);
        $this->post('/connexion', ['email' => 'chef@express.ci', 'password' => 'secret']);

        $this->get('/connexion/code')->assertInertia(fn (Page $page) => $page
            ->where('setup.secret', 'JBSWY3DPEHPK3PXP')
            ->where('setup.qr_code', fn (string $image) => str_starts_with($image, 'data:image/svg+xml;base64,')));
    }

    public function test_the_code_opens_the_session_without_showing_the_token(): void
    {
        $this->api([
            'auth/verify' => Http::response(['token' => '1|jeton-secret', 'staff' => $this->staff()]),
            'me' => Http::response(['data' => $this->staff(['permissions' => []])]),
        ]);
        $this->withSession(['login' => ['step' => 'code', 'challenge' => 'defi']]);
        $before = session()->getId();

        $this->post('/connexion/code', ['code' => '123456'])->assertRedirect('/')
            ->assertSessionHas('api_token', '1|jeton-secret')->assertSessionMissing('login');

        $this->assertNotSame($before, session()->getId());
        $this->assertApiCalled('POST', 'auth/verify', ['challenge' => 'defi', 'code' => '123456']);
        $this->get('/')->assertOk()->assertDontSee('jeton-secret');
        Http::assertSent(fn (Request $request) => str_ends_with($request->url(), '/me') && $request->hasHeader('Authorization', 'Bearer 1|jeton-secret'));
    }

    public function test_errors_are_shown_on_the_form(): void
    {
        $this->api([
            'auth/login' => Http::sequence()
                ->push(['message' => 'x', 'errors' => ['email' => ['Adresse ou mot de passe incorrect.']]], 422)
                ->push(['code' => 'login_throttled', 'message' => 'Trop de tentatives. Réessayez plus tard.', 'retry_after' => 600], 429),
            'auth/verify' => Http::response(['message' => 'x', 'errors' => ['code' => ['Code incorrect ou expiré.']]], 422),
        ]);

        $this->from('/connexion')->post('/connexion', ['email' => 'a@b.ci', 'password' => 'x'])
            ->assertRedirect('/connexion')->assertSessionHasErrors(['email' => 'Adresse ou mot de passe incorrect.']);
        $this->from('/connexion')->post('/connexion', ['email' => 'a@b.ci', 'password' => 'x'])
            ->assertRedirect('/connexion')->assertSessionHas('error', 'Trop de tentatives. Réessayez plus tard.');
        $this->withSession(['login' => ['step' => 'code', 'challenge' => 'defi']])
            ->from('/connexion/code')->post('/connexion/code', ['code' => '000000'])
            ->assertRedirect('/connexion/code')->assertSessionHasErrors('code')->assertSessionHas('login');
    }

    public function test_an_expired_attempt_restarts_from_the_password(): void
    {
        $this->get('/connexion/code')->assertRedirect('/connexion');
        $this->api(['auth/verify' => Http::response(['message' => 'x', 'errors' => ['challenge' => ['Connexion expirée. Recommencez.']]], 422)]);

        $this->withSession(['login' => ['step' => 'code', 'challenge' => 'defi']])->post('/connexion/code', ['code' => '123456'])
            ->assertRedirect('/connexion')->assertSessionHas('error', 'Connexion expirée. Recommencez.')->assertSessionMissing('login');
    }

    public function test_a_temporary_password_must_be_changed_first(): void
    {
        $this->signedIn(['auth/password' => Http::response(status: 204)], ['must_change_password' => true]);

        $this->get('/')->assertRedirect('/mot-de-passe');
        $this->get('/livreurs')->assertRedirect('/mot-de-passe');
        $this->get('/mot-de-passe')->assertInertia(fn (Page $page) => $page->component('password')->where('auth.staff.must_change_password', true));
        $data = ['current_password' => 'ancien', 'password' => 'mot-de-passe-solide', 'password_confirmation' => 'mot-de-passe-solide'];
        $this->put('/mot-de-passe', $data)->assertRedirect('/')->assertSessionHas('success');
        $this->assertApiCalled('PUT', 'auth/password', $data);
    }

    public function test_logout_closes_both_sessions(): void
    {
        $this->signedIn(['auth/token' => Http::response(status: 204)]);

        $this->delete('/connexion')->assertRedirect('/connexion')->assertSessionMissing('api_token');

        $this->assertApiCalled('DELETE', 'auth/token');
    }

    public function test_logout_works_even_if_the_api_is_down(): void
    {
        $this->signedIn(['auth/token' => Http::failedConnection()]);

        $this->delete('/connexion')->assertRedirect('/connexion')->assertSessionMissing('api_token');
    }

    public function test_an_expired_session_returns_to_the_login_page(): void
    {
        $this->api(['me' => Http::response(['message' => 'Unauthenticated.'], 401)]);

        $this->withSession(['api_token' => 'expire'])->get('/livreurs')
            ->assertRedirect('/connexion')->assertSessionMissing('api_token')
            ->assertSessionHas('error', 'Votre session est fermée. Reconnectez-vous.');
    }

    public function test_the_api_receives_the_address_of_the_staff_member(): void
    {
        $this->api(['auth/login' => Http::response(['step' => 'code', 'challenge' => 'defi'])]);

        // Une adresse annoncée par le navigateur lui-même n'est pas crue.
        $this->withServerVariables(['REMOTE_ADDR' => '41.66.1.2'])->withHeader('X-Forwarded-For', '6.6.6.6')
            ->post('/connexion', ['email' => 'a@b.ci', 'password' => 'x']);

        Http::assertSent(fn (Request $request) => $request->header('X-Forwarded-For') === ['41.66.1.2']);
    }

    public function test_pages_are_neither_cached_nor_framed(): void
    {
        $response = $this->get('/connexion')->assertHeader('X-Frame-Options', 'DENY')->assertHeader('X-Content-Type-Options', 'nosniff');

        $this->assertStringContainsString('no-store', $response->headers->get('Cache-Control'));
    }
}
