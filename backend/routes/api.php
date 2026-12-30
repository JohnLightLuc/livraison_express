<?php

use App\Http\Controllers\Api\V1\AccountController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\ClientConfigController;
use App\Http\Controllers\Api\V1\ClientDeliveryController;
use App\Http\Controllers\Api\V1\DeviceController;
use App\Http\Controllers\Api\V1\DriverController;
use App\Http\Controllers\Api\V1\DriverDeliveryController;
use App\Http\Controllers\Api\V1\JekoWebhookController;
use App\Http\Controllers\Api\V1\PaymentController;
use App\Http\Controllers\Api\V1\PlaceController;
use App\Http\Controllers\Api\V1\QuoteController;
use App\Http\Controllers\Api\V1\WalletController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::prefix('admin')->group(__DIR__.'/admin.php');

    Route::middleware('throttle:otp')->group(function () {
        Route::post('auth/otp', [AuthController::class, 'sendCode']);
        Route::post('auth/otp/verify', [AuthController::class, 'verifyCode']);
    });

    Route::post('webhooks/jeko', JekoWebhookController::class);

    Route::get('client/config', ClientConfigController::class);
    Route::get('driver/config', [DriverController::class, 'config']);
    Route::get('driver/options', [DriverController::class, 'options']);

    Route::middleware('auth:sanctum')->group(function () {
        Route::delete('auth/token', [AuthController::class, 'logout']);
        Route::get('me', [AccountController::class, 'show']);
        Route::put('devices', [DeviceController::class, 'store']);
        Route::delete('devices', [DeviceController::class, 'destroy']);

        Route::put('client/profile', [AccountController::class, 'updateClient'])
            ->middleware(['account:client', 'not-blocked']);

        Route::post('client/quotes', [QuoteController::class, 'store'])
            ->middleware(['account:client', 'active', 'throttle:quotes']);

        Route::prefix('client/places')->middleware(['account:client', 'active', 'throttle:places'])->group(function () {
            Route::get('/', [PlaceController::class, 'index']);
            Route::get('reverse', [PlaceController::class, 'reverse']);
            Route::get('{place}', [PlaceController::class, 'show'])->where('place', '[A-Za-z0-9:_-]+');
        });

        // Un compte bloqué ne commence rien de nouveau, mais peut suivre et terminer ses courses en cours.
        Route::prefix('client/deliveries')->middleware('account:client')->group(function () {
            Route::get('/', [ClientDeliveryController::class, 'index']);
            Route::get('{delivery}', [ClientDeliveryController::class, 'show']);
            Route::post('{delivery}/cancel', [ClientDeliveryController::class, 'cancel']);
            Route::post('{delivery}/dispute', [ClientDeliveryController::class, 'dispute']);
            Route::post('{delivery}/rating', [ClientDeliveryController::class, 'rate']);
            Route::get('{delivery}/photos/{photo}', [ClientDeliveryController::class, 'photo'])->whereIn('photo', ['pickup', 'delivery']);

            Route::middleware('active')->group(function () {
                Route::post('/', [ClientDeliveryController::class, 'store']);
                Route::post('{delivery}/offers/{offer}/accept', [ClientDeliveryController::class, 'choose'])->whereNumber('offer');
            });
        });

        Route::prefix('driver/deliveries')->middleware('account:driver')->group(function () {
            Route::get('/', [DriverDeliveryController::class, 'index']);
            Route::get('{delivery}', [DriverDeliveryController::class, 'show']);
            Route::post('{delivery}/rating', [DriverDeliveryController::class, 'rate']);
            Route::post('{delivery}/start', [DriverDeliveryController::class, 'start']);
            Route::post('{delivery}/pickup', [DriverDeliveryController::class, 'pickUp']);
            Route::post('{delivery}/depart', [DriverDeliveryController::class, 'depart']);
            Route::post('{delivery}/deliver', [DriverDeliveryController::class, 'deliver']);
            Route::post('{delivery}/cancel', [DriverDeliveryController::class, 'cancel']);
            Route::post('{delivery}/dispute', [DriverDeliveryController::class, 'dispute']);
        });

        Route::prefix('driver')->middleware(['account:driver', 'active'])->group(function () {
            Route::put('availability', [DriverDeliveryController::class, 'updateAvailability']);
            Route::put('location', [DriverDeliveryController::class, 'updateLocation'])->withoutMiddleware('active');
            Route::get('requests', [DriverDeliveryController::class, 'requests']);
            Route::post('requests/{delivery}/offers', [DriverDeliveryController::class, 'offer']);
        });

        Route::prefix('driver')->middleware('account:driver')->group(function () {
            Route::get('wallet', [WalletController::class, 'show']);
            Route::get('wallet/transactions', [WalletController::class, 'transactions']);
            Route::post('payments', [PaymentController::class, 'store'])->middleware(['active', 'throttle:payments']);
            Route::get('payments/{payment}', [PaymentController::class, 'show'])->whereUuid('payment');
            Route::put('profile', [DriverController::class, 'updateProfile'])->middleware('not-blocked');
            Route::post('submission', [DriverController::class, 'submit'])->middleware('not-blocked');

            // Un livreur bloqué pour document expiré doit pouvoir le renvoyer : le service vérifie le motif.
            Route::post('documents/{type}', [DriverController::class, 'storeDocument']);
        });
    });
});
