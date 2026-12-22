<?php

namespace App\Services\Push;

/** Notification affichée sur le téléphone, avec les données que l'application lit à l'ouverture. */
final readonly class PushMessage
{
    /** Canal Android des nouvelles demandes, avec la sonnerie longue. */
    public const CHANNEL_REQUESTS = 'express_requests';

    /** Canal Android du suivi des courses. */
    public const CHANNEL_UPDATES = 'express_updates';

    /** @param array<string, string> $data */
    public function __construct(
        public string $title,
        public string $body,
        public array $data = [],
        public string $channel = self::CHANNEL_UPDATES,
    ) {}

    /** Sonnerie jouée par le téléphone : celle des demandes, sinon le son par défaut. */
    public function sound(): string
    {
        return $this->channel === self::CHANNEL_REQUESTS ? 'course' : 'default';
    }
}
