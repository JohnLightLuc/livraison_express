<?php

namespace App\Services\Payments;

use App\Contracts\PaymentGateway;
use App\Enums\PaymentStatus;
use App\Models\Payment;

/** Paiement fictif pour les essais : une page de l'API propose « Réussir » ou « Échouer ». Refusé en production. */
class SimulatorGateway implements PaymentGateway
{
    public const NAME = 'simulator';

    public function name(): string
    {
        return self::NAME;
    }

    public function checkout(Payment $payment): Checkout
    {
        return new Checkout(PaymentPage::url($payment));
    }

    public function status(Payment $payment): PaymentStatus
    {
        return $payment->status;
    }
}
