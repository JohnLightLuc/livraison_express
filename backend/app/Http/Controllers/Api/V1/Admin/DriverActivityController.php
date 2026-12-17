<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\AccountType;
use App\Http\Controllers\Controller;
use App\Http\Resources\Admin\CreditMovementResource;
use App\Http\Resources\Admin\DriverDeliveryResource;
use App\Models\User;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/** Mouvements de crédit et courses d'un livreur. */
class DriverActivityController extends Controller
{
    public function transactions(int $id): AnonymousResourceCollection
    {
        return CreditMovementResource::collection(
            $this->driver($id)->creditTransactions()->with('staff')->latest('id')->paginate(20),
        );
    }

    public function deliveries(int $id): AnonymousResourceCollection
    {
        return DriverDeliveryResource::collection(
            $this->driver($id)->drivenDeliveries()->with('client')->latest('id')->paginate(20),
        );
    }

    private function driver(int $id): User
    {
        return User::where('account_type', AccountType::Driver)->findOrFail($id);
    }
}
