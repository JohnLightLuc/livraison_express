<?php

namespace App\Providers;

use App\Contracts\RouteProvider;
use App\Contracts\SmsSender;
use App\Models\Dispute;
use App\Models\DriverDocument;
use App\Models\User;
use App\Services\Routing\EstimatedRouteProvider;
use App\Services\Routing\GoogleRouteProvider;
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

        $this->app->bind(RouteProvider::class, function () {
            $estimate = $this->app->make(EstimatedRouteProvider::class);

            return match ($driver = config('express.maps.driver')) {
                'estimate' => $estimate,
                'google' => new GoogleRouteProvider(
                    config('express.maps.google_key') ?: throw new RuntimeException('GOOGLE_MAPS_KEY est vide'),
                    $estimate,
                ),
                default => throw new RuntimeException("Fournisseur de carte inconnu : {$driver}"),
            };
        });
    }

    public function boot(): void
    {
        // Noms stables enregistrés en base (audit, jetons), indépendants des classes PHP.
        Relation::enforceMorphMap([
            'user' => User::class,
            'driver_document' => DriverDocument::class,
            'dispute' => Dispute::class,
        ]);

        RateLimiter::for('otp', fn (Request $request) => Limit::perMinute(30)->by($request->ip()));
        RateLimiter::for('places', fn (Request $request) => Limit::perMinute(90)->by($request->user()->id));
        RateLimiter::for('quotes', fn (Request $request) => Limit::perMinute(30)->by($request->user()->id));
    }
}
