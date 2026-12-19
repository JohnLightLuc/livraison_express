<?php

namespace App\Services\Staff;

use App\Exceptions\DomainException;
use App\Models\AuditLog;
use App\Models\Staff;
use App\Support\Totp;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/** Connexion au back-office : mot de passe, puis code d'une application d'authentification. */
class StaffLogin
{
    private const CHALLENGE_SECONDS = 300;

    private const LOCK_SECONDS = 600;

    private const MAX_ATTEMPTS = 5;

    /** Limite toutes adresses confondues, contre une attaque répartie sur plusieurs adresses. */
    private const MAX_ATTEMPTS_PER_ACCOUNT = 30;

    /**
     * Vérifie le mot de passe. Renvoie une étape intermédiaire, jamais un accès.
     *
     * @return array{step: string, challenge: string, secret?: string, otpauth_url?: string}
     */
    public function checkPassword(string $email, string $password, string $ip): array
    {
        $keys = ["staff-login:{$email}|{$ip}" => self::MAX_ATTEMPTS, "staff-login:{$email}" => self::MAX_ATTEMPTS_PER_ACCOUNT];
        foreach ($keys as $key => $maximum) {
            $this->countAttempt($key, $maximum);
        }

        $staff = Staff::where('email', $email)->first();
        // Un mot de passe est toujours comparé : la durée de la réponse ne dit pas si l'adresse existe.
        $valid = Hash::check($password, $staff?->password ?? Hash::make(Str::random(16)));

        if ($staff === null || ! $valid || $staff->disabled_at !== null) {
            AuditLog::record('staff.login_failed', $staff, ['email' => $email, 'step' => 'password']);

            throw ValidationException::withMessages(['email' => 'Adresse ou mot de passe incorrect.']);
        }

        array_map(RateLimiter::clear(...), array_keys($keys));

        $secret = $staff->two_factor_secret === null ? Totp::newSecret() : null;
        $challenge = Str::random(64);
        Cache::put($this->cacheKey($challenge), [
            'staff_id' => $staff->id,
            'secret' => $secret === null ? null : Crypt::encryptString($secret),
        ], self::CHALLENGE_SECONDS);

        return $secret === null ? ['step' => 'code', 'challenge' => $challenge] : [
            'step' => 'setup',
            'challenge' => $challenge,
            'secret' => $secret,
            'otpauth_url' => Totp::url($secret, $staff->email),
        ];
    }

    /** Vérifie le code et ouvre la session. @return array{Staff, string} */
    public function checkCode(string $challenge, string $code): array
    {
        $pending = Cache::get($this->cacheKey($challenge)) ?? throw ValidationException::withMessages([
            'challenge' => 'Connexion expirée. Recommencez.',
        ]);

        $attempts = "staff-code:{$pending['staff_id']}";
        $this->countAttempt($attempts, self::MAX_ATTEMPTS);

        $staff = DB::transaction(function () use ($pending, $code) {
            $staff = Staff::whereKey($pending['staff_id'])->lockForUpdate()->sole();
            $isSetup = $pending['secret'] !== null;

            // L'accès a pu être désactivé, réinitialisé ou configuré ailleurs depuis la première étape.
            if ($staff->disabled_at !== null || $isSetup !== ($staff->two_factor_secret === null)) {
                return null;
            }

            $secret = $isSetup ? Crypt::decryptString($pending['secret']) : $staff->two_factor_secret;
            $step = Totp::matchingStep($secret, $code, now()->timestamp);
            if ($step === null || $step <= ($staff->two_factor_last_step ?? 0)) {
                return null;
            }

            $staff->update(['two_factor_secret' => $secret, 'two_factor_last_step' => $step]);

            return $staff;
        });

        if ($staff === null) {
            $failed = Staff::find($pending['staff_id']);
            AuditLog::record('staff.login_failed', $failed, ['email' => $failed?->email, 'step' => 'code']);

            throw ValidationException::withMessages(['code' => 'Code incorrect ou expiré.']);
        }

        Cache::forget($this->cacheKey($challenge));
        RateLimiter::clear($attempts);
        AuditLog::record('staff.login', $staff, actor: $staff);

        return [$staff, $staff->createToken('back-office')->plainTextToken];
    }

    /** La tentative est comptée avant la vérification, pour bloquer aussi les essais simultanés. */
    private function countAttempt(string $key, int $maximum): void
    {
        if (RateLimiter::hit($key, self::LOCK_SECONDS) > $maximum) {
            throw new DomainException('login_throttled', 'Trop de tentatives. Réessayez plus tard.', 429, [
                'retry_after' => RateLimiter::availableIn($key),
            ]);
        }
    }

    private function cacheKey(string $challenge): string
    {
        return 'staff-challenge:'.hash('sha256', $challenge);
    }
}
