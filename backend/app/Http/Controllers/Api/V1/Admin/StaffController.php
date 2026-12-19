<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Enums\StaffRole;
use App\Http\Controllers\Controller;
use App\Http\Resources\Admin\StaffResource;
use App\Models\Staff;
use App\Services\Staff\Team;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class StaffController extends Controller
{
    public function __construct(private Team $team) {}

    public function index(): AnonymousResourceCollection
    {
        return StaffResource::collection(Staff::orderBy('last_name')->orderBy('first_name')->get());
    }

    public function store(Request $request): JsonResponse
    {
        $request->merge(['email' => Str::lower(trim((string) $request->input('email')))]);
        $data = $request->validate([
            'email' => ['required', 'email', 'max:255', Rule::unique('staff')],
            'last_name' => ['required', 'string', 'max:100'],
            'first_name' => ['required', 'string', 'max:100'],
            'role' => ['required', Rule::enum(StaffRole::class)],
        ]);
        [$staff, $password] = $this->team->add([...$data, 'role' => StaffRole::from($data['role'])]);

        return response()->json(['data' => StaffResource::make($staff), 'temporary_password' => $password], 201);
    }

    public function update(Request $request, Staff $staff): StaffResource
    {
        $data = $request->validate([
            'last_name' => ['sometimes', 'required', 'string', 'max:100'],
            'first_name' => ['sometimes', 'required', 'string', 'max:100'],
            'role' => ['sometimes', 'required', Rule::enum(StaffRole::class)],
            'active' => ['sometimes', 'required', 'boolean'],
        ]);

        return StaffResource::make($this->team->update($request->user(), $staff, $data));
    }

    public function resetAccess(Request $request, Staff $staff): JsonResponse
    {
        return response()->json(['temporary_password' => $this->team->resetAccess($request->user(), $staff)]);
    }
}
