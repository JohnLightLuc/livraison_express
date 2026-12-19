<?php

namespace App\Http\Controllers;

use App\Exceptions\ActionRefused;
use App\Exceptions\SessionEnded;
use App\Services\ExpressApi;
use BaconQrCode\Renderer\Image\SvgImageBackEnd;
use BaconQrCode\Renderer\ImageRenderer;
use BaconQrCode\Renderer\RendererStyle\RendererStyle;
use BaconQrCode\Writer;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Inertia\Inertia;
use Inertia\Response;

/** Connexion en deux étapes : mot de passe, puis code de l'application d'authentification. */
class SessionController extends Controller
{
    public function __construct(private ExpressApi $api) {}

    public function create(Request $request): Response|RedirectResponse
    {
        return $request->session()->has('api_token') ? to_route('home') : Inertia::render('login');
    }

    public function store(Request $request): RedirectResponse
    {
        $login = $this->api->send('POST', 'auth/login', $request->only('email', 'password'))->json();
        $request->session()->put('login', $login);

        return to_route('login.code');
    }

    public function code(Request $request): Response|RedirectResponse
    {
        $login = $request->session()->get('login');
        if ($login === null) {
            return to_route('login');
        }

        return Inertia::render('login-code', [
            'setup' => $login['step'] !== 'setup' ? null : [
                'secret' => $login['secret'],
                'qr_code' => $this->qrCode($login['otpauth_url']),
            ],
        ]);
    }

    public function verify(Request $request): RedirectResponse
    {
        $login = $request->session()->get('login');
        if ($login === null) {
            return to_route('login');
        }

        try {
            $token = $this->api->send('POST', 'auth/verify', [
                'challenge' => $login['challenge'],
                'code' => $request->input('code'),
            ])->json('token');
        } catch (ValidationException $exception) {
            if (! isset($exception->errors()['challenge'])) {
                throw $exception;
            }
            $request->session()->forget('login');

            return to_route('login')->with('error', $exception->errors()['challenge'][0]);
        }

        $request->session()->forget('login');
        $request->session()->regenerate();
        $request->session()->put('api_token', $token);

        return to_route('home');
    }

    public function editPassword(): Response
    {
        return Inertia::render('password');
    }

    public function updatePassword(Request $request): RedirectResponse
    {
        $this->api->send('PUT', 'auth/password', $request->only('current_password', 'password', 'password_confirmation'));

        return to_route('home')->with('success', 'Votre mot de passe est changé.');
    }

    public function destroy(Request $request): RedirectResponse
    {
        if ($request->session()->has('api_token')) {
            try {
                $this->api->send('DELETE', 'auth/token');
            } catch (ActionRefused|SessionEnded) {
                // API injoignable ou session déjà fermée : on déconnecte quand même ce navigateur.
            }
        }
        $request->session()->invalidate();
        Inertia::clearHistory();

        return to_route('login');
    }

    private function qrCode(string $content): string
    {
        $svg = (new Writer(new ImageRenderer(new RendererStyle(220, 2), new SvgImageBackEnd)))->writeString($content);

        return 'data:image/svg+xml;base64,'.base64_encode($svg);
    }
}
