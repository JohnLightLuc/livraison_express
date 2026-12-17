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

        $permissions = $request->attributes->get('staff')['permissions'];

        return match (true) {
            in_array('review_drivers', $permissions, true) => to_route('drivers.index', ['status' => 'pending_review']),
            in_array('recharge_drivers', $permissions, true) => to_route('recharges.index'),
            in_array('block_clients', $permissions, true) => to_route('clients.index'),
            in_array('view_orders', $permissions, true) => to_route('orders.index'),
            in_array('manage_pricing', $permissions, true) => to_route('settings'),
            in_array('export_data', $permissions, true) => to_route('exports'),
            default => Inertia::render('home'),
        };
    }
}
