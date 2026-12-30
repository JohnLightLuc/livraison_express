<?php

namespace App\Services\Push;

use App\Contracts\PushSender;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use RuntimeException;

/**
 * Firebase Cloud Messaging (API HTTP v1), authentifié par un compte de service.
 *
 * Le jeton OAuth est signé ici (RS256) pour éviter une dépendance de plus, et gardé en cache.
 */
class FcmPushSender implements PushSender
{
    private const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';

    /** @param array{project_id: string, client_email: string, private_key: string, token_uri?: string} $credentials */
    public function __construct(private array $credentials) {}

    public static function fromFile(string $path): self
    {
        return self::fromConfig($path);
    }

    /**
     * Compte de service donné par son chemin, par son contenu JSON, ou par ce
     * contenu encodé en base64 : un hébergeur sans fichier secret peut le passer
     * dans une variable d'environnement.
     */
    public static function fromConfig(string $value): self
    {
        $value = trim($value);
        $raw = match (true) {
            str_starts_with($value, '{') => $value,
            is_file($value) => (string) file_get_contents($value),
            default => (string) base64_decode($value, true),
        };
        $json = json_decode($raw, true);
        if (! is_array($json) || ! isset($json['project_id'], $json['client_email'], $json['private_key'])) {
            throw new RuntimeException('Compte de service Firebase illisible (FIREBASE_CREDENTIALS).');
        }

        return new self($json);
    }

    public function send(string $token, PushMessage $message): bool
    {
        $response = Http::withToken($this->accessToken())
            ->timeout(10)
            ->post("https://fcm.googleapis.com/v1/projects/{$this->credentials['project_id']}/messages:send", [
                'message' => [
                    'token' => $token,
                    'notification' => ['title' => $message->title, 'body' => $message->body],
                    'data' => $message->data,
                    'android' => [
                        'priority' => 'high',
                        'notification' => [
                            'channel_id' => $message->channel,
                            'sound' => $message->sound(),
                        ],
                    ],
                    'apns' => [
                        'headers' => ['apns-priority' => '10'],
                        'payload' => ['aps' => ['sound' => $message->sound() === 'default' ? 'default' : $message->sound().'.caf']],
                    ],
                ],
            ]);

        if ($response->successful()) {
            return true;
        }

        $error = $response->json('error.details.0.errorCode') ?? $response->json('error.status');
        // Application désinstallée ou jeton remplacé : on l'oublie.
        if ($response->status() === 404 || in_array($error, ['UNREGISTERED', 'INVALID_ARGUMENT'], true)) {
            return false;
        }

        Log::warning('Envoi FCM refusé', ['status' => $response->status(), 'error' => $error]);
        $response->throw();

        return true;
    }

    private function accessToken(): string
    {
        return Cache::remember('fcm.access_token', now()->addMinutes(50), function () {
            $now = time();
            $segments = [
                $this->base64(json_encode(['alg' => 'RS256', 'typ' => 'JWT'])),
                $this->base64(json_encode([
                    'iss' => $this->credentials['client_email'],
                    'scope' => self::SCOPE,
                    'aud' => $this->credentials['token_uri'] ?? 'https://oauth2.googleapis.com/token',
                    'iat' => $now,
                    'exp' => $now + 3600,
                ])),
            ];
            if (! openssl_sign(implode('.', $segments), $signature, $this->credentials['private_key'], OPENSSL_ALGO_SHA256)) {
                throw new RuntimeException('Signature du jeton Firebase impossible');
            }
            $segments[] = $this->base64($signature);

            return Http::asForm()->post($this->credentials['token_uri'] ?? 'https://oauth2.googleapis.com/token', [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => implode('.', $segments),
            ])->throw()->json('access_token');
        });
    }

    private function base64(string $value): string
    {
        return rtrim(strtr(base64_encode($value), '+/', '-_'), '=');
    }
}
