<?php

namespace App\Providers;

use App\Contracts\PaymentGateway;
use App\Contracts\PushSender;
use App\Contracts\RouteProvider;
use App\Contracts\SmsSender;
use App\Events\DeliveryRequested;
use App\Events\DeliveryUpdated;
use App\Models\Dispute;
use App\Models\DriverDocument;
use App\Models\Staff;
use App\Models\User;
use App\Services\Payments\JekoGateway;
use App\Services\Payments\SimulatorGateway;
use App\Services\Push\DeliveryNotifier;
use App\Services\Push\FcmPushSender;
use App\Services\Push\LogPushSender;
use App\Services\Routing\EstimatedRouteProvider;
use App\Services\Routing\GoogleRouteProvider;
use App\Services\Settings;
use App\Services\Sms\LogSmsSender;
use App\Services\Staff\RolePermissions;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Relations\Relation;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;
use Laravel\Sanctum\PersonalAccessToken;
use Laravel\Sanctum\Sanctum;
use RuntimeException;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->scoped(Settings::class);
        $this->app->scoped(RolePermissions::class);

        $this->app->bind(SmsSender::class, function () {
            $driver = config('express.sms.driver');

            // Le pilote "log" écrirait les codes de connexion dans les journaux de production.
            if ($driver !== 'log' || $this->app->isProduction()) {
                throw new RuntimeException("Pilote SMS non disponible : {$driver}");
            }

            return new LogSmsSender;
        });

        $this->app->bind(PushSender::class, fn () => match ($driver = config('express.push.driver')) {
            'log' => new LogPushSender,
            'fcm' => FcmPushSender::fromConfig(config('express.push.firebase_credentials') ?: throw new RuntimeException('FIREBASE_CREDENTIALS est vide')),
            default => throw new RuntimeException("Pilote de notifications inconnu : {$driver}"),
        });

        $this->app->bind(PaymentGateway::class, fn () => match ($driver = config('express.payments.driver')) {
            JekoGateway::NAME => JekoGateway::fromConfig(config('express.payments.jeko')),
            SimulatorGateway::NAME => $this->app->isProduction()
                ? throw new RuntimeException('Le simulateur de paiement est interdit en production')
                : new SimulatorGateway,
            default => throw new RuntimeException("Pilote de paiement inconnu : {$driver}"),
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
            'staff' => Staff::class,
            'driver_document' => DriverDocument::class,
            'dispute' => Dispute::class,
        ]);

        // Une session du back-office se ferme après une période d'inactivité ou si l'accès est retiré.
        Sanctum::authenticateAccessTokensUsing(function (PersonalAccessToken $token, bool $isValid) {
            if (! $isValid || ! $token->tokenable instanceof Staff) {
                return $isValid;
            }

            return $token->tokenable->disabled_at === null
                && ($token->last_used_at ?? $token->created_at)->gt(now()->subMinutes($this->app->make(Settings::class)->get('staff_session_min')));
        });

        Event::listen(DeliveryRequested::class, [DeliveryNotifier::class, 'requested']);
        Event::listen(DeliveryUpdated::class, [DeliveryNotifier::class, 'updated']);

        RateLimiter::for('staff-login', fn (Request $request) => Limit::perMinute(30)->by($request->ip()));
        RateLimiter::for('otp', fn (Request $request) => Limit::perMinute(30)->by($request->ip()));
        RateLimiter::for('places', fn (Request $request) => Limit::perMinute(90)->by($request->user()->id));
        RateLimiter::for('payments', fn (Request $request) => Limit::perMinute(10)->by($request->user()->id));
        RateLimiter::for('quotes', fn (Request $request) => Limit::perMinute(30)->by($request->user()->id));
    }
}
