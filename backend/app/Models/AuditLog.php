<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\MorphTo;

#[Fillable(['action', 'actor_type', 'actor_id', 'subject_type', 'subject_id', 'properties', 'ip_address'])]
class AuditLog extends Model
{
    public const UPDATED_AT = null;

    protected function casts(): array
    {
        return ['properties' => 'array'];
    }

    /** @return MorphTo<Model, $this> */
    public function actor(): MorphTo
    {
        return $this->morphTo();
    }

    /** @return MorphTo<Model, $this> */
    public function subject(): MorphTo
    {
        return $this->morphTo();
    }

    /**
     * Inscrit une action au journal, avec le membre connecté et son adresse IP.
     *
     * @param  array<string, mixed>  $properties
     * @param  Model|null  $actor  Auteur, si personne n'est encore connecté
     */
    public static function record(string $action, ?Model $subject = null, array $properties = [], ?Model $actor = null): void
    {
        $actor ??= auth()->user();

        self::create([
            'action' => $action,
            'actor_type' => $actor?->getMorphClass(),
            'actor_id' => $actor?->getKey(),
            'subject_type' => $subject?->getMorphClass(),
            'subject_id' => $subject?->getKey(),
            'properties' => $properties,
            'ip_address' => app()->runningInConsole() ? null : request()->ip(),
        ]);
    }
}
