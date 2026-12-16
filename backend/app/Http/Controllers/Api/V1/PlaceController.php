<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\PlaceSearch;
use App\Support\Coordinates;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PlaceController extends Controller
{
    /** Google limite le jeton de session à 36 caractères. */
    private const SESSION_RULES = ['nullable', 'string', 'max:36', 'regex:/^[A-Za-z0-9_-]+$/'];

    public function __construct(private PlaceSearch $places) {}

    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'lat' => ['nullable', 'required_with:lng', 'numeric', 'between:-90,90'],
            'lng' => ['nullable', 'required_with:lat', 'numeric', 'between:-180,180'],
            'session' => self::SESSION_RULES,
        ]);
        $origin = isset($data['lat']) ? new Coordinates((float) $data['lat'], (float) $data['lng']) : null;

        return response()->json(['data' => $this->places->search($data['q'] ?? '', $origin, $data['session'] ?? null)]);
    }

    public function show(Request $request, string $place): JsonResponse
    {
        $data = $request->validate(['session' => self::SESSION_RULES]);

        return response()->json(['data' => $this->places->find($place, $data['session'] ?? null) ?? abort(404)]);
    }

    public function reverse(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lat' => ['required', 'numeric', 'between:4,11'],
            'lng' => ['required', 'numeric', 'between:-9,-2'],
        ]);

        return response()->json(['data' => $this->places->at(new Coordinates((float) $data['lat'], (float) $data['lng']))]);
    }
}
