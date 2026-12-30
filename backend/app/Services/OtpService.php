<?php

namespace App\Services;

use App\Contracts\SmsSender;
use App\Enums\AccountType;
use App\Exceptions\DomainException;
use App\Models\OtpCode;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\Cache;
use RuntimeException;

class OtpService
{
    public function __construct(private SmsSender $sms) {}

    public function send(string $phone, AccountType $type): void
    {
        // Le verrou empêche deux requêtes simultanées de contourner les limites d'envoi.
        $code = Cache::lock("otp:{$phone}", 10)->block(5, function () use ($phone, $type) {
            $this->ensureNotThrottled($phone);
            $code = $this->defaultCode() ?? str_pad((string) random_int(0, 9999), 4, '0', STR_PAD_LEFT);

            OtpCode::create([
                'phone' => $phone,
                'account_type' => $type,
                'code_hash' => $this->hash($code),
                'expires_at' => now()->addSeconds(config('express.otp.ttl_seconds')),
            ]);

            return $code;
        });

        $minutes = intdiv(config('express.otp.ttl_seconds'), 60);
        $this->sms->send($phone, "Votre code Express : {$code}. Valable {$minutes} min. Ne le partagez avec personne.");
    }

    public function verify(string $phone, AccountType $type, string $code): bool
    {
        $otp = OtpCode::where('phone', $phone)->where('account_type', $type)->latest('id')->first();

        if ($otp === null) {
            return false;
        }

        // La tentative est comptée avant la comparaison, en une requête atomique.
        $counted = OtpCode::whereKey($otp->id)
            ->whereNull('consumed_at')
            ->where('expires_at', '>', now())
            ->where('attempts', '<', config('express.otp.max_attempts'))
            ->increment('attempts');

        return $counted === 1
            && hash_equals($otp->code_hash, $this->hash($code))
            && OtpCode::whereKey($otp->id)->whereNull('consumed_at')->update(['consumed_at' => now()]) === 1;
    }

    /** Code fixe pour les essais. Ignoré hors local et staging : il ouvrirait tous les comptes. */
    private function defaultCode(): ?string
    {
        $code = (string) config('express.otp.default_code');

        if ($code === '' || ! App::environment('local', 'staging')) {
            return null;
        }

        if (preg_match('/^\d{4}$/D', $code) !== 1) {
            throw new RuntimeException('OTP_DEFAULT_CODE doit contenir exactement 4 chiffres.');
        }

        return $code;
    }

    private function ensureNotThrottled(string $phone): void
    {
        $limits = [
            [1, config('express.otp.resend_seconds')],
            [config('express.otp.max_per_hour'), 3600],
            [config('express.otp.max_per_day'), 86400],
        ];

        foreach ($limits as [$max, $seconds]) {
            $recent = OtpCode::where('phone', $phone)
                ->where('created_at', '>', now()->subSeconds($seconds))
                ->latest('id')->limit($max)->pluck('created_at');

            if ($recent->count() >= $max) {
                $retryAfter = max(1, (int) ceil(now()->diffInSeconds($recent->last()->addSeconds($seconds))));

                throw new DomainException('otp_throttled', 'Trop de codes demandés. Réessayez plus tard.', 429, [
                    'retry_after' => $retryAfter,
                ]);
            }
        }
    }

    private function hash(string $code): string
    {
        return hash_hmac('sha256', $code, config('app.key'));
    }
}
