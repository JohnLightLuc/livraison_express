<?php

namespace Tests;

use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;

abstract class TestCase extends BaseTestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        $this->withoutVite();
        Http::preventStrayRequests();
    }

    /** Ouvre une session et simule les réponses de l'API. Les routes sont relatives à /api/v1/admin. */
    protected function signedIn(array $routes = [], array $staff = []): static
    {
        $this->api(['me' => Http::response(['data' => $this->staff($staff)]), ...$routes]);

        return $this->withSession(['api_token' => '1|jeton-secret']);
    }

    protected function api(array $routes): void
    {
        Http::fake(array_combine(
            array_map(fn (string $route) => "http://api.test/api/v1/admin/{$route}", array_keys($routes)),
            $routes,
        ));
    }

    protected function staff(array $values = []): array
    {
        return [
            'id' => 1, 'email' => 'chef@express.ci', 'last_name' => 'Tano', 'first_name' => 'Yves',
            'role' => 'admin', 'role_label' => 'Administrateur', 'permissions' => ['review_drivers', 'manage_team'],
            'active' => true, 'two_factor_enabled' => true, 'must_change_password' => false, ...$values,
        ];
    }

    protected function assertApiCalled(string $method, string $path, array $data = []): void
    {
        Http::assertSent(fn (Request $request) => $request->method() === $method
            && $request->url() === "http://api.test/api/v1/admin/{$path}"
            && $request->data() == $data);
    }
}
