<?php

namespace Tests\Unit;

use App\Services\Push\FcmPushSender;
use PHPUnit\Framework\TestCase;
use RuntimeException;

/** Le compte de service se donne par chemin, par contenu JSON ou en base64. */
class FcmCredentialsTest extends TestCase
{
    private function json(): string
    {
        return json_encode(['project_id' => 'p', 'client_email' => 'e@p.iam', 'private_key' => 'k']);
    }

    public function test_json_content_and_base64_are_accepted(): void
    {
        $this->assertInstanceOf(FcmPushSender::class, FcmPushSender::fromConfig($this->json()));
        $this->assertInstanceOf(FcmPushSender::class, FcmPushSender::fromConfig(base64_encode($this->json())));

        $file = tempnam(sys_get_temp_dir(), 'fcm');
        file_put_contents($file, $this->json());
        $this->assertInstanceOf(FcmPushSender::class, FcmPushSender::fromConfig($file));
        unlink($file);
    }

    public function test_unreadable_credentials_are_refused(): void
    {
        $this->expectException(RuntimeException::class);
        FcmPushSender::fromConfig('{"project_id":"p"}');
    }
}
