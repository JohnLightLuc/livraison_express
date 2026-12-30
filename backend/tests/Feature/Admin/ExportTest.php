<?php

namespace Tests\Feature\Admin;

use App\Enums\DeliveryStatus;
use App\Enums\StaffRole;
use App\Models\AuditLog;
use App\Models\Staff;
use App\Models\User;
use App\Services\DriverCredit;
use App\Support\AuditText;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use PHPUnit\Framework\Attributes\TestWith;
use Tests\Support\InteractsWithDeliveries;
use Tests\TestCase;

class ExportTest extends TestCase
{
    use InteractsWithDeliveries, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');
    }

    private function actAs(StaffRole $role = StaffRole::Finance): Staff
    {
        $staff = Staff::factory()->role($role)->create();
        Sanctum::actingAs($staff, [], 'staff');

        return $staff;
    }

    /** @return list<list<string>> Lignes du fichier, titres compris */
    private function export(string $type, ?string $from = null, ?string $to = null): array
    {
        $response = $this->get("/api/v1/admin/exports/{$type}?from=".($from ?? now()->toDateString()).'&to='.($to ?? now()->toDateString()))
            ->assertOk()->assertHeader('Content-Type', 'text/csv; charset=UTF-8');
        $content = $response->streamedContent();
        $this->assertStringStartsWith("\xEF\xBB\xBF", $content); // Excel reconnaît ainsi les accents

        return array_map(fn (string $line) => str_getcsv($line, ';', escape: ''), explode("\n", trim(substr($content, 3))));
    }

    public function test_deliveries_are_exported(): void
    {
        $delivery = $this->deliveryAt(DeliveryStatus::Delivered);
        $this->actAs();

        [$titles, $row] = $this->export('deliveries');
        $row = array_combine($titles, $row);

        $this->assertSame([$delivery->id, 'Livrée', '2000', '240'], [$row['Commande'], $row['Statut'], $row['Prix final'], $row['Frais Express']]);
        $this->assertSame($delivery->driver->driverProfile->code, $row['Code livreur']);
        $this->assertCount(1, $this->export('deliveries', now()->subDays(5)->toDateString(), now()->subDay()->toDateString()));
    }

    public function test_credit_movements_are_exported_with_their_sign(): void
    {
        $staff = $this->actAs();
        $driver = User::factory()->driver()->create();
        $recharge = app(DriverCredit::class)->recharge($driver, 2000, $staff);
        app(DriverCredit::class)->correct($recharge, 'Mauvais livreur', $staff);

        $rows = $this->export('credit');

        $this->assertSame(['Date', 'Code livreur', 'Livreur', 'Mouvement', 'Montant', 'Agent', 'Référence du dépôt', 'Paiement en ligne', 'Motif', 'Commande'], $rows[0]);
        $this->assertSame(['2000', '-2000'], [$rows[1][4], $rows[2][4]]);
        $this->assertSame([$staff->fullName(), 'Mauvais livreur'], [$rows[2][5], $rows[2][8]]);
    }

    public function test_accounts_are_exported_without_dangerous_cells(): void
    {
        User::factory()->create(['first_name' => '=HYPERLINK("http://x")', 'last_name' => 'Bamba', 'phone' => '+2250700000001']);
        $driver = User::factory()->driver()->create();
        $this->actAs();

        $row = $this->export('clients')[1];
        // Un nom qui commence par « = » serait exécuté par le tableur.
        $this->assertSame('\'=HYPERLINK("http://x")', $row[1]);
        $this->assertSame('07 00 00 00 01', $row[3]);
        $this->assertCount(2, $drivers = $this->export('drivers'));
        $this->assertContains($driver->driverProfile->code, $drivers[1]);
    }

    public function test_an_export_is_audited(): void
    {
        $staff = $this->actAs();
        $this->export('clients', '2026-12-01', '2026-12-17');

        $log = AuditLog::where('action', 'data.exported')->sole();
        $this->assertSame($staff->id, $log->actor_id);
        $this->assertEquals(['type' => 'clients', 'from' => '2026-12-01', 'to' => '2026-12-17'], $log->properties);
        $this->assertSame('Clients, du 01/12/2026 au 17/12/2026', AuditText::details($log));
    }

    #[TestWith(['clients?from=2026-12-01'])]
    #[TestWith(['clients?from=2026-12-02&to=2026-12-01'])]
    #[TestWith(['clients?from=2024-01-01&to=2026-12-01'])] // Plus d'un an
    public function test_the_period_is_checked(string $query): void
    {
        $this->actAs();

        $this->getJson("/api/v1/admin/exports/{$query}")->assertUnprocessable();
        $this->assertSame(0, AuditLog::count());
    }

    #[TestWith([StaffRole::Operations])]
    #[TestWith([StaffRole::Support])]
    public function test_other_roles_cannot_export(StaffRole $role): void
    {
        $this->actAs($role);

        $this->getJson('/api/v1/admin/exports/clients?from=2026-12-01&to=2026-12-02')->assertForbidden();
        $this->actAs();
        $this->getJson('/api/v1/admin/exports/staff?from=2026-12-01&to=2026-12-02')->assertNotFound();
    }
}
