<?php

namespace App\Services;

use App\Enums\AccountStatus;
use App\Enums\BlockReason;
use App\Models\AuditLog;
use App\Models\User;
use App\Services\Push\AccountNotifier;
use Illuminate\Support\Facades\DB;

class AccountBlocking
{
    public function __construct(private AccountNotifier $notifier) {}

    public function block(User $user, BlockReason $reason, ?string $note = null): void
    {
        DB::transaction(function () use ($user, $reason, $note) {
            $user->update([
                'status' => AccountStatus::Blocked,
                'block_reason' => $reason,
                'block_note' => $note,
                'blocked_at' => now(),
            ]);
            // Un livreur bloqué ne reste pas affiché en ligne (il ne reçoit déjà plus de demandes).
            $user->driverProfile?->update(['is_online' => false]);
            AuditLog::record('account.blocked', $user, ['reason' => $reason->value, 'note' => $note]);
            $this->notifier->blocked($user, $reason);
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
            $this->notifier->unblocked($user);
        });
    }
}
