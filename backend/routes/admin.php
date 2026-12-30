<?php

use App\Http\Controllers\Api\V1\Admin\AccountActivityController;
use App\Http\Controllers\Api\V1\Admin\AccountController;
use App\Http\Controllers\Api\V1\Admin\AuditLogController;
use App\Http\Controllers\Api\V1\Admin\DisputeController;
use App\Http\Controllers\Api\V1\Admin\ExportController;
use App\Http\Controllers\Api\V1\Admin\OrderController;
use App\Http\Controllers\Api\V1\Admin\RechargeController;
use App\Http\Controllers\Api\V1\Admin\RoleController;
use App\Http\Controllers\Api\V1\Admin\SessionController;
use App\Http\Controllers\Api\V1\Admin\SettingController;
use App\Http\Controllers\Api\V1\Admin\StaffController;
use App\Services\DataExport;
use App\Support\SettingsCatalog;
use Illuminate\Support\Facades\Route;

/*
 * Back-office (/api/v1/admin). Le garde "staff" refuse les jetons des applications mobiles, et inversement.
 * Chaque route protégée porte sa permission (docs/REGLES.md, section 12).
 */
Route::middleware('throttle:staff-login')->group(function () {
    Route::post('auth/login', [SessionController::class, 'login']);
    Route::post('auth/verify', [SessionController::class, 'verify']);
});

Route::middleware('auth:staff')->group(function () {
    Route::get('me', [SessionController::class, 'show']);
    Route::put('auth/password', [SessionController::class, 'changePassword'])->middleware('throttle:staff-login');
    Route::delete('auth/token', [SessionController::class, 'logout']);

    Route::middleware('password-changed')->group(function () {
        Route::middleware('permission:manage_team')->group(function () {
            Route::get('staff', [StaffController::class, 'index']);
            Route::post('staff', [StaffController::class, 'store']);
            Route::patch('staff/{staff}', [StaffController::class, 'update'])->whereNumber('staff');
            Route::post('staff/{staff}/reset', [StaffController::class, 'resetAccess'])->whereNumber('staff');
            Route::get('roles', [RoleController::class, 'index']);
            Route::put('roles/{role}', [RoleController::class, 'update']);
        });

        Route::prefix('settings')->middleware('permission:manage_pricing')->group(function () {
            Route::get('/', [SettingController::class, 'index']);
            Route::put('/', [SettingController::class, 'update']);
            Route::post('simulate', [SettingController::class, 'simulate']);
        });

        Route::prefix('contacts')->middleware('permission:manage_pricing')->group(function () {
            Route::get('/', [SettingController::class, 'index'])->defaults('scope', SettingsCatalog::CONTACTS);
            Route::put('/', [SettingController::class, 'update'])->defaults('scope', SettingsCatalog::CONTACTS);
        });

        Route::get('exports/{type}', ExportController::class)->whereIn('type', DataExport::TYPES)->middleware('permission:export_data');

        Route::get('audit-logs', AuditLogController::class)->middleware('permission:view_security');

        Route::prefix('drivers')->middleware('permission:review_drivers')->whereNumber('id')->group(function () {
            Route::get('/', [AccountController::class, 'drivers']);
            Route::get('{id}', [AccountController::class, 'showDriver']);
            Route::get('{id}/transactions', [AccountActivityController::class, 'transactions']);
            Route::get('{id}/deliveries', [AccountActivityController::class, 'driverDeliveries'])->middleware('permission:view_orders');
            Route::get('{id}/documents/{type}', [AccountController::class, 'document']);
            Route::post('{id}/documents/{type}/approve', [AccountController::class, 'approveDocument']);
            Route::post('{id}/documents/{type}/reject', [AccountController::class, 'rejectDocument']);
            Route::post('{id}/block', [AccountController::class, 'blockDriver']);
            Route::post('{id}/unblock', [AccountController::class, 'unblockDriver']);
        });

        Route::prefix('clients')->middleware('permission:block_clients')->whereNumber('id')->group(function () {
            Route::get('/', [AccountController::class, 'clients']);
            Route::get('{id}', [AccountController::class, 'showClient']);
            Route::get('{id}/deliveries', [AccountActivityController::class, 'clientDeliveries'])->middleware('permission:view_orders');
            Route::post('{id}/block', [AccountController::class, 'blockClient']);
            Route::post('{id}/unblock', [AccountController::class, 'unblockClient']);
        });

        Route::prefix('deliveries')->middleware('permission:view_orders')->whereUlid('id')->group(function () {
            Route::get('/', [OrderController::class, 'index']);
            Route::get('{id}', [OrderController::class, 'show']);
            Route::get('{id}/photos/{photo}', [OrderController::class, 'photo'])->whereIn('photo', ['pickup', 'delivery']);
        });

        Route::prefix('disputes')->middleware('permission:resolve_disputes')->group(function () {
            Route::get('/', [DisputeController::class, 'index']);
            Route::post('{id}/resolve', [DisputeController::class, 'resolve'])->whereNumber('id');
        });

        Route::post('recharges/{id}/correct', [RechargeController::class, 'correct'])
            ->whereNumber('id')->middleware('permission:correct_recharges');

        Route::prefix('recharges')->middleware('permission:recharge_drivers')->group(function () {
            Route::get('/', [RechargeController::class, 'index']);
            Route::post('/', [RechargeController::class, 'store']);
            Route::get('driver/{code}', [RechargeController::class, 'driver']);
        });
    });
});
