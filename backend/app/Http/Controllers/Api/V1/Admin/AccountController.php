<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\AccountStatus;
use App\Enums\AccountType;
use App\Enums\BlockReason;
use App\Enums\DocumentType;
use App\Exceptions\DomainException;
use App\Http\Controllers\Controller;
use App\Http\Resources\Admin\AccountResource;
use App\Models\DriverDocument;
use App\Models\User;
use App\Services\AccountActivity;
use App\Services\AccountBlocking;
use App\Services\DocumentReview;
use App\Services\PrivateFiles;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\StreamedResponse;

/** Comptes des clients et des livreurs. */
class AccountController extends Controller
{
    /** Sous ce nombre de chiffres, une recherche par téléphone n'est pas utile. */
    private const MIN_PHONE_DIGITS = 4;

    public function __construct(private AccountBlocking $blocking, private DocumentReview $review, private AccountActivity $activity) {}

    public function clients(Request $request): AnonymousResourceCollection
    {
        return $this->list($request, AccountType::Client);
    }

    public function drivers(Request $request): AnonymousResourceCollection
    {
        return $this->list($request, AccountType::Driver);
    }

    public function showClient(int $id): AccountResource
    {
        $client = $this->find(AccountType::Client, $id);

        return AccountResource::make($client)->withActivity($this->activity->ofClient($client));
    }

    public function showDriver(int $id): AccountResource
    {
        return $this->driverFile($this->find(AccountType::Driver, $id));
    }

    /** Afficher un document compte comme son ouverture, obligatoire avant toute décision. */
    public function document(int $id, DocumentType $type, PrivateFiles $files): StreamedResponse
    {
        $document = $this->findDocument($id, $type);
        abort_unless($files->disk()->exists($document->path), 404);
        $this->review->open($document);

        return $files->disk()->response($document->path, headers: [
            'Cache-Control' => 'private, no-store',
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }

    public function approveDocument(int $id, DocumentType $type): AccountResource
    {
        $this->review->approve($this->findDocument($id, $type));

        return $this->driverFile($this->find(AccountType::Driver, $id));
    }

    public function rejectDocument(Request $request, int $id, DocumentType $type): AccountResource
    {
        $data = $request->validate(['reason' => ['required', 'string', 'max:500']]);
        $this->review->reject($this->findDocument($id, $type), $data['reason']);

        return $this->driverFile($this->find(AccountType::Driver, $id));
    }

    public function blockClient(Request $request, int $id): AccountResource
    {
        return $this->block($request, $this->find(AccountType::Client, $id));
    }

    public function unblockClient(int $id): AccountResource
    {
        return $this->unblock($this->find(AccountType::Client, $id));
    }

    public function blockDriver(Request $request, int $id): AccountResource
    {
        return $this->block($request, $this->find(AccountType::Driver, $id));
    }

    public function unblockDriver(int $id): AccountResource
    {
        return $this->unblock($this->find(AccountType::Driver, $id));
    }

    private function list(Request $request, AccountType $type): AnonymousResourceCollection
    {
        $data = $request->validate([
            'status' => ['nullable', Rule::enum(AccountStatus::class)],
            'q' => ['nullable', 'string', 'max:100'],
        ]);

        return AccountResource::collection(
            User::where('account_type', $type)
                ->when($type === AccountType::Driver, fn (Builder $query) => $query->with('driverProfile'))
                ->when($data['status'] ?? null, fn (Builder $query, string $status) => $query->where('status', $status))
                ->when(trim($data['q'] ?? ''), fn (Builder $query, string $search) => $this->search($query, $search))
                ->latest('id')->paginate(20)->withQueryString(),
        );
    }

    /** @param Builder<User> $query */
    private function search(Builder $query, string $search): void
    {
        $pattern = '%'.addcslashes($search, '%_\\').'%';
        $digits = preg_replace('/\D/', '', $search);

        $query->where(fn (Builder $query) => $query
            ->whereRaw("concat_ws(' ', first_name, last_name, first_name) ilike ?", [$pattern])
            ->orWhereHas('driverProfile', fn (Builder $profile) => $profile->whereLike('code', $pattern))
            ->when(strlen($digits) >= self::MIN_PHONE_DIGITS, fn (Builder $query) => $query->orWhereLike('phone', "%{$digits}%")));
    }

    private function block(Request $request, User $user): AccountResource
    {
        $data = $request->validate([
            'reason' => ['required', Rule::enum(BlockReason::class)],
            'note' => ['nullable', 'string', 'max:500'],
        ]);
        $this->blocking->block($user, BlockReason::from($data['reason']), $data['note'] ?? null);

        return AccountResource::make($user);
    }

    private function unblock(User $user): AccountResource
    {
        if (! $user->isBlocked()) {
            throw new DomainException('not_blocked', "Ce compte n'est pas bloqué.");
        }
        $this->blocking->unblock($user);

        return AccountResource::make($user);
    }

    private function driverFile(User $driver): AccountResource
    {
        return AccountResource::make($driver->load('driverProfile', 'documents'))->withActivity($this->activity->ofDriver($driver));
    }

    private function find(AccountType $type, int $id): User
    {
        return User::where('account_type', $type)->findOrFail($id);
    }

    private function findDocument(int $driverId, DocumentType $type): DriverDocument
    {
        return $this->find(AccountType::Driver, $driverId)->documents()->where('type', $type)->firstOrFail();
    }
}
