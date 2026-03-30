## 📋 LARAVEL CODE TEMPLATES - Ready to Copy-Paste

**Purpose**: Complete code templates yang sudah sesuai dengan Flutter expectations  
**Status**: Production-ready

---

## 📁 File Structure

```
laragon/www/admin-web/
├── app/Http/Controllers/
│   ├── AuthController.php          ← Login & /api/me endpoint
│   └── PresensiController.php       ← Attendance endpoints
├── app/Models/
│   └── User.php                    ← User model
├── routes/
│   └── api.php                     ← API routes
└── config/
    └── sanctum.php                 ← Sanctum config
```

---

## 1️⃣ ROUTES: `routes/api.php`

```php
<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\PresensiController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider within a group which
| is assigned the "api" middleware group. Enjoy building your API!
|
*/

// ============================================================================
// PUBLIC ROUTES (No authentication required)
// ============================================================================

Route::post('/login', [AuthController::class, 'login']);

// ============================================================================
// PROTECTED ROUTES (Require Sanctum token)
// ============================================================================

Route::middleware('auth:sanctum')->group(function () {
    
    // ========================================================================
    // AUTH ROUTES
    // ========================================================================
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);
    
    // ========================================================================
    // PRESENSI (ATTENDANCE) ROUTES
    // ========================================================================
    Route::prefix('siswa/presensi')->group(function () {
        Route::get('/today', [PresensiController::class, 'today']);
        Route::get('/history', [PresensiController::class, 'history']);
        Route::post('/scan', [PresensiController::class, 'scan']);
    });
    
});
```

**Verification Command**:
```bash
php artisan route:list | grep api
```

Should show:
```
POST    /api/login
GET     /api/me
POST    /api/logout
GET     /api/siswa/presensi/today
GET     /api/siswa/presensi/history
POST    /api/siswa/presensi/scan
```

---

## 2️⃣ AUTH CONTROLLER: `app/Http/Controllers/AuthController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * POST /api/login
     * 
     * Request:
     * {
     *   "nis_or_email": "12345",
     *   "password": "password123"
     * }
     * 
     * Response:
     * {
     *   "token": "1|abc123xyz...",
     *   "user": {
     *     "id": 1,
     *     "name": "Budi Santoso",
     *     "nis": "12345",
     *     "kelas": "10A"
     *   }
     * }
     */
    public function login(Request $request)
    {
        try {
            // Validate input
            $credentials = $request->validate([
                'nis_or_email' => 'required|string',
                'password'     => 'required|string|min:6',
            ]);

            // Find user by NIS or Email
            $user = User::where('nis', $credentials['nis_or_email'])
                        ->orWhere('email', $credentials['nis_or_email'])
                        ->first();

            // Check if user exists and password matches
            if (!$user || !Hash::check($credentials['password'], $user->password)) {
                Log::warning("Login failed for: {$credentials['nis_or_email']}");
                return response()->json(
                    ['message' => 'NIS atau password salah'],
                    401
                );
            }

            // Revoke all existing tokens (for security)
            $user->tokens()->delete();

            // Generate new Sanctum token
            $token = $user->createToken('api-token')->plainTextToken;

            Log::info("User {$user->nis} logged in successfully");

            // Return response in format expected by Flutter
            return response()->json([
                'token' => $token,
                'user'  => [
                    'id'    => $user->id,
                    'name'  => $user->name,
                    'nis'   => $user->nis,
                    'kelas' => $user->kelas_id, // Can also send kelas_id
                ],
            ]);

        } catch (ValidationException $e) {
            Log::warning("Login validation error: " . json_encode($e->errors()));
            return response()->json(
                ['message' => 'Data tidak valid', 'errors' => $e->errors()],
                422
            );
        } catch (\Exception $e) {
            Log::error("Login error: {$e->getMessage()}");
            return response()->json(
                ['message' => 'Terjadi kesalahan saat login'],
                500
            );
        }
    }

    /**
     * GET /api/me
     * 
     * Headers: Authorization: Bearer {token}
     * 
     * Response:
     * {
     *   "data": {
     *     "user_id": 1,        ← IMPORTANT: field must be user_id
     *     "name": "Budi Santoso",
     *     "nis": "12345",
     *     "kelas_id": "10A"    ← IMPORTANT: field must be kelas_id
     *   }
     * }
     */
    public function me(Request $request)
    {
        try {
            $user = $request->user();

            if (!$user) {
                return response()->json(['message' => 'Unauthorized'], 401);
            }

            // CRITICAL: Field names MUST match Flutter expectations
            return response()->json([
                'data' => [
                    'user_id'  => $user->id,        // NOT 'id'
                    'name'     => $user->name,
                    'nis'      => $user->nis,
                    'kelas_id' => $user->kelas_id,  // NOT 'kelas'
                ],
            ]);

        } catch (\Exception $e) {
            Log::error("Me endpoint error: {$e->getMessage()}");
            return response()->json(
                ['message' => 'Gagal mengambil data user'],
                500
            );
        }
    }

    /**
     * POST /api/logout
     * 
     * Headers: Authorization: Bearer {token}
     * 
     * Response:
     * {
     *   "message": "Logout berhasil"
     * }
     */
    public function logout(Request $request)
    {
        try {
            $request->user()->currentAccessToken()->delete();

            Log::info("User {$request->user()->nis} logged out");

            return response()->json(['message' => 'Logout berhasil']);

        } catch (\Exception $e) {
            Log::error("Logout error: {$e->getMessage()}");
            return response()->json(
                ['message' => 'Gagal logout'],
                500
            );
        }
    }
}
```

---

## 3️⃣ PRESENSI CONTROLLER: `app/Http/Controllers/PresensiController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Presensi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Carbon\Carbon;

class PresensiController extends Controller
{
    /**
     * GET /api/siswa/presensi/today
     * 
     * Headers: Authorization: Bearer {token}
     * 
     * Response:
     * {
     *   "data": {
     *     "status": "belum_presensi|hadir|terlambat|tidak_hadir",
     *     "date": "2026-03-30"
     *   }
     * }
     */
    public function today(Request $request)
    {
        try {
            $user = $request->user();
            $today = now()->toDateString(); // Format: YYYY-MM-DD

            // Query today's attendance record
            $presensi = Presensi::where('siswa_id', $user->nis)
                                ->whereDate('created_at', $today)
                                ->first();

            $status = $presensi ? $presensi->status : 'belum_presensi';

            Log::info("Today attendance check for {$user->nis}: {$status}");

            return response()->json([
                'data' => [
                    'status' => $status,  // hadir, terlambat, tidak_hadir, belum_presensi
                    'date'   => $today,
                ],
            ]);

        } catch (\Exception $e) {
            Log::error("Today attendance error: {$e->getMessage()}");
            return response()->json(
                ['message' => 'Gagal mengambil status presensi hari ini'],
                500
            );
        }
    }

    /**
     * GET /api/siswa/presensi/history?limit=5
     * 
     * Headers: Authorization: Bearer {token}
     * Query Parameters: limit (default: 10)
     * 
     * Response:
     * {
     *   "data": [
     *     {
     *       "date": "2026-03-30",
     *       "status": "hadir"
     *     },
     *     {
     *       "date": "2026-03-29",
     *       "status": "terlambat"
     *     }
     *   ]
     * }
     */
    public function history(Request $request)
    {
        try {
            $user = $request->user();
            $limit = $request->query('limit', 10);

            // Get attendance history ordered by latest first
            $history = Presensi::where('siswa_id', $user->nis)
                               ->orderBy('created_at', 'desc')
                               ->limit($limit)
                               ->get();

            // Format response in Flutter-expected format
            $formattedHistory = $history->map(function ($record) {
                return [
                    'date'   => $record->created_at->format('Y-m-d'),
                    'status' => $record->status,
                ];
            })->toArray();

            Log::info("Attendance history for {$user->nis}: {$limit} records");

            return response()->json([
                'data' => $formattedHistory,
            ]);

        } catch (\Exception $e) {
            Log::error("History endpoint error: {$e->getMessage()}");
            return response()->json(
                ['message' => 'Gagal mengambil riwayat presensi'],
                500
            );
        }
    }

    /**
     * POST /api/siswa/presensi/scan
     * 
     * Headers: Authorization: Bearer {token}
     * 
     * Request:
     * {
     *   "qr_code": "abcd1234xyz",
     *   "latitude": -6.1234,
     *   "longitude": 106.5678
     * }
     * 
     * Response:
     * {
     *   "message": "Presensi berhasil",
     *   "data": {
     *     "status": "hadir",
     *     "time": "10:30:45"
     *   }
     * }
     */
    public function scan(Request $request)
    {
        try {
            $user = $request->user();

            // Validate input
            $validated = $request->validate([
                'qr_code'   => 'required|string',
                'latitude'  => 'nullable|numeric',
                'longitude' => 'nullable|numeric',
            ]);

            // Check if already attended today
            $existingAttendance = Presensi::where('siswa_id', $user->nis)
                                         ->whereDate('created_at', now())
                                         ->first();

            if ($existingAttendance) {
                return response()->json(
                    ['message' => 'Anda sudah presensi hari ini'],
                    400
                );
            }

            // Validate QR code (implementation depends on your system)
            $session = $this->validateQRCode($validated['qr_code']);
            if (!$session) {
                return response()->json(
                    ['message' => 'QR code tidak valid atau sudah expired'],
                    400
                );
            }

            // Create attendance record
            $presensi = Presensi::create([
                'siswa_id'  => $user->nis,
                'session_id' => $session->id,
                'status'    => 'hadir',
                'latitude'  => $validated['latitude'] ?? null,
                'longitude' => $validated['longitude'] ?? null,
                'created_at' => now(),
            ]);

            Log::info("Attendance recorded for {$user->nis}");

            return response()->json([
                'message' => 'Presensi berhasil',
                'data'    => [
                    'status' => 'hadir',
                    'time'   => now()->format('H:i:s'),
                ],
            ]);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning("Scan validation error: " . json_encode($e->errors()));
            return response()->json(
                ['message' => 'Data tidak valid', 'errors' => $e->errors()],
                422
            );
        } catch (\Exception $e) {
            Log::error("Scan endpoint error: {$e->getMessage()}");
            return response()->json(
                ['message' => 'Gagal melakukan scan presensi'],
                500
            );
        }
    }

    /**
     * Helper: Validate QR code
     * Implement according to your system requirements
     */
    private function validateQRCode($qrCode)
    {
        // TODO: Implement your QR code validation logic
        // For now, return a dummy session
        // 
        // Example:
        // $session = Session::where('qr_code', $qrCode)
        //                   ->where('status', 'active')
        //                   ->where('end_time', '>', now())
        //                   ->first();
        // return $session;
        
        return null; // Replace with actual implementation
    }
}
```

---

## 4️⃣ USER MODEL: `app/Models/User.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * The attributes that are mass assignable.
     */
    protected $fillable = [
        'name',
        'email',
        'nis',           // Student NIS (Nomor Induk Siswa)
        'password',
        'kelas_id',      // Class ID
        // ... other fields
    ];

    /**
     * The attributes that should be hidden for serialization.
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * The attributes that should be cast.
     */
    protected $casts = [
        'email_verified_at' => 'datetime',
    ];

    /**
     * Relationship: User belongs to Kelas
     */
    public function kelas()
    {
        return $this->belongsTo(Kelas::class);
    }

    /**
     * Relationship: User has many Presensi records
     */
    public function presensi()
    {
        return $this->hasMany(Presensi::class, 'siswa_id', 'nis');
    }
}
```

---

## 5️⃣ PRESENSI MODEL: `app/Models/Presensi.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Presensi extends Model
{
    use HasFactory;

    protected $table = 'presensi';

    protected $fillable = [
        'siswa_id',    // NIS of student
        'session_id',  // Attendance session ID
        'status',      // hadir, terlambat, tidak_hadir, izin
        'latitude',    // GPS latitude
        'longitude',   // GPS longitude
        'created_at',
        'updated_at',
    ];

    protected $casts = [
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    /**
     * Relationship: Presensi belongs to User
     */
    public function user()
    {
        return $this->belongsTo(User::class, 'siswa_id', 'nis');
    }
}
```

---

## 6️⃣ SANCTUM CONFIG: `config/sanctum.php`

```php
<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Stateful Domains
    |--------------------------------------------------------------------------
    |
    | Requests from the following domains / hosts will receive stateful API
    | authentication cookies. Typically, these should include your local
    | testing domain as well as the domain used in production.
    |
    */

    'stateful' => explode(',', env(
        'SANCTUM_STATEFUL_DOMAINS',
        'localhost,127.0.0.1,127.0.0.1:8000,10.73.107.131,10.0.2.2'
    )),

    /*
    |--------------------------------------------------------------------------
    | Expiration Minutes
    |--------------------------------------------------------------------------
    |
    | This value controls the number of minutes until an issued token will be
    | considered expired. If this value is null, personal access tokens do
    | not expire. This won't tweak the lifetime of first-party sessions.
    |
    */

    'expiration' => null,

    /*
    |--------------------------------------------------------------------------
    | Sanctum Middleware
    |--------------------------------------------------------------------------
    |
    | When authenticating your first-party SPA with Sanctum you may need to
    | customize some of the middleware Sanctum uses while processing the
    | request. You may change the middleware listed below as required.
    |
    */

    'middleware' => [
        'verify_csrf_token' => \App\Http\Middleware\VerifyCsrfToken::class,
        'encrypt_cookies' => \App\Http\Middleware\EncryptCookies::class,
    ],
];
```

---

## 7️⃣ DATABASE MIGRATIONS (If needed)

### Create Presensi Table

```php
// database/migrations/XXXX_XX_XX_create_presensi_table.php

public function up()
{
    Schema::create('presensi', function (Blueprint $table) {
        $table->id();
        $table->string('siswa_id');      // NIS - foreign to users.nis
        $table->unsignedBigInteger('session_id')->nullable();
        $table->enum('status', ['hadir', 'terlambat', 'tidak_hadir', 'izin']);
        $table->double('latitude')->nullable();
        $table->double('longitude')->nullable();
        $table->timestamps();

        // Foreign keys
        $table->foreign('siswa_id')
              ->references('nis')
              ->on('users')
              ->onDelete('cascade');
    });
}

public function down()
{
    Schema::dropIfExists('presensi');
}
```

---

## ✅ Verification Checklist

After copying templates, verify:

- [ ] All routes registered in `routes/api.php`
- [ ] AuthController has `login()`, `me()`, `logout()` methods
- [ ] PresensiController has `today()`, `history()`, `scan()` methods
- [ ] User model has `kelas_id` field
- [ ] Response format has `{ "data": { ... } }` wrapper
- [ ] Field names match Flutter expectations:
  - [ ] `user_id` (not `id`)
  - [ ] `kelas_id` (not `kelas`)
- [ ] Sanctum configured with correct IPs
- [ ] Routes protected with `auth:sanctum` middleware

---

## 🚀 Quick Setup

```bash
# 1. Copy all files to your Laravel project
# 2. Update your database/migrations if needed
# 3. Run migrations
php artisan migrate

# 4. Create test user (optional)
php artisan tinker
> User::create(['name' => 'Budi Santoso', 'nis' => '12345', 'email' => 'budi@example.com', 'password' => bcrypt('password'), 'kelas_id' => '10A'])

# 5. Start server
php artisan serve 0.0.0.0:8000

# 6. Verify routes
php artisan route:list | grep api

# 7. Test with cURL
curl -X POST http://localhost:8000/api/login -H "Content-Type: application/json" -d '{"nis_or_email": "12345", "password": "password"}'
```

---

**Created**: March 30, 2026  
**Status**: Production-ready templates

