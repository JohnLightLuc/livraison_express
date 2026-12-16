<?php

namespace App\Http\Requests;

use App\Enums\Vehicle;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class DriverProfileRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'last_name' => ['required', 'string', 'max:100'],
            'first_name' => ['required', 'string', 'max:100'],
            'zone' => ['required', Rule::in(array_keys(config('express.zones')))],
            'vehicle' => ['required', Rule::enum(Vehicle::class)],
        ];
    }
}
