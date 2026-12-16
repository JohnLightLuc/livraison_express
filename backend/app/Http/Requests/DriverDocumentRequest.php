<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class DriverDocumentRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'file' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:8192'],
            'expires_at' => $this->route('type')->expires()
                ? ['required', 'date_format:Y-m-d', 'after_or_equal:today']
                : ['nullable'],
        ];
    }
}
