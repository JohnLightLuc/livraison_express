<?php

namespace App\Http\Controllers;

use App\Exceptions\ActionRefused;
use App\Services\ExpressApi;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Support\Str;
use Inertia\Inertia;
use Inertia\Response;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

/** Recharges par appel : le livreur donne son code et la référence de son dépôt Mobile Money. */
class RechargeController extends Controller
{
    /** Référence des recharges sans réponse, par code livreur : elle reste la même si l'envoi est répété. */
    private const PENDING = 'pending_recharges';

    public function __construct(private ExpressApi $api) {}

    public function index(Request $request): Response
    {
        $code = $this->code($request->query('code'));
        $driver = $code === '' ? null : $this->findDriver($code);
        [$recharges, $pagination] = $this->api->page('recharges');

        return Inertia::render('recharges', [
            'code' => $code,
            'driver' => $driver,
            'not_found' => $code !== '' && $driver === null,
            'recharges' => $recharges,
            'pagination' => $pagination,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $code = $this->code($request->input('code'));
        $pending = $request->session()->get(self::PENDING, []);
        $reference = $pending[$code] ?? (string) Str::uuid();
        $request->session()->put(self::PENDING, [...$pending, $code => $reference]);

        try {
            $response = $this->api->send('POST', 'recharges', [
                'code' => $code,
                'amount' => $request->input('amount'),
                'reference' => $reference,
                'deposit_reference' => $request->input('deposit_reference'),
            ]);
        } catch (ActionRefused $exception) {
            if ($exception->errorCode !== 'reference_reused') {
                throw $exception;
            }
            $request->session()->put(self::PENDING, Arr::except($pending, $code));

            throw new ActionRefused('L\'envoi précédent avait bien été enregistré, avec un autre montant ou un autre dépôt. Vérifiez l\'historique avant de recommencer.');
        }
        $request->session()->put(self::PENDING, Arr::except($pending, $code));

        $recharge = $response->json('data');

        return to_route('recharges.index')->with('success', $response->created()
            ? $this->summary($recharge, 'enregistrée'.($recharge['bonus'] > 0 ? " (+ {$this->money($recharge['bonus'])} offerts)" : ''))
            : $this->summary($recharge, 'déjà enregistrée. Rien n\'a été ajouté'));
    }

    public function cancel(Request $request, int $id): RedirectResponse
    {
        $recharge = $this->api->send('POST', "recharges/{$id}/correct", $request->only('reason'))->json('data');

        return back()->with('success', $this->summary($recharge, 'annulée'));
    }

    /** @param array<string, mixed> $recharge */
    private function summary(array $recharge, string $result): string
    {
        return "{$recharge['driver']['name']} : recharge de {$this->money($recharge['amount'])} {$result}. "
            ."Nouveau crédit : {$this->money($recharge['balance'])}.";
    }

    /** @return array<string, mixed>|null */
    private function findDriver(string $code): ?array
    {
        try {
            return $this->api->get('recharges/driver/'.rawurlencode($code))->json('data');
        } catch (NotFoundHttpException) {
            return null;
        }
    }

    private function code(mixed $value): string
    {
        return is_string($value) ? Str::upper(Str::limit(trim($value), 10, '')) : '';
    }

    private function money(int $amount): string
    {
        return number_format($amount, 0, ',', ' ').' F';
    }
}
