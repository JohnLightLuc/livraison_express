<?php

namespace App\Http\Middleware;

use App\Enums\Permission;
use App\Exceptions\DomainException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsurePermission
{
    public function handle(Request $request, Closure $next, string $permission): Response
    {
        if (! $request->user()->allows(Permission::from($permission))) {
            throw new DomainException('permission_denied', "Vous n'avez pas la permission de faire cette action.", 403);
        }

        return $next($request);
    }
}
