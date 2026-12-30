<?php

namespace App\Jobs;

use App\Enums\PaymentStatus;
use App\Models\Payment;
use App\Services\Payments\Payments;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

/** Rattrape un paiement dont la confirmation n'est jamais arrivée, même si le livreur a fermé l'application. */
class CheckPayment implements ShouldQueue
{
    use Queueable;

    /** Attente avant chaque vérification, en minutes. */
    private const DELAYS = [3, 15, 60, 360, 1440];

    public function __construct(public Payment $payment, public int $step = 0) {}

    public static function later(Payment $payment, int $step = 0): void
    {
        if (isset(self::DELAYS[$step])) {
            self::dispatch($payment, $step)->delay(now()->addMinutes(self::DELAYS[$step]));
        }
    }

    public function handle(Payments $payments): void
    {
        if ($payments->refresh($this->payment)->status === PaymentStatus::Pending) {
            self::later($this->payment, $this->step + 1);
        }
    }
}
