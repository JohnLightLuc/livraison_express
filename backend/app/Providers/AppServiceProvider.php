<?php

namespace App\Providers;

use App\Contracts\SmsSender;
use App\Models\DriverDocument;
use App\Models\User;
use App\Services\Settings;
use App\Services\Sms\LogSmsSender;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Relations\Relation;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;
use RuntimeException;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->scoped(Settings::class);

        $this->app->bind(SmsSender::class, function () {
            $driver = config('express.sms.driver');

            // Le pilote "log" écrirait les codes de connexion dans les journaux de production.
            if ($driver !== 'log' || $this->app->isProduction()) {
                throw new RuntimeException("Pilote SMS non disponible : {$driver}");
            }

            return new LogSmsSender;
        });
    }

    public function boot(): void
    {
        // Noms stables enregistrés en base (audit, jetons), indépendants des classes PHP.
        Relation::enforceMorphMap([
            'user' => User::class,
            'driver_document' => DriverDocument::class,
        ]);

        RateLimiter::for('otp', fn (Request $request) => Limit::perMinute(30)->by($request->ip()));
    }
}
