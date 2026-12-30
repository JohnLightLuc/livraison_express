<?php

namespace App\Services\Payments;

use App\Models\Payment;

final class PaymentPage
{
    /** Adresse construite sur APP_URL : derrière un proxy, la requête reçue peut être en HTTP. */
    public static function url(Payment $payment): string
    {
        return rtrim(config('app.url'), '/').route('payment.show', $payment, absolute: false);
    }
}
