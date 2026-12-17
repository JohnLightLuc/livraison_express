<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response as HttpResponse;
use Illuminate\Support\Facades\Date;
use Inertia\Inertia;
use Inertia\Response;

/** Fichiers CSV à ouvrir dans un tableur. Chaque téléchargement est inscrit au journal par l'API. */
class ExportController extends Controller
{
    private const MAX_DAYS = 366;

    /** Un an de commandes demande plus de temps qu'une page. */
    private const TIMEOUT_S = 120;

    public function index(): Response
    {
        return Inertia::render('exports', ['from' => now()->startOfMonth()->toDateString(), 'to' => now()->toDateString()]);
    }

    public function download(Request $request, ExpressApi $api, string $type): HttpResponse|RedirectResponse
    {
        $from = $this->date($request, 'from');
        $to = $this->date($request, 'to');
        if ($from === null || $to === null || $from > $to || Date::parse($from)->diffInDays($to) >= self::MAX_DAYS) {
            return to_route('exports')->with('error', 'Choisissez une période d\'un an au plus, avec une date de début avant la date de fin.');
        }

        $file = $api->get("exports/{$type}", compact('from', 'to'), self::TIMEOUT_S);
        $name = ['deliveries' => 'commandes', 'credit' => 'credit', 'drivers' => 'livreurs', 'clients' => 'clients'][$type];

        return response($file->body(), headers: [
            'Content-Type' => 'text/csv; charset=UTF-8',
            'Content-Disposition' => "attachment; filename=express-{$name}-{$from}-{$to}.csv",
        ]);
    }
}
