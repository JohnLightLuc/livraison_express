<?php

namespace App\Http\Middleware;

use App\Exceptions\DomainException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsurePasswordChanged
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()->must_change_password) {
            throw new DomainException('password_change_required', 'Choisissez votre mot de passe avant de continuer.', 403);
        }

        return $next($request);
    }
}
