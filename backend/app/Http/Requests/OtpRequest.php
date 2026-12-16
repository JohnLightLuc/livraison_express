<?php

namespace App\Http\Requests;

use App\Enums\AccountType;
use App\Support\PhoneNumber;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class OtpRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        if (is_string($this->phone)) {
            $this->merge(['phone' => PhoneNumber::normalize($this->phone) ?? 'invalid']);
        }
    }

    public function rules(): array
    {
        return [
            'phone' => ['required', 'string', 'starts_with:+225'],
            'account_type' => ['required', Rule::enum(AccountType::class)],
        ];
    }

    public function messages(): array
    {
        return ['phone.starts_with' => 'Entrez un numéro mobile ivoirien valide (10 chiffres).'];
    }

    public function accountType(): AccountType
    {
        return $this->enum('account_type', AccountType::class);
    }
}
