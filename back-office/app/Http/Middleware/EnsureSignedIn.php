<?php

namespace App\Http\Middleware;

use App\Services\ExpressApi;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Relit le membre à chaque page : un droit ou un accès retiré a un effet immédiat. */
class EnsureSignedIn
{
    public function __construct(private ExpressApi $api) {}

    public function handle(Request $request, Closure $next): Response
    {
        if (! $request->session()->has('api_token')) {
            return to_route('login');
        }

        $staff = $this->api->get('me')->json('data');
        if ($staff['must_change_password'] && ! $request->routeIs('password.*')) {
            return to_route('password.edit');
        }
        $request->attributes->set('staff', $staff);

        return $next($request);
    }
}
