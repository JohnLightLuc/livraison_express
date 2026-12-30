<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\CreditType;
use App\Http\Controllers\Controller;
use App\Models\CreditTransaction;
use App\Models\DriverProfile;
use App\Models\User;
use App\Services\DriverCredit;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

/** Recharges par appel : le livreur donne son code, l'agent vérifie le dépôt Mobile Money (docs/REGLES.md, section 3.1). */
class RechargeController extends Controller
{
    /** Garde-fou contre une faute de frappe, en francs CFA. */
    private const MAX_AMOUNT = 1_000_000;

    public function __construct(private DriverCredit $credit) {}

    /** Permet à l'agent de vérifier le nom avant de créditer. */
    public function driver(string $code): JsonResponse
    {
        $driver = $this->find($code);

        return response()->json(['data' => [
            'code' => $driver->driverProfile->code,
            'name' => $driver->shortName(),
            'status' => $driver->status,
            'balance' => $this->credit->balance($driver),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'code' => ['required', 'string', 'max:10'],
            'amount' => ['required', 'integer', 'between:1,'.self::MAX_AMOUNT],
            'reference' => ['required', 'uuid'],
            'deposit_reference' => ['required', 'string', 'max:50', 'regex:/^[A-Za-z0-9 ._\/-]*[A-Za-z0-9][A-Za-z0-9 ._\/-]*$/'],
        ]);
        $driver = $this->find($data['code']);
        $recharge = $this->credit->recharge($driver, (int) $data['amount'], $request->user(), Str::lower($data['reference']), $this->deposit($data['deposit_reference']));

        return response()->json(
            ['data' => [...$this->describe($recharge), 'balance' => $this->credit->balance($driver)]],
            $recharge->wasRecentlyCreated ? 201 : 200,
        );
    }

    /** Annule une recharge saisie par erreur : le bon montant se saisit ensuite comme une nouvelle recharge. */
    public function correct(Request $request, int $id): JsonResponse
    {
        $data = $request->validate(['reason' => ['required', 'string', 'max:500']]);
        $recharge = CreditTransaction::where('type', CreditType::Recharge)->findOrFail($id);
        $this->credit->correct($recharge, $data['reason'], $request->user());

        return response()->json(['data' => [...$this->describe($recharge), 'balance' => $this->credit->balance($recharge->driver)]]);
    }

    public function index(): JsonResponse
    {
        return response()->json(
            CreditTransaction::with('driver.driverProfile', 'staff', 'payment', 'bonus', 'correction.staff')->where('type', CreditType::Recharge)
                ->latest('id')->paginate(20)->through($this->describe(...)),
        );
    }

    /** @return array<string, mixed> */
    private function describe(CreditTransaction $recharge): array
    {
        return [
            'id' => $recharge->id,
            'amount' => $recharge->amount,
            'bonus' => $recharge->bonus?->amount ?? 0,
            'driver' => ['id' => $recharge->driver_id, 'code' => $recharge->driver->driverProfile->code, 'name' => $recharge->driver->shortName()],
            'staff' => $recharge->staff?->fullName(),
            'deposit_reference' => $recharge->deposit_reference,
            'payment_method' => $recharge->payment?->method->label(),
            'created_at' => $recharge->created_at->toIso8601String(),
            'correction' => $recharge->correction === null ? null : [
                'reason' => $recharge->correction->reason,
                'staff' => $recharge->correction->staff?->fullName(),
                'at' => $recharge->correction->created_at->toIso8601String(),
            ],
        ];
    }

    /** Une même référence recopiée avec des espaces ou en minuscules reste le même dépôt. */
    private function deposit(string $value): string
    {
        return Str::upper(preg_replace('/\s+/', '', $value));
    }

    private function find(string $code): User
    {
        return DriverProfile::where('code', Str::upper(trim($code)))->firstOrFail()->user;
    }
}
