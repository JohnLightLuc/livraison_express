<?php

namespace App\Http\Middleware;

use App\Enums\AccountStatus;
use App\Exceptions\DomainException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureActive
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()->isBlocked()) {
            throw new DomainException('account_blocked', 'Votre compte est bloqué.', 403);
        }

        if ($request->user()->status !== AccountStatus::Active) {
            throw new DomainException('account_not_active', "Votre compte n'est pas encore actif.", 403);
        }

        return $next($request);
    }
}
