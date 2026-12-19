<?php

namespace App\Http\Controllers;

use App\Services\ExpressApi;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

/** Journal des actions de l'équipe, en lecture seule. */
class LogController extends Controller
{
    public function __invoke(Request $request, ExpressApi $api): Response
    {
        $filters = [
            'action' => $this->matching($request, 'action', '/^[a-z_.]{1,50}$/'),
            'from' => $this->date($request, 'from'),
            'to' => $this->date($request, 'to'),
        ];
        [$logs, $pagination, $list] = $api->page('audit-logs', array_filter($filters));

        return Inertia::render('log', ['actions' => $list['actions'], ...compact('logs', 'filters', 'pagination')]);
    }
}
