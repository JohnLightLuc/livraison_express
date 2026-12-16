<?php

namespace App\Http\Requests;

use App\Support\PhoneNumber;
use Illuminate\Foundation\Http\FormRequest;

class DeliveryRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        if (is_string($this->recipient_phone)) {
            $this->merge(['recipient_phone' => PhoneNumber::normalize($this->recipient_phone) ?? 'invalid']);
        }
    }

    public function rules(): array
    {
        return [
            'quote_id' => ['required', 'string'],
            'mode' => ['required', 'string'],
            'price' => ['required', 'integer'],
            'pickup_address' => ['required', 'string', 'max:255'],
            'dropoff_address' => ['required', 'string', 'max:255'],
            'recipient_name' => ['nullable', 'string', 'max:100'],
            'recipient_phone' => ['required', 'string', 'starts_with:+225'],
            'needs_insulated_bag' => ['sometimes', 'boolean'],
            'note' => ['nullable', 'string', 'max:500'],
        ];
    }

    public function messages(): array
    {
        return ['recipient_phone.starts_with' => 'Entrez un numéro mobile ivoirien valide (10 chiffres).'];
    }

    /** @return array<string, mixed> */
    public function details(): array
    {
        return $this->safe(['pickup_address', 'dropoff_address', 'recipient_name', 'recipient_phone', 'needs_insulated_bag', 'note']);
    }
}
