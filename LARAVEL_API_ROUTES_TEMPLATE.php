<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PresensiController;

/*
|--------------------------------------------------------------------------
| API Routes untuk Mobile App Presensi Siswa
|--------------------------------------------------------------------------
|
| Semua route di file ini harus SELALU return JSON
| Jangan gunakan redirect() atau view() di endpoints API
|
*/

// ========== PUBLIC ROUTES (Tidak perlu auth) ==========
Route::post('/login', [AuthController::class, 'login']);

// ========== PROTECTED ROUTES (Perlu auth via Sanctum token) ==========
Route::middleware('auth:sanctum')->group(function () {
    // Auth endpoints
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Siswa - Presensi endpoints
    Route::prefix('siswa/presensi')->group(function () {
        Route::get('/today', [PresensiController::class, 'today']);
        Route::get('/history', [PresensiController::class, 'history']);
        Route::post('/scan', [PresensiController::class, 'scan']);
    });

    // Guru - Presensi endpoints (jika role = guru)
    Route::middleware('check.role:guru')->prefix('guru/sesi')->group(function () {
        Route::post('/', [PresensiController::class, 'start']);
        Route::post('/{id}/close', [PresensiController::class, 'close']);
        Route::post('/{id}/refresh', [PresensiController::class, 'refreshQr']);
        Route::get('/{id}/qr', [PresensiController::class, 'qr']);
        Route::get('/{id}/monitoring', [PresensiController::class, 'monitoring']);
    });
});

/*
|--------------------------------------------------------------------------
| IMPORTANT NOTES
|--------------------------------------------------------------------------

1. AUTHENTICATION METHOD:
   - Gunakan Laravel Sanctum untuk mobile auth
   - Install: composer require laravel/sanctum
   - Setup: php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
   - Migration: php artisan migrate

2. MIDDLEWARE:
   - auth:sanctum = Validate token dari request header
   - Header yang dibutuhkan: "Authorization: Bearer <token>"
   - Flutter app otomatis kirim dari SharedPreferences

3. ERROR RESPONSES HARUS ALWAYS JSON:
   - 400 Bad Request: { "message": "..." }
   - 401 Unauthorized: { "message": "Token invalid or expired" }
   - 422 Unprocessable Entity: { "message": "...", "errors": {...} }
   - 500 Server Error: { "message": "Server error" }

4. CORS CONFIGURATION (config/cors.php):
   - Pastikan 'supports_credentials' => true
   - Pastikan '*' atau IP device ada di 'allowed_origins'

5. SANCTUM CONFIGURATION (config/sanctum.php):
   - Pastikan 'stateful' => [...] include domain/IP laptop
   - Contoh: 'stateful' => ['localhost', '127.0.0.1', '10.73.107.131']

*/

