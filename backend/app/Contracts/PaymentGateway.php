<?php

namespace App\Contracts;

use App\Enums\PaymentStatus;
use App\Models\Payment;
use App\Services\Payments\Checkout;

interface PaymentGateway
{
    /** Nom enregistré avec le paiement. */
    public function name(): string;

    /** Prépare la page où le livreur va payer. */
    public function checkout(Payment $payment): Checkout;

    /** État du paiement chez le prestataire. */
    public function status(Payment $payment): PaymentStatus;
}
