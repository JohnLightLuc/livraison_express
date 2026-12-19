<?php

namespace App\Http\Controllers\Web;

use App\Enums\DeliveryStatus;
use App\Enums\DisputeCategory;
use App\Enums\DisputeParty;
use App\Exceptions\DomainException;
use App\Http\Controllers\Controller;
use App\Models\Delivery;
use App\Services\Tracking\Disputes;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

/** Page de suivi du destinataire, ouverte depuis le lien reçu par SMS. */
class TrackingController extends Controller
{
    private const LINK_DAYS = 7;

    /** Motifs qui concernent le destinataire. */
    private const CATEGORIES = [
        DisputeCategory::NotReceived, DisputeCategory::Damaged, DisputeCategory::ExtraCharge, DisputeCategory::Other,
    ];

    public function show(string $token): Response
    {
        return response()
            ->view('tracking', ['delivery' => $this->find($token), 'categories' => self::CATEGORIES])
            ->header('X-Robots-Tag', 'noindex')
            ->header('Referrer-Policy', 'no-referrer')
            ->header('Cache-Control', 'no-store');
    }

    public function confirm(string $token): RedirectResponse
    {
        $delivery = $this->find($token);
        Delivery::whereKey($delivery->id)
            ->where('status', DeliveryStatus::Delivered)
            ->whereNull('recipient_confirmed_at')
            ->update(['recipient_confirmed_at' => now()]);

        return redirect()->route('tracking', $token);
    }

    public function report(Request $request, string $token, Disputes $disputes): RedirectResponse
    {
        $delivery = $this->find($token);
        $data = $request->validate([
            'category' => ['required', Rule::enum(DisputeCategory::class)->only(self::CATEGORIES)],
            'description' => ['nullable', 'string', 'max:1000'],
        ]);

        try {
            $disputes->open(
                $delivery, DisputeParty::Recipient, null, DisputeCategory::from($data['category']), $data['description'] ?? null,
            );
        } catch (DomainException $e) {
            return redirect()->route('tracking', $token)->withErrors($e->getMessage());
        }

        return redirect()->route('tracking', $token);
    }

    private function find(string $token): Delivery
    {
        $delivery = Delivery::with('driver.driverProfile')->where('tracking_token', $token)->firstOrFail();
        $finishedAt = $delivery->delivered_at ?? $delivery->cancelled_at;
        abort_if($finishedAt !== null && $finishedAt->lt(now()->subDays(self::LINK_DAYS)), 404);

        return $delivery;
    }
}
