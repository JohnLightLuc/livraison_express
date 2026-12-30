<?php

namespace App\Services\Push;

use App\Enums\BlockReason;
use App\Events\AccountUpdated;
use App\Jobs\SendPush;
use App\Models\DriverDocument;
use App\Models\User;

/**
 * Prévient l'utilisateur des décisions qui touchent son compte et son crédit.
 *
 * La notification arrive même application fermée ; l'événement temps réel
 * rafraîchit l'écran si l'application est ouverte. Les deux partent après la
 * validation de la transaction.
 */
class AccountNotifier
{
    public const ACCOUNT = 'account.updated';

    public const CREDIT = 'credit.updated';

    public function activated(User $driver): void
    {
        $this->account($driver, 'Compte activé', 'Vos documents sont validés : passez en ligne pour recevoir des courses.');
    }

    public function documentRejected(DriverDocument $document, string $reason): void
    {
        $this->account($document->user, 'Document refusé', "{$document->type->label()} : {$reason}. Envoyez-en un nouveau depuis l'application.");
    }

    public function blocked(User $user, BlockReason $reason): void
    {
        $this->account($user, 'Compte suspendu', "Motif : {$reason->label()}. Contactez Express pour en savoir plus.");
    }

    public function unblocked(User $user): void
    {
        $this->account($user, 'Compte réactivé', 'Votre compte Express est de nouveau actif.');
    }

    public function recharged(User $driver, int $amount, int $bonus, int $balance): void
    {
        $gift = $bonus > 0 ? " (+ {$this->money($bonus)} offerts)" : '';
        $this->credit($driver, 'Crédit rechargé', "+ {$this->money($amount)}{$gift}. Votre crédit : {$this->money($balance)}.");
    }

    public function rechargeCancelled(User $driver, int $amount, int $balance): void
    {
        $this->credit($driver, 'Recharge annulée', "Votre recharge de {$this->money($amount)} a été annulée. Votre crédit : {$this->money($balance)}.");
    }

    public function creditTooLow(User $driver, int $balance): void
    {
        $this->credit($driver, 'Crédit insuffisant', "Votre crédit est de {$this->money($balance)}. Rechargez-le pour recevoir de nouvelles courses.");
    }

    private function account(User $user, string $title, string $body): void
    {
        SendPush::dispatch($user->id, new PushMessage($title, $body, ['type' => self::ACCOUNT]))->afterCommit();
        AccountUpdated::dispatch($user->id);
    }

    private function credit(User $driver, string $title, string $body): void
    {
        SendPush::dispatch($driver->id, new PushMessage($title, $body, ['type' => self::CREDIT]))->afterCommit();
    }

    private function money(int $amount): string
    {
        return number_format($amount, 0, ',', ' ').' F';
    }
}
