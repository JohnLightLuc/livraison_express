<?php

namespace App\Http\Controllers;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class HomeController extends Controller
{
    public function __invoke(Request $request): Response|RedirectResponse
    {
        $request->session()->reflash();

        return in_array('review_drivers', $request->attributes->get('staff')['permissions'], true)
            ? to_route('drivers.index', ['status' => 'pending_review'])
            : Inertia::render('home');
    }
}
