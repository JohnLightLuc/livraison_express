<?php

namespace Tests\Feature;

use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Inertia\Testing\AssertableInertia as Page;
use Tests\TestCase;

class RechargesTest extends TestCase
{
    private const DRIVER = ['code' => 'KY-0727', 'name' => 'Yao K.', 'status' => 'active', 'balance' => 500];

    private const RECHARGE = [
        'id' => 9, 'amount' => 10000, 'bonus' => 1000, 'driver' => ['code' => 'KY-0727', 'name' => 'Yao K.'],
        'staff' => 'Yves Tano', 'deposit_reference' => 'MP2612.1030', 'payment_method' => null, 'created_at' => '2026-12-17T10:00:00+00:00', 'correction' => null,
    ];

    private function recharging(array $routes = []): static
    {
        return $this->signedIn([
            'recharges?page=*' => Http::response(['data' => [self::RECHARGE], 'current_page' => 1, 'last_page' => 1, 'total' => 1]),
            'recharges/driver/KY-0727' => Http::response(['data' => self::DRIVER]),
            ...$routes,
        ], ['permissions' => ['recharge_drivers']]);
    }

    /** @return list<string> */
    private function sentReferences(): array
    {
        return Http::recorded(fn (Request $request) => $request->method() === 'POST')->map(fn (array $call) => $call[0]['reference'])->values()->all();
    }

    public function test_finance_starts_on_the_recharges(): void
    {
        $this->recharging()->get('/')->assertRedirect('/recharges');
        $this->get('/recharges')->assertOk()->assertInertia(fn (Page $page) => $page->component('recharges')
            ->where('driver', null)->where('recharges.0.id', 9)->where('pagination.total', 1));
    }

    public function test_the_driver_is_shown_before_payment(): void
    {
        $this->recharging()->get('/recharges?code=ky-0727%20')
            ->assertInertia(fn (Page $page) => $page->where('driver.name', 'Yao K.')->where('code', 'KY-0727')->where('not_found', false));
    }

    public function test_an_unknown_code_is_explained_on_the_page(): void
    {
        $this->recharging(['recharges/driver/*' => Http::response(['message' => 'x'], 404)]);

        $this->get('/recharges?code=ZZ-1')->assertOk()->assertInertia(fn (Page $page) => $page->where('driver', null)->where('not_found', true));
        $this->get('/recharges?code=../x')->assertOk()->assertInertia(fn (Page $page) => $page->where('not_found', true));
    }

    public function test_a_recharge_is_saved(): void
    {
        $this->recharging(['recharges' => Http::response(['data' => [...self::RECHARGE, 'balance' => 11500]], 201)]);
        $this->get('/recharges?code=KY-0727');

        $this->post('/recharges', ['code' => 'KY-0727', 'amount' => 10000, 'deposit_reference' => 'MP2612.1030'])->assertRedirect('/recharges')
            ->assertSessionHas('success', 'Yao K. : recharge de 10 000 F enregistrée (+ 1 000 F offerts). Nouveau crédit : 11 500 F.');
        Http::assertSent(fn (Request $request) => $request->method() === 'POST' && $request['code'] === 'KY-0727' && $request['amount'] === 10000
            && $request['deposit_reference'] === 'MP2612.1030');
    }

    public function test_a_retry_after_a_cut_keeps_the_same_reference(): void
    {
        $this->recharging(['recharges' => Http::sequence()->pushFailedConnection()
            ->push(['code' => 'reference_reused', 'message' => 'x'], 409)
            ->push(['data' => [...self::RECHARGE, 'balance' => 11500]], 200)
            ->push(['data' => [...self::RECHARGE, 'balance' => 22500]], 201)]);
        $send = fn () => $this->from('/recharges?code=KY-0727')->post('/recharges', ['code' => 'KY-0727', 'amount' => 10000]);

        $send()->assertRedirect('/recharges?code=KY-0727')->assertSessionHas('error');
        // Servir un autre livreur entre-temps ne fait pas oublier la recharge en attente.
        $this->post('/recharges', ['code' => 'ZZ-0001', 'amount' => 500]);
        $send()->assertSessionHas('success', fn (string $message) => str_contains($message, 'déjà enregistrée') && str_contains($message, 'Rien n\'a été ajouté'));
        $send();

        [$first, , $second, $third] = $this->sentReferences();
        $this->assertSame($first, $second);
        $this->assertNotSame($second, $third);
    }

    public function test_a_deposit_already_credited_is_explained(): void
    {
        $this->recharging(['recharges' => Http::response(['code' => 'deposit_reused', 'message' => 'Ce dépôt a déjà été crédité.'], 409)]);

        $this->from('/recharges?code=KY-0727')->post('/recharges', ['code' => 'KY-0727', 'amount' => 5000, 'deposit_reference' => 'MP1'])
            ->assertRedirect('/recharges?code=KY-0727')->assertSessionHas('error', 'Ce dépôt a déjà été crédité.');
    }

    public function test_another_amount_after_a_cut_is_explained(): void
    {
        $this->recharging(['recharges' => Http::response(['code' => 'reference_reused', 'message' => 'x'], 409)]);
        $send = fn () => $this->from('/recharges?code=KY-0727')->post('/recharges', ['code' => 'KY-0727', 'amount' => 5000]);

        $send()->assertRedirect('/recharges?code=KY-0727')->assertSessionHas('error', fn (string $message) => str_contains($message, 'historique'));
        $send();

        $this->assertCount(2, array_unique($this->sentReferences()));
    }

    public function test_a_recharge_is_cancelled_with_a_reason(): void
    {
        $this->recharging(['recharges/9/correct' => Http::response(['data' => [...self::RECHARGE, 'balance' => -500]])]);

        $this->from('/recharges')->post('/recharges/9/annuler', ['reason' => 'Un zéro de trop'])->assertRedirect('/recharges')
            ->assertSessionHas('success', 'Yao K. : recharge de 10 000 F annulée. Nouveau crédit : -500 F.');
        $this->assertApiCalled('POST', 'recharges/9/correct', ['reason' => 'Un zéro de trop']);
    }
}
