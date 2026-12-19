<?php

namespace App\Exceptions;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use RuntimeException;

/** L'API ne reconnaît plus la session : inactivité, accès retiré ou mot de passe changé ailleurs. */
class SessionEnded extends RuntimeException
{
    public function render(Request $request): RedirectResponse
    {
        $request->session()->invalidate();
        Inertia::clearHistory();

        return to_route('login')->with('error', 'Votre session est fermée. Reconnectez-vous.');
    }

    public function report(): bool
    {
        return true;
    }
}
