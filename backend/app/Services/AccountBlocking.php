<?php

namespace App\Services;

use App\Enums\AccountStatus;
use App\Enums\BlockReason;
use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class AccountBlocking
{
    public function block(User $user, BlockReason $reason, ?string $note = null): void
    {
        DB::transaction(function () use ($user, $reason, $note) {
            $user->update([
                'status' => AccountStatus::Blocked,
                'block_reason' => $reason,
                'block_note' => $note,
                'blocked_at' => now(),
            ]);
            AuditLog::record('account.blocked', $user, ['reason' => $reason->value, 'note' => $note]);
        });
    }

    public function unblock(User $user): void
    {
        DB::transaction(function () use ($user) {
            $user->update([
                'status' => $user->earnedStatus(),
                'block_reason' => null,
                'block_note' => null,
                'blocked_at' => null,
            ]);
            AuditLog::record('account.unblocked', $user);
        });
    }
}
