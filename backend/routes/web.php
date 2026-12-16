<?php

use App\Http\Controllers\Web\TrackingController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::middleware('throttle:30,1')->group(function () {
    Route::get('suivi/{token}', [TrackingController::class, 'show'])->name('tracking');
    Route::post('suivi/{token}/recu', [TrackingController::class, 'confirm'])->name('tracking.confirm');
    Route::post('suivi/{token}/probleme', [TrackingController::class, 'report'])->name('tracking.report');
});
