<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\AccountType;
use App\Http\Controllers\Controller;
use App\Http\Resources\Admin\CreditMovementResource;
use App\Http\Resources\Admin\DeliverySummaryResource;
use App\Models\Delivery;
use App\Models\User;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** Courses d'un client ou d'un livreur, et mouvements de crédit. */
class AccountActivityController extends Controller
{
    public function transactions(int $id): AnonymousResourceCollection
    {
        return CreditMovementResource::collection(
            $this->find(AccountType::Driver, $id)->creditTransactions()->with('staff')->latest('id')->paginate(20),
        );
    }

    public function driverDeliveries(int $id): AnonymousResourceCollection
    {
        return $this->deliveries('driver_id', $this->find(AccountType::Driver, $id));
    }

    public function clientDeliveries(int $id): AnonymousResourceCollection
    {
        return $this->deliveries('client_id', $this->find(AccountType::Client, $id));
    }

    private function deliveries(string $column, User $user): AnonymousResourceCollection
    {
        return DeliverySummaryResource::collection(
            Delivery::with('client', 'driver')->where($column, $user->id)->latest('id')->paginate(20),
        );
    }

    private function find(AccountType $type, int $id): User
    {
        return User::where('account_type', $type)->findOrFail($id);
    }
}
