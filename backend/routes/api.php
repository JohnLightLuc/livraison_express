<?php

use App\Http\Controllers\Api\V1\AccountController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\DriverController;
use App\Http\Controllers\Api\V1\QuoteController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::middleware('throttle:otp')->group(function () {
        Route::post('auth/otp', [AuthController::class, 'sendCode']);
        Route::post('auth/otp/verify', [AuthController::class, 'verifyCode']);
    });

    Route::get('driver/options', [DriverController::class, 'options']);

    Route::middleware('auth:sanctum')->group(function () {
        Route::delete('auth/token', [AuthController::class, 'logout']);
        Route::get('me', [AccountController::class, 'show']);

        Route::put('client/profile', [AccountController::class, 'updateClient'])
            ->middleware(['account:client', 'not-blocked']);

        Route::post('client/quotes', [QuoteController::class, 'store'])
            ->middleware(['account:client', 'active', 'throttle:quotes']);

        Route::prefix('driver')->middleware('account:driver')->group(function () {
            Route::put('profile', [DriverController::class, 'updateProfile'])->middleware('not-blocked');
            Route::post('submission', [DriverController::class, 'submit'])->middleware('not-blocked');

            // Un livreur bloqué pour document expiré doit pouvoir le renvoyer : le service vérifie le motif.
            Route::post('documents/{type}', [DriverController::class, 'storeDocument']);
        });
    });
});
