<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\AccountType;
use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Dispute;
use App\Models\DriverDocument;
use App\Models\Staff;
use App\Models\User;
use App\Support\AuditText;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\MorphTo;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AuditLogController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        $data = $request->validate([
            'action' => ['nullable', 'string', 'max:50'],
            'from' => ['nullable', 'date_format:Y-m-d'],
            'to' => ['nullable', 'date_format:Y-m-d'],
        ]);

        $logs = AuditLog::with(['actor', 'subject' => fn (MorphTo $subject) => $subject->morphWith([
            DriverDocument::class => ['user'],
            Dispute::class => ['delivery'],
        ])])
            ->when($data['action'] ?? null, fn (Builder $query, string $action) => $query->where('action', $action))
            ->when($data['from'] ?? null, fn (Builder $query, string $from) => $query->whereDate('created_at', '>=', $from))
            ->when($data['to'] ?? null, fn (Builder $query, string $to) => $query->whereDate('created_at', '<=', $to))
            ->latest('id')->paginate(50)->withQueryString()
            ->through(fn (AuditLog $log) => [
                'id' => $log->id,
                'action' => $log->action,
                'label' => AuditText::LABELS[$log->action] ?? $log->action,
                'details' => AuditText::details($log),
                'actor' => $log->actor instanceof Staff ? $log->actor->fullName() : null,
                'subject' => $this->subject($log->subject),
                'properties' => $log->properties,
                'ip_address' => $log->ip_address,
                'created_at' => $log->created_at->toIso8601String(),
            ]);

        return response()->json([
            ...$logs->toArray(),
            'actions' => collect(AuditText::LABELS)->map(fn (string $label, string $key) => compact('key', 'label'))->values(),
        ]);
    }

    /**
     * Personne ou course concernée : un document mène à son livreur, un litige à sa course.
     *
     * @return array{kind: string, id: int|string, name: string}|null
     */
    private function subject(?Model $subject): ?array
    {
        if ($subject instanceof DriverDocument) {
            $subject = $subject->user;
        }

        return match (true) {
            $subject instanceof User => [
                'kind' => $subject->account_type === AccountType::Driver ? 'driver' : 'client',
                'id' => $subject->id,
                'name' => $subject->shortName() ?: $subject->phone,
            ],
            $subject instanceof Staff => ['kind' => 'staff', 'id' => $subject->id, 'name' => $subject->fullName()],
            $subject instanceof Dispute => ['kind' => 'delivery', 'id' => $subject->delivery_id, 'name' => $subject->delivery->dropoff_address],
            default => null,
        };
    }
}
