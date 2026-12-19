<?php

namespace App\Contracts;

use App\Services\Routing\Route;
use App\Support\Coordinates;

interface RouteProvider
{
    public function route(Coordinates $from, Coordinates $to): Route;
}
