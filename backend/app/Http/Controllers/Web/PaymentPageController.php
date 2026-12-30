<?php

namespace App\Http\Controllers\Web;

use App\Enums\PaymentStatus;
use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Services\Payments\Payments;
use App\Services\Payments\SimulatorGateway;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

/** Page de retour après un paiement. Elle remplace aussi l'opérateur avec le simulateur. */
class PaymentPageController extends Controller
{
    public function __construct(private Payments $payments) {}

    public function show(Payment $payment): Response
    {
        return response()
            ->view('payment', ['payment' => $this->payments->refresh($payment), 'simulated' => $this->isSimulated($payment)])
            ->header('X-Robots-Tag', 'noindex')
            ->header('Referrer-Policy', 'no-referrer')
            ->header('Cache-Control', 'no-store');
    }

    public function simulate(Request $request, Payment $payment): RedirectResponse
    {
        abort_unless($this->isSimulated($payment), 404);
        $data = $request->validate(['result' => ['required', 'in:succeeded,failed']]);
        if ($payment->status === PaymentStatus::Pending) {
            $this->payments->settle($payment, PaymentStatus::from($data['result']));
        }

        return redirect()->route('payment.show', $payment);
    }

    /** Un paiement fictif ne doit jamais créditer un compte en production. */
    private function isSimulated(Payment $payment): bool
    {
        return $payment->provider === SimulatorGateway::NAME && ! app()->isProduction();
    }
}
