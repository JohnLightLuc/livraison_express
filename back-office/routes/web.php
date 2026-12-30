<?php

use App\Http\Controllers\ClientController;
use App\Http\Controllers\ContactController;
use App\Http\Controllers\DriverController;
use App\Http\Controllers\ExportController;
use App\Http\Controllers\HomeController;
use App\Http\Controllers\LogController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\RechargeController;
use App\Http\Controllers\SessionController;
use App\Http\Controllers\SettingController;
use App\Http\Controllers\TeamController;
use Illuminate\Support\Facades\Route;

Route::controller(SessionController::class)->group(function () {
    Route::get('connexion', 'create')->name('login');
    Route::post('connexion', 'store');
    Route::delete('connexion', 'destroy')->name('logout');
    Route::get('connexion/code', 'code')->name('login.code');
    Route::post('connexion/code', 'verify');
});

Route::middleware('signed-in')->group(function () {
    Route::get('/', HomeController::class)->name('home');
    Route::get('mot-de-passe', [SessionController::class, 'editPassword'])->name('password.edit');
    Route::put('mot-de-passe', [SessionController::class, 'updatePassword'])->name('password.update');

    Route::controller(DriverController::class)->prefix('livreurs')->name('drivers.')
        ->where(['id' => '[0-9]{1,18}', 'type' => 'identity|license|registration|insurance|photo'])
        ->group(function () {
            Route::get('/', 'index')->name('index');
            Route::get('{id}', 'show')->name('show');
            Route::get('{id}/credit', 'credit')->name('credit');
            Route::get('{id}/courses', 'deliveries')->name('deliveries');
            Route::get('{id}/documents/{type}', 'document')->name('document');
            Route::post('{id}/documents/{type}/valider', 'approve');
            Route::post('{id}/documents/{type}/refuser', 'reject');
            Route::post('{id}/bloquer', 'block');
            Route::post('{id}/debloquer', 'unblock');
        });

    Route::controller(ClientController::class)->prefix('clients')->name('clients.')->where(['id' => '[0-9]{1,18}'])->group(function () {
        Route::get('/', 'index')->name('index');
        Route::get('{id}', 'show')->name('show');
        Route::post('{id}/bloquer', 'block');
        Route::post('{id}/debloquer', 'unblock');
    });

    Route::controller(OrderController::class)->group(function () {
        Route::get('commandes', 'index')->name('orders.index');
        Route::get('commandes/{id}', 'show')->whereUlid('id')->name('orders.show');
        Route::get('commandes/{id}/photos/{photo}', 'photoOf')->whereUlid('id')->whereIn('photo', ['pickup', 'delivery']);
        Route::get('litiges', 'disputes')->name('disputes');
        Route::post('litiges/{id}/resoudre', 'resolve')->where('id', '[0-9]{1,18}');
    });

    Route::controller(SettingController::class)->prefix('tarifs')->group(function () {
        Route::get('/', 'index')->name('settings');
        Route::put('/', 'update');
        Route::post('simuler', 'simulate');
    });

    Route::controller(ContactController::class)->prefix('contacts')->group(function () {
        Route::get('/', 'index')->name('contacts');
        Route::put('/', 'update');
    });

    Route::get('exports', [ExportController::class, 'index'])->name('exports');
    Route::get('exports/{type}', [ExportController::class, 'download'])->whereIn('type', ['deliveries', 'credit', 'drivers', 'clients']);

    Route::controller(TeamController::class)->prefix('equipe')->name('team.')->where(['id' => '[0-9]{1,18}', 'role' => '[a-z]+'])->group(function () {
        Route::get('/', 'index')->name('index');
        Route::post('/', 'store');
        Route::get('roles', 'roles')->name('roles');
        Route::put('roles/{role}', 'updateRole');
        Route::patch('{id}', 'update');
        Route::post('{id}/reinitialiser', 'reset');
    });
    Route::get('journal', LogController::class)->name('log');

    Route::controller(RechargeController::class)->prefix('recharges')->name('recharges.')->group(function () {
        Route::get('/', 'index')->name('index');
        Route::post('/', 'store');
        Route::post('{id}/annuler', 'cancel')->where('id', '[0-9]{1,18}');
    });
});
