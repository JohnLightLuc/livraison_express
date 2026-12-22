<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\AccountStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\OtpRequest;
use App\Http\Requests\VerifyOtpRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\OtpService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function __construct(private OtpService $otp) {}

    public function sendCode(OtpRequest $request): JsonResponse
    {
        $this->otp->send($request->validated('phone'), $request->accountType());

        return response()->json([
            'expires_in' => config('express.otp.ttl_seconds'),
            'resend_in' => config('express.otp.resend_seconds'),
        ], 202);
    }

    public function verifyCode(VerifyOtpRequest $request): JsonResponse
    {
        $phone = $request->validated('phone');

        if (! $this->otp->verify($phone, $request->accountType(), $request->validated('code'))) {
            throw ValidationException::withMessages(['code' => 'Code incorrect ou expiré.']);
        }

        $user = User::firstOrCreate(
            ['phone' => $phone, 'account_type' => $request->accountType()],
            ['status' => AccountStatus::Onboarding],
        );

        return response()->json([
            'token' => $user->createToken($request->validated('device_name'))->plainTextToken,
            'user' => UserResource::make($user),
        ]);
    }

    public function logout(Request $request): Response
    {
        // Les jetons Firebase de cette session partent avec elle (suppression en cascade).
        $request->user()->currentAccessToken()->delete();

        return response()->noContent();
    }
}
