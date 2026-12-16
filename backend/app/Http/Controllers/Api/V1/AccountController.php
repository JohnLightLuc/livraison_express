<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\AccountStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use Illuminate\Http\Request;

class AccountController extends Controller
{
    public function show(Request $request): UserResource
    {
        return UserResource::make($request->user()->fresh());
    }

    public function updateClient(Request $request): UserResource
    {
        $data = $request->validate([
            'last_name' => ['required', 'string', 'max:100'],
            'first_name' => ['required', 'string', 'max:100'],
        ]);

        $request->user()->update([...$data, 'status' => AccountStatus::Active]);

        return UserResource::make($request->user()->fresh());
    }
}
