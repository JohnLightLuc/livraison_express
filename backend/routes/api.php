<?php

use App\Http\Controllers\Api\V1\AccountController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\ClientDeliveryController;
use App\Http\Controllers\Api\V1\DriverController;
use App\Http\Controllers\Api\V1\DriverDeliveryController;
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

        Route::prefix('client/deliveries')->middleware(['account:client', 'active'])->group(function () {
            Route::get('/', [ClientDeliveryController::class, 'index']);
            Route::post('/', [ClientDeliveryController::class, 'store']);
            Route::get('{delivery}', [ClientDeliveryController::class, 'show']);
            Route::post('{delivery}/offers/{offer}/accept', [ClientDeliveryController::class, 'choose'])->whereNumber('offer');
            Route::post('{delivery}/cancel', [ClientDeliveryController::class, 'cancel']);
        });

        Route::prefix('driver')->middleware(['account:driver', 'active'])->group(function () {
            Route::put('availability', [DriverDeliveryController::class, 'updateAvailability']);
            Route::put('location', [DriverDeliveryController::class, 'updateLocation']);
            Route::get('requests', [DriverDeliveryController::class, 'requests']);
            Route::post('requests/{delivery}/offers', [DriverDeliveryController::class, 'offer']);
            Route::get('deliveries', [DriverDeliveryController::class, 'index']);
            Route::post('deliveries/{delivery}/cancel', [DriverDeliveryController::class, 'cancel']);
        });

        Route::prefix('driver')->middleware('account:driver')->group(function () {
            Route::put('profile', [DriverController::class, 'updateProfile'])->middleware('not-blocked');
            Route::post('submission', [DriverController::class, 'submit'])->middleware('not-blocked');

            // Un livreur bloqué pour document expiré doit pouvoir le renvoyer : le service vérifie le motif.
            Route::post('documents/{type}', [DriverController::class, 'storeDocument']);
        });
    });
});
