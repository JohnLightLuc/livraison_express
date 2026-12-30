<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\Permission;
use App\Enums\Vehicle;
use App\Http\Controllers\Controller;
use App\Services\Pricing\PriceSimulator;
use App\Services\Settings;
use App\Support\SettingsCatalog;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

/** Prix, seuils et autres paramètres réglables. */
class SettingController extends Controller
{
    public function __construct(private Settings $settings) {}

    public function index(Request $request): JsonResponse
    {
        $defaults = config('express.settings');
        $groups = $this->groups($request);

        return response()->json(['data' => array_map(fn (array $group, string $key) => [
            'key' => $key,
            'label' => $group['label'],
            'settings' => array_map(fn (array $setting, string $name) => [
                'key' => $name,
                'label' => $setting['label'],
                'help' => $setting['help'] ?? null,
                'unit' => $setting['unit'] ?? null,
                'type' => match (true) {
                    is_bool($defaults[$name]) => 'boolean',
                    is_string($defaults[$name]) => 'text',
                    default => 'number',
                },
                'value' => $this->settings->get($name),
                'default' => $defaults[$name],
                'min' => $setting['min'] ?? null,
                'max' => $setting['max'] ?? null,
                'format' => $setting['format'] ?? null,
            ], $group['settings'], array_keys($group['settings'])),
        ], $groups, array_keys($groups))]);
    }

    public function update(Request $request): JsonResponse
    {
        $values = $this->values($request);

        DB::transaction(function () use ($values) {
            foreach ($values as $key => $value) {
                if ($value !== $this->settings->get($key)) {
                    $this->settings->set($key, $value);
                }
            }
        });

        return $this->index($request);
    }

    /** Prix d'un trajet avant et après les changements, sans rien enregistrer. */
    public function simulate(Request $request, PriceSimulator $simulator): JsonResponse
    {
        $trip = $request->validate([
            'trip.distance_km' => ['required', 'numeric', 'between:0.1,200'],
            'trip.duration_min' => ['required', 'numeric', 'between:1,600'],
            'trip.hour' => ['required', 'integer', 'between:0,23'],
            'trip.vehicle' => ['required', Rule::enum(Vehicle::class)],
            'trip.zone' => ['nullable', Rule::in(array_keys(config('express.zones')))],
            'trip.weather' => ['required', 'numeric', Rule::in([0, 0.5, 1])],
            'trip.requests' => ['required', 'integer', 'between:0,1000'],
            'trip.drivers' => ['required', 'integer', 'between:0,1000'],
        ])['trip'];

        return response()->json([
            'current' => $simulator->simulate($this->settings, $trip),
            'proposed' => $simulator->simulate($this->settings->with($this->values($request)), $trip),
        ]);
    }

    /** @return array<string, int|bool|string> */
    private function values(Request $request): array
    {
        $values = $request->validate(['values' => ['sometimes', 'array']])['values'] ?? [];
        $allowed = array_merge(...array_values(array_column($this->groups($request), 'settings')));
        // Un contact vidé arrive à null (chaînes vides converties par Laravel) : il est enregistré vide.
        foreach ($values as $key => $value) {
            if ($value === null && isset($allowed[$key]['format'])) {
                $values[$key] = '';
            }
        }

        $errors = [];
        foreach ($values as $key => $value) {
            $error = SettingsCatalog::error(isset($allowed[$key]) ? $key : '', $value);
            if ($error !== null) {
                $errors[$key] = $error;
            }
        }
        $errors = $errors ?: SettingsCatalog::conflicts([...$this->settings->all(), ...$values]);
        if ($errors !== []) {
            throw ValidationException::withMessages($errors);
        }

        return $values;
    }

    /** @return array<string, array{label: string, settings: array<string, array<string, mixed>>}> */
    private function groups(Request $request): array
    {
        $groups = SettingsCatalog::groups();
        // Les contacts ont leur propre menu : /admin/contacts.
        if ($request->route('scope') === SettingsCatalog::CONTACTS) {
            return [SettingsCatalog::CONTACTS => $groups[SettingsCatalog::CONTACTS]];
        }
        unset($groups[SettingsCatalog::CONTACTS]);
        if (! $request->user()->allows(Permission::ViewSecurity)) {
            unset($groups[SettingsCatalog::SECURITY]);
        }

        return $groups;
    }
}
