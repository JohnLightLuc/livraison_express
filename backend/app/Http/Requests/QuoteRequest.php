<?php

namespace App\Http\Requests;

use App\Enums\Vehicle;
use App\Support\Coordinates;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class QuoteRequest extends FormRequest
{
    public function rules(): array
    {
        // Limites de la Côte d'Ivoire.
        return [
            'pickup.lat' => ['required', 'numeric', 'between:4,11'],
            'pickup.lng' => ['required', 'numeric', 'between:-9,-2'],
            'dropoff.lat' => ['required', 'numeric', 'between:4,11'],
            'dropoff.lng' => ['required', 'numeric', 'between:-9,-2'],
            'vehicle' => ['sometimes', Rule::enum(Vehicle::class)],
        ];
    }

    public function coordinates(string $point): Coordinates
    {
        return new Coordinates((float) $this->validated("{$point}.lat"), (float) $this->validated("{$point}.lng"));
    }

    public function vehicle(): Vehicle
    {
        return $this->enum('vehicle', Vehicle::class) ?? Vehicle::Motorcycle;
    }
}
