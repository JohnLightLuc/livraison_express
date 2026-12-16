<?php

namespace App\Http\Requests;

class VerifyOtpRequest extends OtpRequest
{
    public function rules(): array
    {
        return [
            ...parent::rules(),
            'code' => ['required', 'string', 'digits:4'],
            'device_name' => ['required', 'string', 'max:100'],
        ];
    }
}
