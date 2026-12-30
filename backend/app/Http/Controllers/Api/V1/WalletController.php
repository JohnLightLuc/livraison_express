<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\CreditTransactionResource;
use App\Models\User;
use App\Services\DriverCredit;
use App\Services\Settings;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** Crédit prépayé et gains du livreur. La recharge se fait par appel ou en ligne (docs/REGLES.md, section 3.1). */
class WalletController extends Controller
{
    private const RECENT = 8;

    public function show(Request $request, DriverCredit $credit, Settings $settings): JsonResponse
    {
        $driver = $request->user();
        $balance = $credit->balance($driver);
        $minimum = $settings->get('min_credit');

        return response()->json(['data' => [
            'balance' => $balance,
            'min_credit' => $minimum,
            'can_receive_requests' => $balance >= $minimum,
            'today' => $this->today($driver),
            'transactions' => CreditTransactionResource::collection(
                $driver->creditTransactions()->latest('id')->limit(self::RECENT)->get(),
            ),
        ]]);
    }

    public function transactions(Request $request): AnonymousResourceCollection
    {
        return CreditTransactionResource::collection($request->user()->creditTransactions()->latest('id')->paginate(20));
    }

    /** @return array{deliveries: int, cash: int, fees: int, net: int} */
    private function today(User $driver): array
    {
        // Abidjan est à UTC+0 toute l'année : le jour en base est le jour local.
        $totals = $driver->drivenDeliveries()
            ->where('delivered_at', '>=', today())
            ->selectRaw('count(*) as deliveries, coalesce(sum(final_price), 0) as cash, coalesce(sum(fee_amount), 0) as fees')
            ->toBase()->first();

        return [
            'deliveries' => (int) $totals->deliveries,
            'cash' => (int) $totals->cash,
            'fees' => (int) $totals->fees,
            'net' => $totals->cash - $totals->fees,
        ];
    }
}
