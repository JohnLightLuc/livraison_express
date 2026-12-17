<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Staff;
use Illuminate\Database\Eloquent\Builder;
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

        return response()->json(
            AuditLog::with('actor')
                ->when($data['action'] ?? null, fn (Builder $query, string $action) => $query->where('action', $action))
                ->when($data['from'] ?? null, fn (Builder $query, string $from) => $query->whereDate('created_at', '>=', $from))
                ->when($data['to'] ?? null, fn (Builder $query, string $to) => $query->whereDate('created_at', '<=', $to))
                ->latest('id')->paginate(50)->withQueryString()
                ->through(fn (AuditLog $log) => [
                    'id' => $log->id,
                    'action' => $log->action,
                    'actor' => $log->actor instanceof Staff ? $log->actor->fullName() : null,
                    'subject_type' => $log->subject_type,
                    'subject_id' => $log->subject_id,
                    'properties' => $log->properties,
                    'ip_address' => $log->ip_address,
                    'created_at' => $log->created_at->toIso8601String(),
                ]),
        );
    }
}
