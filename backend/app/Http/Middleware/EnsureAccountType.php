<?php

namespace App\Http\Middleware;

use App\Enums\AccountType;
use App\Exceptions\DomainException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureAccountType
{
    public function handle(Request $request, Closure $next, string $type): Response
    {
        if ($request->user()->account_type !== AccountType::from($type)) {
            throw new DomainException('wrong_account_type', "Cette action n'est pas disponible pour ce type de compte.", 403);
        }

        return $next($request);
    }
}
