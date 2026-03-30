<?php

namespace App\Http\Controllers\Api;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * Login endpoint untuk mobile app
     * Route: POST /api/login
     */
    public function login(Request $request)
    {
        // Validasi input
        $validated = $request->validate([
            'nis' => ['required', 'string'],
            'password' => ['required', 'string', 'min:6'],
        ]);

        // Cari user berdasarkan NIS
        $user = \App\Models\User::where('nis', $validated['nis'])->first();

        // Check password
        if (!$user || !\Illuminate\Support\Facades\Hash::check($validated['password'], $user->password)) {
            return response()->json([
                'message' => 'NIS atau password salah',
            ], 401);
        }

        // Generate token (gunakan Sanctum untuk mobile)
        $token = $user->createToken('mobile')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'nis' => $user->nis,
                'role' => $user->role,
                'kelas' => $user->kelas ?? null,
            ],
        ], 200);
    }

    /**
     * Get current user profile
     * Route: GET /api/me
     */
    public function me(Request $request)
    {
        return response()->json([
            'data' => [
                'id' => $request->user()->id,
                'name' => $request->user()->name,
                'nis' => $request->user()->nis,
                'role' => $request->user()->role,
                'kelas' => $request->user()->kelas ?? null,
                'email' => $request->user()->email,
            ],
        ], 200);
    }

    /**
     * Logout endpoint
     * Route: POST /api/logout
     */
    public function logout(Request $request)
    {
        // Revoke current token
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ], 200);
    }
}

