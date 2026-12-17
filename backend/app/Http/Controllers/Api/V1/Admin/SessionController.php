<?php

namespace App\Http\Controllers\Api\V1\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\Admin\StaffResource;
use App\Models\AuditLog;
use App\Services\Staff\StaffLogin;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Str;

class SessionController extends Controller
{
    public function __construct(private StaffLogin $login) {}

    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => ['required', 'string', 'max:255'],
            'password' => ['required', 'string', 'max:255'],
        ]);

        return response()->json($this->login->checkPassword(Str::lower(trim($data['email'])), $data['password'], $request->ip()));
    }

    public function verify(Request $request): JsonResponse
    {
        $data = $request->validate([
            'challenge' => ['required', 'string', 'max:64'],
            'code' => ['required', 'string', 'digits:6'],
        ]);
        [$staff, $token] = $this->login->checkCode($data['challenge'], $data['code']);

        return response()->json(['token' => $token, 'staff' => StaffResource::make($staff)]);
    }

    public function show(Request $request): StaffResource
    {
        return StaffResource::make($request->user());
    }

    public function changePassword(Request $request): Response
    {
        // Bcrypt ignore ce qui dépasse 72 caractères.
        $data = $request->validate([
            'current_password' => ['required', 'current_password:staff'],
            'password' => ['required', 'string', 'min:12', 'max:72', 'confirmed', 'different:current_password'],
        ]);
        $staff = $request->user();

        $staff->update(['password' => $data['password'], 'must_change_password' => false]);
        $staff->tokens()->whereKeyNot($staff->currentAccessToken()->getKey())->delete();
        AuditLog::record('staff.password_changed', $staff);

        return response()->noContent();
    }

    public function logout(Request $request): Response
    {
        $request->user()->currentAccessToken()->delete();

        return response()->noContent();
    }
}
