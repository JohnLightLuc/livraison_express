<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\QuoteRequest;
use App\Http\Resources\QuoteResource;
use App\Services\Pricing\QuoteService;

class QuoteController extends Controller
{
    public function store(QuoteRequest $request, QuoteService $quotes): QuoteResource
    {
        return QuoteResource::make($quotes->create(
            $request->user(),
            $request->coordinates('pickup'),
            $request->coordinates('dropoff'),
            $request->vehicle(),
        ));
    }
}
