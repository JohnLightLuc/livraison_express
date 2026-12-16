<?php

namespace App\Services;

use App\Models\AuditLog;
use App\Models\Setting;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

/** Paramètres réglables : valeurs par défaut dans config/express.php, modifications en base. */
class Settings
{
    /** @var array<string, int|float|bool>|null */
    private ?array $values = null;

    public function get(string $key): int|float|bool
    {
        return $this->all()[$key] ?? throw new InvalidArgumentException("Paramètre inconnu : {$key}");
    }

    /** @return array<string, int|float|bool> */
    public function all(): array
    {
        $defaults = config('express.settings');

        return $this->values ??= [
            ...$defaults,
            ...array_intersect_key(Setting::all()->pluck('value', 'key')->all(), $defaults),
        ];
    }

    public function set(string $key, mixed $value): void
    {
        $old = $this->get($key);
        $valid = is_bool($old) ? is_bool($value) : (is_int($value) || is_float($value)) && $value >= 0;

        if (! $valid) {
            throw new InvalidArgumentException("Valeur invalide pour le paramètre {$key}");
        }

        DB::transaction(function () use ($key, $old, $value) {
            Setting::updateOrCreate(['key' => $key], ['value' => $value]);
            AuditLog::record('setting.updated', properties: ['key' => $key, 'old' => $old, 'new' => $value]);
        });

        $this->values = null;
    }
}
