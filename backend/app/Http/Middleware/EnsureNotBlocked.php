<?php

namespace App\Http\Middleware;

use App\Exceptions\DomainException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureNotBlocked
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()->isBlocked()) {
            throw new DomainException('account_blocked', 'Votre compte est bloqué.', 403);
        }

        return $next($request);
    }
}
