<?php

namespace App\Http\Requests;

use App\Enums\DisputeCategory;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class DisputeRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'category' => ['required', Rule::enum(DisputeCategory::class)],
            'description' => ['required', 'string', 'max:1000'],
        ];
    }

    public function category(): DisputeCategory
    {
        return $this->enum('category', DisputeCategory::class);
    }
}
