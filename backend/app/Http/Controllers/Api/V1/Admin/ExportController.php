<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Services\DataExport;
use Carbon\CarbonImmutable;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ExportController extends Controller
{
    private const MAX_DAYS = 366;

    public function __invoke(Request $request, string $type, DataExport $export): StreamedResponse
    {
        $period = $request->validate([
            'from' => ['required', 'date_format:Y-m-d'],
            'to' => ['required', 'date_format:Y-m-d', 'after_or_equal:from', function (string $attribute, mixed $value, callable $fail) use ($request) {
                $from = strtotime((string) $request->input('from'));
                if ($from !== false && (strtotime((string) $value) - $from) / 86400 >= self::MAX_DAYS) {
                    $fail('La période ne peut pas dépasser un an.');
                }
            }],
        ]);
        AuditLog::record('data.exported', properties: ['type' => $type, ...$period]);

        return response()->streamDownload(
            fn () => $export->write($type, CarbonImmutable::parse($period['from']), CarbonImmutable::parse($period['to'])),
            "{$type}.csv",
            ['Content-Type' => 'text/csv; charset=UTF-8', 'Cache-Control' => 'private, no-store'],
        );
    }
}
