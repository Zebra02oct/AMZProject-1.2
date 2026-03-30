# Laravel 12 API Setup Checklist untuk Flutter App Presensi Siswa

## 📋 Ringkasan Setup
Flutter app sudah siap, sekarang perlu configure Laravel 12 backend supaya:
- ✅ API routes accessible di `/api/*`
- ✅ Authentication via Sanctum tokens
- ✅ Shared database dengan web app existing
- ✅ Response format konsisten
- ✅ CORS enabled untuk Flutter requests

---

## 1️⃣ VERIFY ROUTE SETUP (CRITICAL)

### ✓ File: `bootstrap/app.php`

Pastikan route API di-load di service bootstrap:

```php
// bootstrap/app.php - cek apakah ada:

return Application::configure(basePath: __DIR__ . '/..')
    ->withRouting(
        web: base_path('routes/web.php'),
        api: base_path('routes/api.php'),  // ← PENTING: ini harus ada!
        commands: base_path('routes/console.php'),
        channels: base_path('routes/channels.php'),
        health: '/up',
    )
    // ...rest config
```

**Jika tidak ada `api:` line, TAMBAHKAN!**

---

### ✓ File: `routes/api.php`

Verifikasi struktur (sudah ada, tapi pastikan):

```php
<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PresensiController;

// Login (public)
Route::post('/login', [AuthController::class, 'login']);

// Protected routes (require token)
Route::middleware('auth:sanctum')->group(function () {
    // Auth
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Siswa routes
    Route::prefix('siswa')->group(function () {
        Route::post('/presensi/scan', [PresensiController::class, 'scan']);
        Route::get('/presensi/today', [PresensiController::class, 'today']);
        Route::get('/presensi/history', [PresensiController::class, 'history']);
    });

    // Guru routes
    Route::prefix('guru')->group(function () {
        Route::post('/sesi', [PresensiController::class, 'startSession']);
        Route::get('/sesi/{id}/qr', [PresensiController::class, 'generateQR']);
        Route::post('/sesi/{id}/refresh', [PresensiController::class, 'refreshQR']);
        Route::get('/sesi/{id}/monitoring', [PresensiController::class, 'monitoring']);
        Route::post('/sesi/{id}/close', [PresensiController::class, 'closeSession']);
    });

    // Admin routes
    Route::prefix('admin')->group(function () {
        Route::get('/laporan', [PresensiController::class, 'laporan']);
    });
});
```

---

## 2️⃣ AUTHENTICATION SETUP

### ✓ Install Sanctum (jika belum)

```bash
composer require laravel/sanctum
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
php artisan migrate
```

### ✓ File: `config/sanctum.php`

```php
// config/sanctum.php - pastikan stateless mode ON untuk mobile:

'stateful' => explode(',', env('SANCTUM_STATEFUL_DOMAINS', '')),

'guard' => ['web'],

'middleware' => [
    'verify_csrf_token' => \App\Http\Middleware\VerifyCsrfToken::class,
    'encrypt_cookies' => \App\Http\Middleware\EncryptCookies::class,
],

'expiration' => env('SANCTUM_TOKEN_EXPIRATION', 525600), // 1 tahun
```

### ✓ File: `.env`

```env
SANCTUM_STATEFUL_DOMAINS=localhost,127.0.0.1,192.168.8.155
# Ini perlu agar emulator/device lokal bisa akses
```

---

## 3️⃣ DATABASE MODELS & MIGRATIONS

### ✓ Create Model: Siswa (Student)

```bash
php artisan make:model Siswa -m
```

**File: `app/Models/Siswa.php`**

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Laravel\Sanctum\HasApiTokens;

class Siswa extends Model
{
    use HasFactory, HasApiTokens;

    protected $table = 'siswas'; // or 'students' if existing

    protected $fillable = [
        'nis',           // Nomor Induk Siswa (unique)
        'name',
        'email',
        'password',
        'kelas',         // Class/Grade
        'foto',          // Photo URL
        'status',        // active/inactive
    ];

    protected $hidden = ['password'];

    // Relations
    public function attendances()
    {
        return $this->hasMany(Attendance::class);
    }

    public function presensiScans()
    {
        return $this->hasMany(PresensiScan::class);
    }
}
```

**File: `database/migrations/xxxx_create_siswas_table.php`**

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('siswas', function (Blueprint $table) {
            $table->id();
            $table->string('nis')->unique();      // Nomor Induk Siswa
            $table->string('name');
            $table->string('email')->unique();
            $table->string('password');
            $table->string('kelas');               // e.g., "10A", "11B"
            $table->string('foto')->nullable();    // Profile photo
            $table->enum('status', ['active', 'inactive'])->default('active');
            $table->timestamps();
        });
    }

    public function rollback(): void
    {
        Schema::dropIfExists('siswas');
    }
};
```

### ✓ Create Model: Attendance

```bash
php artisan make:model Attendance -m
```

**File: `app/Models/Attendance.php`**

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Attendance extends Model
{
    use HasFactory;

    protected $table = 'attendances';

    protected $fillable = [
        'siswa_id',
        'date',
        'time_in',
        'time_out',
        'status',        // 'hadir', 'terlambat', 'tidak_hadir', 'izin'
        'latitude',
        'longitude',
        'accuracy',
        'qr_session_id',
        'notes',
    ];

    protected $casts = [
        'date' => 'date',
        'time_in' => 'datetime',
        'time_out' => 'datetime',
    ];

    // Relations
    public function siswa()
    {
        return $this->belongsTo(Siswa::class);
    }

    public function session()
    {
        return $this->belongsTo(PresensiSession::class, 'qr_session_id');
    }
}
```

**File: `database/migrations/xxxx_create_attendances_table.php`**

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('attendances', function (Blueprint $table) {
            $table->id();
            $table->foreignId('siswa_id')->constrained('siswas')->cascadeOnDelete();
            $table->date('date');
            $table->time('time_in')->nullable();
            $table->time('time_out')->nullable();
            $table->enum('status', ['hadir', 'terlambat', 'tidak_hadir', 'izin'])->default('hadir');
            $table->decimal('latitude', 10, 8)->nullable();
            $table->decimal('longitude', 11, 8)->nullable();
            $table->decimal('accuracy', 5, 2)->nullable();  // meters
            $table->foreignId('qr_session_id')->nullable()->constrained('presensi_sessions')->cascadeOnDelete();
            $table->text('notes')->nullable();
            $table->timestamps();

            // Indexes
            $table->index(['siswa_id', 'date']);
            $table->unique(['siswa_id', 'date']);  // 1 entry per student per day
        });
    }

    public function rollback(): void
    {
        Schema::dropIfExists('attendances');
    }
};
```

### ✓ Create Model: PresensiSession (untuk Guru)

```bash
php artisan make:model PresensiSession -m
```

**File: `app/Models/PresensiSession.php`**

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class PresensiSession extends Model
{
    use HasFactory;

    protected $table = 'presensi_sessions';

    protected $fillable = [
        'guru_id',
        'kelas',
        'qr_code',
        'qr_token',
        'latitude',
        'longitude',
        'radius',        // in meters
        'started_at',
        'ended_at',
        'status',        // 'active', 'closed'
    ];

    protected $casts = [
        'started_at' => 'datetime',
        'ended_at' => 'datetime',
    ];

    public function attendances()
    {
        return $this->hasMany(Attendance::class, 'qr_session_id');
    }
}
```

### ✓ Create Model: PresensiScan (untuk track individual scans)

```bash
php artisan make:model PresensiScan -m
```

**File: `app/Models/PresensiScan.php`**

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PresensiScan extends Model
{
    protected $table = 'presensi_scans';

    protected $fillable = [
        'siswa_id',
        'session_id',
        'qr_code',
        'latitude',
        'longitude',
        'accuracy',
        'distance_from_class',
        'status',        // 'success', 'failed', 'outside_radius'
        'error_message',
    ];

    public function siswa()
    {
        return $this->belongsTo(Siswa::class);
    }

    public function session()
    {
        return $this->belongsTo(PresensiSession::class);
    }
}
```

---

## 4️⃣ CONTROLLER SETUP

### ✓ File: `app/Http/Controllers/Api/AuthController.php`

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    // Login endpoint
    public function login(Request $request)
    {
        $validated = $request->validate([
            'nis' => 'required|string',
            'password' => 'required|string|min:6',
        ]);

        // Find siswa by NIS
        $siswa = Siswa::where('nis', $validated['nis'])->first();

        if (!$siswa || !Hash::check($validated['password'], $siswa->password)) {
            return response()->json([
                'message' => 'NIS atau password salah'
            ], 401);
        }

        if ($siswa->status !== 'active') {
            return response()->json([
                'message' => 'Akun tidak aktif'
            ], 403);
        }

        // Generate token
        $token = $siswa->createToken('mobile-app')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => [
                'id' => $siswa->id,
                'name' => $siswa->name,
                'nis' => $siswa->nis,
                'kelas' => $siswa->kelas,
            ]
        ], 200);
    }

    // Get current user
    public function me(Request $request)
    {
        $siswa = $request->user();

        return response()->json([
            'data' => [
                'id' => $siswa->id,
                'name' => $siswa->name,
                'nis' => $siswa->nis,
                'kelas' => $siswa->kelas,
                'email' => $siswa->email,
            ]
        ], 200);
    }

    // Logout
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil'
        ], 200);
    }
}
```

### ✓ File: `app/Http/Controllers/Api/PresensiController.php`

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\PresensiSession;
use App\Models\PresensiScan;
use Illuminate\Http\Request;
use Geotools\Geotools;

class PresensiController extends Controller
{
    // Scan QR untuk presensi (MAIN ENDPOINT)
    public function scan(Request $request)
    {
        $validated = $request->validate([
            'qr_code' => 'required|string',
            'latitude' => 'required|numeric',
            'longitude' => 'required|numeric',
            'accuracy' => 'required|numeric',
        ]);

        $siswa = $request->user();
        $today = now()->toDateString();

        // Check if sudah presensi hari ini
        $existing = Attendance::where('siswa_id', $siswa->id)
            ->where('date', $today)
            ->first();

        if ($existing) {
            return response()->json([
                'message' => 'Anda sudah melakukan presensi hari ini'
            ], 409);
        }

        // Find active session dengan QR code ini
        $session = PresensiSession::where('qr_code', $validated['qr_code'])
            ->where('status', 'active')
            ->first();

        if (!$session) {
            return response()->json([
                'message' => 'QR Code tidak ditemukan atau sudah expired'
            ], 410);
        }

        // Check distance dari lokasi class
        $distance = $this->calculateDistance(
            $validated['latitude'],
            $validated['longitude'],
            $session->latitude,
            $session->longitude
        );

        if ($distance > $session->radius) {
            return response()->json([
                'message' => 'Anda berada di luar area sekolah'
            ], 422);
        }

        // Record scan attempt
        PresensiScan::create([
            'siswa_id' => $siswa->id,
            'session_id' => $session->id,
            'qr_code' => $validated['qr_code'],
            'latitude' => $validated['latitude'],
            'longitude' => $validated['longitude'],
            'accuracy' => $validated['accuracy'],
            'distance_from_class' => $distance,
            'status' => 'success',
        ]);

        // Determine status: hadir vs terlambat
        $now = now();
        $sessionTime = $session->started_at;
        $status = $now->diffInMinutes($sessionTime) <= 15 ? 'hadir' : 'terlambat';

        // Create attendance record
        $attendance = Attendance::create([
            'siswa_id' => $siswa->id,
            'date' => $today,
            'time_in' => $now,
            'status' => $status,
            'latitude' => $validated['latitude'],
            'longitude' => $validated['longitude'],
            'accuracy' => $validated['accuracy'],
            'qr_session_id' => $session->id,
        ]);

        return response()->json([
            'message' => 'Presensi berhasil',
            'data' => [
                'status' => $status,
                'time' => $attendance->time_in->format('H:i:s'),
                'attendance_status' => $status === 'hadir' ? 'Hadir' : 'Terlambat',
            ]
        ], 200);
    }

    // Get status presensi hari ini
    public function today(Request $request)
    {
        $siswa = $request->user();
        $today = now()->toDateString();

        $attendance = Attendance::where('siswa_id', $siswa->id)
            ->where('date', $today)
            ->first();

        return response()->json([
            'data' => [
                'status' => $attendance?->status ?? 'belum_presensi',
                'date' => $today,
                'time' => $attendance?->time_in?->format('H:i:s') ?? null,
            ]
        ], 200);
    }

    // Get history presensi
    public function history(R Laravel 12 API Setup Checklist untuk Flutter App Presensi Siswa

## 📋 Ringkasan Setup
Flutter app sudah siap, sekarang perlu configure Laravel 12 backend supaya:
- ✅ API routes accessible di `/api/*`
- ✅ Authentication via Sanctum tokens
- ✅ Shared database dengan web app existing
- ✅ Response format konsisten
- ✅ CORS enabled untuk Flutter requests

---

## 1️⃣ VERIFY ROUTE SETUP (CRITICAL)

### ✓ File: `bootstrap/app.php`

Pastikan route API di-load di service bootstrap:

```php
// bootstrap/app.php - cek apakah ada:

return Application::configure(basePath: __DIR__ . '/..')
    ->withRouting(
        web: base_path('routes/web.php'),
        api: base_path('routes/api.php'),  // ← PENTING: ini harus ada!
        commands: base_path('routes/console.php'),
        channels: base_path('routes/channels.php'),
        health: '/up',
    )
    // ...rest config
```

**Jika tidak ada `api:` line, TAMBAHKAN!**

---

### ✓ File: `routes/api.php`

Verifikasi struktur (sudah ada, tapi pastikan):

```php
<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PresensiController;

// Login (public)
Route::post('/login', [AuthController::class, 'login']);

// Protected routes (require token)
Route::middleware('auth:sanctum')->group(function () {
    // Auth
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Siswa routes
    Route::prefix('siswa')->group(function () {
        Route::post('/presensi/scan', [PresensiController::class, 'scan']);
        Route::get('/presensi/today', [PresensiController::class, 'today']);
        Route::get('/presensi/history', [PresensiController::class, 'history']);
    });

    // Guru routes
    Route::prefix('guru')->group(function () {
        Route::post('/sesi', [PresensiController::class, 'startSession']);
        Route::get('/sesi/{id}/qr', [PresensiController::class, 'generateQR']);
        Route::post('/sesi/{id}/refresh', [PresensiController::class, 'refreshQR']);
        Route::get('/sesi/{id}/monitoring', [PresensiController::class, 'monitoring']);
        Route::post('/sesi/{id}/close', [PresensiController::class, 'closeSession']);
    });

    // Admin routes
    Route::prefix('admin')->group(function () {
        Route::get('/laporan', [PresensiController::class, 'laporan']);
    });
});
```

---

## 2️⃣ AUTHENTICATION SETUP

### ✓ Install Sanctum (jika belum)

```bash
composer require laravel/sanctum
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
php artisan migrate
```

### ✓ File: `config/sanctum.php`

```php
// config/sanctum.php - pastikan stateless mode ON untuk mobile:

'stateful' => explode(',', env('SANCTUM_STATEFUL_DOMAINS', '')),

'guard' => ['web'],

'middleware' => [
    'verify_csrf_token' => \App\Http\Middleware\VerifyCsrfToken::class,
    'encrypt_cookies' => \App\Http\Middleware\EncryptCookies::class,
],

'expiration' => env('SANCTUM_TOKEN_EXPIRATION', 525600), // 1 tahun
```

### ✓ File: `.env`

```env
SANCTUM_STATEFUL_DOMAINS=localhost,127.0.0.1,192.168.8.155
# Ini perlu agar emulator/device lokal bisa akses
```

---

## 3️⃣ DATABASE MODELS & MIGRATIONS

### ✓ Create Model: Siswa (Student)

```bash
php artisan make:model Siswa -m
```

**File: `app/Models/Siswa.php`**

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Laravel\Sanctum\HasApiTokens;

class Siswa extends Model
{
    use HasFactory, HasApiTokens;

    protected $table = 'siswas'; // or 'students' if existing

    protected $fillable = [
        'nis',           // Nomor Induk Siswa (unique)
        'name',
        'email',
        'password',
        'kelas',         // Class/Grade
        'foto',          // Photo URL
        'status',        // active/inactive
    ];

    protected $hidden = ['password'];

    // Relations
    public function attendances()
    {
        return $this->hasMany(Attendance::class);
    }

    public function presensiScans()
    {
        return $this->hasMany(PresensiScan::class);
    }
}
```

**File: `database/migrations/xxxx_create_siswas_table.php`**

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('siswas', function (Blueprint $table) {
            $table->id();
            $table->string('nis')->unique();      // Nomor Induk Siswa
            $table->string('name');
            $table->string('email')->unique();
            $table->string('password');
            $table->string('kelas');               // e.g., "10A", "11B"
            $table->string('foto')->nullable();    // Profile photo
            $table->enum('status', ['active', 'inactive'])->default('active');
            $table->timestamps();
        });
    }

    public function rollback(): void
    {
        Schema::dropIfExists('siswas');
    }
};
```

### ✓ Create Model: Attendance

```bash
php artisan make:model Attendance -m
```

**File: `app/Models/Attendance.php`**

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Attendance extends Model
{
    use HasFactory;

    protected $table = 'attendances';

    protected $fillable = [
        'siswa_id',
        'date',
        'time_in',
        'time_out',
        'status',        // 'hadir', 'terlambat', 'tidak_hadir', 'izin'
        'latitude',
        'longitude',
        'accuracy',
        'qr_session_id',
        'notes',
    ];

    protected $casts = [
        'date' => 'date',
        'time_in' => 'datetime',
        'time_out' => 'datetime',
    ];

    // Relations
    public function siswa()
    {
        return $this->belongsTo(Siswa::class);
    }

    public function session()
    {
        return $this->belongsTo(PresensiSession::class, 'qr_session_id');
    }
}
```

**File: `database/migrations/xxxx_create_attendances_table.php`**

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('attendances', function (Blueprint $table) {
            $table->id();
            $table->foreignId('siswa_id')->constrained('siswas')->cascadeOnDelete();
            $table->date('date');
            $table->time('time_in')->nullable();
            $table->time('time_out')->nullable();
            $table->enum('status', ['hadir', 'terlambat', 'tidak_hadir', 'izin'])->default('hadir');
            $table->decimal('latitude', 10, 8)->nullable();
            $table->decimal('longitude', 11, 8)->nullable();
            $table->decimal('accuracy', 5, 2)->nullable();  // meters
            $table->foreignId('qr_session_id')->nullable()->constrained('presensi_sessions')->cascadeOnDelete();
            $table->text('notes')->nullable();
            $table->timestamps();

            // Indexes
            $table->index(['siswa_id', 'date']);
            $table->unique(['siswa_id', 'date']);  // 1 entry per student per day
        });
    }

    public function rollback(): void
    {
        Schema::dropIfExists('attendances');
    }
};
```

### ✓ Create Model: PresensiSession (untuk Guru)

```bash
php artisan make:model PresensiSession -m
```

**File: `app/Models/PresensiSession.php`**

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class PresensiSession extends Model
{
    use HasFactory;

    protected $table = 'presensi_sessions';

    protected $fillable = [
        'guru_id',
        'kelas',
        'qr_code',
        'qr_token',
        'latitude',
        'longitude',
        'radius',        // in meters
        'started_at',
        'ended_at',
        'status',        // 'active', 'closed'
    ];

    protected $casts = [
        'started_at' => 'datetime',
        'ended_at' => 'datetime',
    ];

    public function attendances()
    {
        return $this->hasMany(Attendance::class, 'qr_session_id');
    }
}
```

### ✓ Create Model: PresensiScan (untuk track individual scans)

```bash
php artisan make:model PresensiScan -m
```

**File: `app/Models/PresensiScan.php`**

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PresensiScan extends Model
{
    protected $table = 'presensi_scans';

    protected $fillable = [
        'siswa_id',
        'session_id',
        'qr_code',
        'latitude',
        'longitude',
        'accuracy',
        'distance_from_class',
        'status',        // 'success', 'failed', 'outside_radius'
        'error_message',
    ];

    public function siswa()
    {
        return $this->belongsTo(Siswa::class);
    }

    public function session()
    {
        return $this->belongsTo(PresensiSession::class);
    }
}
```

---

## 4️⃣ CONTROLLER SETUP

### ✓ File: `app/Http/Controllers/Api/AuthController.php`

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Siswa;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    // Login endpoint
    public function login(Request $request)
    {
        $validated = $request->validate([
            'nis' => 'required|string',
            'password' => 'required|string|min:6',
        ]);

        // Find siswa by NIS
        $siswa = Siswa::where('nis', $validated['nis'])->first();

        if (!$siswa || !Hash::check($validated['password'], $siswa->password)) {
            return response()->json([
                'message' => 'NIS atau password salah'
            ], 401);
        }

        if ($siswa->status !== 'active') {
            return response()->json([
                'message' => 'Akun tidak aktif'
            ], 403);
        }

        // Generate token
        $token = $siswa->createToken('mobile-app')->plainTextToken;

        return response()->json([
            'token' => $token,
            'user' => [
                'id' => $siswa->id,
                'name' => $siswa->name,
                'nis' => $siswa->nis,
                'kelas' => $siswa->kelas,
            ]
        ], 200);
    }

    // Get current user
    public function me(Request $request)
    {
        $siswa = $request->user();

        return response()->json([
            'data' => [
                'id' => $siswa->id,
                'name' => $siswa->name,
                'nis' => $siswa->nis,
                'kelas' => $siswa->kelas,
                'email' => $siswa->email,
            ]
        ], 200);
    }

    // Logout
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil'
        ], 200);
    }
}
```

### ✓ File: `app/Http/Controllers/Api/PresensiController.php`

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\PresensiSession;
use App\Models\PresensiScan;
use Illuminate\Http\Request;
use Geotools\Geotools;

class PresensiController extends Controller
{
    // Scan QR untuk presensi (MAIN ENDPOINT)
    public function scan(Request $request)
    {
        $validated = $request->validate([
            'qr_code' => 'required|string',
            'latitude' => 'required|numeric',
            'longitude' => 'required|numeric',
            'accuracy' => 'required|numeric',
        ]);

        $siswa = $request->user();
        $today = now()->toDateString();

        // Check if sudah presensi hari ini
        $existing = Attendance::where('siswa_id', $siswa->id)
            ->where('date', $today)
            ->first();

        if ($existing) {
            return response()->json([
                'message' => 'Anda sudah melakukan presensi hari ini'
            ], 409);
        }

        // Find active session dengan QR code ini
        $session = PresensiSession::where('qr_code', $validated['qr_code'])
            ->where('status', 'active')
            ->first();

        if (!$session) {
            return response()->json([
                'message' => 'QR Code tidak ditemukan atau sudah expired'
            ], 410);
        }

        // Check distance dari lokasi class
        $distance = $this->calculateDistance(
            $validated['latitude'],
            $validated['longitude'],
            $session->latitude,
            $session->longitude
        );

        if ($distance > $session->radius) {
            return response()->json([
                'message' => 'Anda berada di luar area sekolah'
            ], 422);
        }

        // Record scan attempt
        PresensiScan::create([
            'siswa_id' => $siswa->id,
            'session_id' => $session->id,
            'qr_code' => $validated['qr_code'],
            'latitude' => $validated['latitude'],
            'longitude' => $validated['longitude'],
            'accuracy' => $validated['accuracy'],
            'distance_from_class' => $distance,
            'status' => 'success',
        ]);

        // Determine status: hadir vs terlambat
        $now = now();
        $sessionTime = $session->started_at;
        $status = $now->diffInMinutes($sessionTime) <= 15 ? 'hadir' : 'terlambat';

        // Create attendance record
        $attendance = Attendance::create([
            'siswa_id' => $siswa->id,
            'date' => $today,
            'time_in' => $now,
            'status' => $status,
            'latitude' => $validated['latitude'],
            'longitude' => $validated['longitude'],
            'accuracy' => $validated['accuracy'],
            'qr_session_id' => $session->id,
        ]);

        return response()->json([
            'message' => 'Presensi berhasil',
            'data' => [
                'status' => $status,
                'time' => $attendance->time_in->format('H:i:s'),
                'attendance_status' => $status === 'hadir' ? 'Hadir' : 'Terlambat',
            ]
        ], 200);
    }

    // Get status presensi hari ini
    public function today(Request $request)
    {
        $siswa = $request->user();
        $today = now()->toDateString();

        $attendance = Attendance::where('siswa_id', $siswa->id)
            ->where('date', $today)
            ->first();

        return response()->json([
            'data' => [
                'status' => $attendance?->status ?? 'belum_presensi',
                'date' => $today,
                'time' => $attendance?->time_in?->format('H:i:s') ?? null,
            ]
        ], 200);
    }

    // Get history presensi
    public function history(Request $request)
    {
        $siswa = $request->user();
        $limit = $request->query('limit', 5);

        $records = Attendance::where('siswa_id', $siswa->id)
            ->orderBy('date', 'desc')
            ->limit($limit)
            ->get(['date', 'status']);

        return response()->json([
            'data' => $records->map(fn($r) => [
                'date' => $r->date->format('Y-m-d'),
                'status' => $r->status,
            ])
        ], 200);
    }

    // Helper: calculate distance
    private function calculateDistance($lat1, $lon1, $lat2, $lon2)
    {
        $earthRadius = 6371000; // meters

        $dLat = deg2rad($lat2 - $lat1);
        $dLon = deg2rad($lon2 - $lon1);

        $a = sin($dLat / 2) * sin($dLat / 2) +
             cos(deg2rad($lat1)) * cos(deg2rad($lat2)) *
             sin($dLon / 2) * sin($dLon / 2);

        $c = 2 * asin(sqrt($a));
        $distance = $earthRadius * $c;

        return $distance;
    }

    // ... Guru methods: startSession, generateQR, etc.
}
```

---

## 5️⃣ SEEDER UNTUK TEST DATA

### ✓ Create Seeder

```bash
php artisan make:seeder SiswaSeeder
```

**File: `database/seeders/SiswaSeeder.php`**

```php
<?php

namespace Database\Seeders;

use App\Models\Siswa;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class SiswaSeeder extends Seeder
{
    public function run(): void
    {
        // Test account untuk Flutter
        Siswa::create([
            'nis' => '12345',
            'name' => 'Budi Santoso',
            'email' => 'budi@school.local',
            'password' => Hash::make('password123'),
            'kelas' => '10A',
            'status' => 'active',
        ]);

        // Add more test data
        Siswa::create([
            'nis' => '12346',
            'name' => 'Siti Nur Azizah',
            'email' => 'siti@school.local',
            'password' => Hash::make('password123'),
            'kelas' => '10A',
            'status' => 'active',
        ]);
    }
}
```

### ✓ Run migrations & seeder

```bash
php artisan migrate
php artisan db:seed --class=SiswaSeeder
```

---

## 6️⃣ MIDDLEWARE & CORS SETUP

### ✓ File: `config/cors.php`

```php
'allowed_origins' => [
    'localhost',
    '127.0.0.1',
    '192.168.8.155',      // Laptop WiFi IP
    '10.0.2.2',           // Android emulator
],

'allowed_methods' => ['*'],

'allowed_headers' => ['*'],

'max_age' => 0,

'supports_credentials' => false,
```

### ✓ File: `app/Http/Middleware/HandleCors.php` (jika custom)

Biasanya Laravel default sudah cukup. Tapi kalau ada issue, tambahkan:

```php
Header('Access-Control-Allow-Origin: *');
Header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
Header('Access-Control-Allow-Headers: Content-Type, Authorization');
```

---

## 7️⃣ ENV FILE CONFIGURATION

**File: `.env`**

```env
APP_NAME=PresensiApp
APP_ENV=local
APP_DEBUG=true
APP_KEY=base64:xxxxx

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=presensi_db
DB_USERNAME=root
DB_PASSWORD=

# Sanctum
SANCTUM_STATEFUL_DOMAINS=localhost,127.0.0.1,192.168.8.155
SANCTUM_TOKEN_EXPIRATION=525600

# API
API_URL=http://192.168.8.155:8000
```

---

## 8️⃣ RUN VERIFICATION

### ✓ Test endpoint dengan curl/Postman

```bash
# 1. Test login
curl -X POST http://127.0.0.1:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{"nis":"12345","password":"password123"}'

# Response harusnya:
# {
#   "token": "abc123...",
#   "user": { "id": 1, "name": "Budi", ... }
# }

# 2. Test /me (dengan token)
curl -X GET http://127.0.0.1:8000/api/me \
  -H "Authorization: Bearer abc123..."

# 3. Test scan
curl -X POST http://127.0.0.1:8000/api/siswa/presensi/scan \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer abc123..." \
  -d '{
    "qr_code":"SESSION_123",
    "latitude":-6.2088,
    "longitude":106.8456,
    "accuracy":5.5
  }'
```

---

## 9️⃣ CHECKLIST FINAL

- [ ] `bootstrap/app.php` sudah include `api:` route
- [ ] Migrations sudah run (`php artisan migrate`)
- [ ] Seeder sudah run test account
- [ ] AuthController di-implement dengan proper auth logic
- [ ] PresensiController di-implement dengan business logic
- [ ] `.env` sudah configured dengan DB dan Sanctum
- [ ] Test `/api/login` endpoint berhasil return token
- [ ] Test `/api/me` endpoint dengan token berhasil
- [ ] CORS/Headers configured
- [ ] Database sharing: pastikan tabel struktur compatible dengan web app

---

## 🔟 DATABASE SHARING TIPS

Jika database sudah ada di web app:

1. **Check existing table structure** - cocokkan dengan migration di atas
2. **Update model fillable** - sesuaikan dengan column names yang ada
3. **Adjust migrations** - jangan run jika table sudah exist, gunakan `skipIfExists()`
4. **Sync password hashing** - pastikan password hashing sama (bcrypt)
5. **Run tests** - test login dengan akun dari web database

**Example jika tabel sudah exist:**

```php
// di migration, ganti:
Schema::create('siswas', ...) 

// dengan:
if (!Schema::hasTable('siswas')) {
    Schema::create('siswas', ...);
}
```

---

## ⏭️ NEXT STEPS

1. Setup files sesuai checklist di atas
2. Run migrations & seeder
3. Test API endpoints dari Postman
4. Update Flutter app untuk login
5. Test dari device/emulator

Good luck! 🚀

