<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\DocumentType;
use App\Enums\Vehicle;
use App\Http\Controllers\Controller;
use App\Http\Requests\DriverDocumentRequest;
use App\Http\Requests\DriverProfileRequest;
use App\Http\Resources\DriverDocumentResource;
use App\Http\Resources\UserResource;
use App\Services\DriverOnboarding;
use App\Services\Settings;
use App\Support\Contacts;
use App\Support\RechargeOptions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DriverController extends Controller
{
    public function __construct(private DriverOnboarding $onboarding) {}

    /** Listes à afficher dans les formulaires d'inscription. */
    public function options(): JsonResponse
    {
        return response()->json([
            'zones' => collect(config('express.zones'))
                ->map(fn (string $label, string $value) => compact('value', 'label'))->values(),
            'vehicles' => array_map(fn (Vehicle $vehicle) => [
                'value' => $vehicle->value,
                'label' => $vehicle->label(),
            ], Vehicle::cases()),
            'documents' => array_map(fn (DocumentType $type) => [
                'value' => $type->value,
                'label' => $type->label(),
                'requires_expiry' => $type->expires(),
            ], DocumentType::cases()),
        ]);
    }

    /** Réglages dont l'application a besoin avant toute connexion. */
    public function config(Settings $settings): JsonResponse
    {
        return response()->json([
            'support' => Contacts::support(),
            'fee_pct' => $settings->get('fee_pct'),
            'min_credit' => $settings->get('min_credit'),
            'recharge_bonus' => ['pct' => $settings->get('bonus_pct'), 'threshold' => $settings->get('bonus_threshold')],
            'recharge' => RechargeOptions::describe(),
            'geofence_m' => $settings->get('geofence_m'),
        ]);
    }

    public function updateProfile(DriverProfileRequest $request): UserResource
    {
        $this->onboarding->saveProfile($request->user(), $request->validated());

        return UserResource::make($request->user()->fresh());
    }

    public function storeDocument(DriverDocumentRequest $request, DocumentType $type): DriverDocumentResource
    {
        return DriverDocumentResource::make($this->onboarding->storeDocument(
            $request->user(), $type, $request->file('file'), $request->validated('expires_at'),
        ));
    }

    public function submit(Request $request): UserResource
    {
        $this->onboarding->submit($request->user());

        return UserResource::make($request->user()->fresh());
    }
}
