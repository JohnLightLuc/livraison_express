<?php

use App\Http\Controllers\Web\PaymentPageController;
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

Route::middleware('throttle:60,1')->whereUuid('payment')->group(function () {
    Route::get('paiement/{payment}', [PaymentPageController::class, 'show'])->name('payment.show');
    Route::post('paiement/{payment}', [PaymentPageController::class, 'simulate'])->name('payment.simulate');
});
