<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\PaymentMethod;
use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Services\Payments\Payments;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** Recharge du crédit payée en ligne par le livreur. */
class PaymentController extends Controller
{
    public function __construct(private Payments $payments) {}

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'amount' => ['required', 'integer', 'between:'.config('express.payments.min').','.config('express.payments.max')],
            'method' => ['required', Rule::enum(PaymentMethod::class)],
        ]);
        [$payment, $url] = $this->payments->start($request->user(), (int) $data['amount'], PaymentMethod::from($data['method']));

        return response()->json(['data' => [...$this->describe($payment), 'checkout_url' => $url]], 201);
    }

    public function show(Request $request, Payment $payment): JsonResponse
    {
        abort_if($payment->driver_id !== $request->user()->id, 404);

        return response()->json(['data' => $this->describe($this->payments->refresh($payment))]);
    }

    /** @return array<string, mixed> */
    private function describe(Payment $payment): array
    {
        return ['id' => $payment->id, 'amount' => $payment->amount, 'method' => $payment->method, 'status' => $payment->status];
    }
}
