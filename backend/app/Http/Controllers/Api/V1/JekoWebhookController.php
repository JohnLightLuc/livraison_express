<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\PaymentStatus;
use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Services\Payments\JekoGateway;
use App\Services\Payments\Payments;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

/**
 * Confirmation d'un paiement par Jeko. Le corps est la transaction elle-même, sans enveloppe.
 * Une réponse 200 est renvoyée même sans rien faire : après 15 échecs de suite, Jeko désactive l'adresse.
 */
class JekoWebhookController extends Controller
{
    public function __invoke(Request $request, Payments $payments): JsonResponse
    {
        $secret = (string) config('express.payments.jeko.webhook_secret');
        abort_if($secret === '', 503);

        $rawBody = $request->getContent();
        $expected = hash_hmac('sha256', $rawBody, $secret);
        abort_unless(hash_equals($expected, (string) $request->header('Jeko-Signature')), 401);

        $transaction = json_decode($rawBody, true);
        $reference = $transaction['transactionDetails']['reference'] ?? null;
        $isPayment = $request->header('Jeko-Event') === 'TRANSACTION_COMPLETED'
            && ($transaction['transactionType'] ?? null) === 'payment'
            && ($transaction['status'] ?? null) === 'success';

        $payment = $isPayment && is_string($reference) && Str::isUuid($reference)
            ? Payment::where('provider', JekoGateway::NAME)->find($reference)
            : null;

        if ($payment === null) {
            return response()->json(['received' => true]);
        }
        if (! JekoGateway::matches($payment, $transaction['amount'] ?? null)) {
            Log::critical('Montant Jeko différent : crédit non ajouté', ['payment' => $payment->id]);

            return response()->json(['received' => true]);
        }

        $payments->settle($payment, PaymentStatus::Succeeded);

        return response()->json(['received' => true]);
    }
}
