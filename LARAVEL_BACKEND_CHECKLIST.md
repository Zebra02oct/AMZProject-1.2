## 🔍 LARAVEL BACKEND CHECKLIST - Data Siswa Tidak Terambil

**Tanggal**: March 30, 2026  
**Issue**: Flutter tidak berhasil mengambil data siswa dari `/api/me` endpoint

---

## 📋 Checklist Laravel Backend

### 1. ✅ Pastikan Routes API Terdaftar dengan Benar

**File**: `routes/api.php`

```php
// HARUS MENGGUNAKAN MIDDLEWARE 'auth:sanctum' untuk protected endpoints
Route::middleware('auth:sanctum')->group(function () {
    // Endpoint untuk mengambil data user
    Route::get('/me', [AuthController::class, 'me']);
    
    // Endpoints untuk presensi
    Route::prefix('siswa/presensi')->group(function () {
        Route::get('/today', [PresensiController::class, 'today']);
        Route::get('/history', [PresensiController::class, 'history']);
        Route::post('/scan', [PresensiController::class, 'scan']);
    });
});

// Login endpoint (PUBLIC - tidak perlu auth)
Route::post('/login', [AuthController::class, 'login']);
```

**Perintah untuk cek routes:**
```bash
cd C:\laragon\www\admin-web
php artisan route:list | grep -E 'api/(me|siswa|login)'
```

**Yang harus muncul di list:**
- `POST   /api/login` (public)
- `GET    /api/me` (protected, requires sanctum token)
- `GET    /api/siswa/presensi/today` (protected)
- `GET    /api/siswa/presensi/history` (protected)

---

### 2. ✅ Cek AuthController - Method `me()`

**File**: `app/Http/Controllers/AuthController.php`

Method `me()` harus mengembalikan user data dengan format yang cocok dengan Flutter:

```php
class AuthController extends Controller {
    // Endpoint: GET /api/me
    // Returns: User data yang match dengan UserData.fromJson() di Flutter
    public function me(Request $request)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json(['message' => 'Unauthorized'], 401);
            }
            
            // Format yang diharapkan Flutter:
            return response()->json([
                'data' => [
                    'user_id'  => $user->id,           // ← PENTING: field name harus 'user_id'
                    'name'     => $user->name,
                    'nis'      => $user->nis,          // ← PENTING: harus ada field 'nis'
                    'kelas_id' => $user->kelas_id,     // ← PENTING: field name harus 'kelas_id'
                ]
            ]);
        } catch (\Exception $e) {
            Log::error('AuthController@me error: ' . $e->getMessage());
            return response()->json(['message' => 'Error: ' . $e->getMessage()], 500);
        }
    }
}
```

**Catatan Penting**:
- Response harus memiliki structure: `{ "data": { ... } }`
- Field names harus EXACT sesuai dengan Flutter:
  - `user_id` (bukan `id`)
  - `name`
  - `nis`
  - `kelas_id` (bukan hanya `kelas`)

---

### 3. ✅ Cek Model User - Harus Punya Relasi dengan Siswa/Kelas

**File**: `app/Models/User.php`

```php
class User extends Authenticatable
{
    // ... existing code ...
    
    protected $fillable = [
        'name',
        'email',
        'nis',
        'password',
        'kelas_id',  // ← PENTING: User harus punya kelas_id
        // ... other fields ...
    ];
    
    // Relationship ke Kelas
    public function kelas()
    {
        return $this->belongsTo(Kelas::class);
    }
}
```

---

### 4. ✅ Cek Login Endpoint - Harus Return Token dengan Format Correct

**File**: `app/Http/Controllers/AuthController.php`

Method `login()` harus return:

```php
public function login(Request $request)
{
    // Validate input
    $credentials = $request->validate([
        'nis_or_email' => 'required|string',
        'password'     => 'required|string',
    ]);

    // Find user by NIS or Email
    $user = User::where('nis', $credentials['nis_or_email'])
                ->orWhere('email', $credentials['nis_or_email'])
                ->first();

    // Check password
    if (!$user || !Hash::check($credentials['password'], $user->password)) {
        return response()->json(['message' => 'Unauthorized'], 401);
    }

    // Generate Sanctum token
    $token = $user->createToken('api-token')->plainTextToken;

    // Return format yang diharapkan Flutter
    return response()->json([
        'token' => $token,  // ← Format: "1|abc123xyz"
        'user' => [
            'id'    => $user->id,
            'name'  => $user->name,
            'nis'   => $user->nis,
            'kelas' => $user->kelas_id,  // ← Dapat juga kirim kelas_id
        ]
    ]);
}
```

---

### 5. ✅ Pastikan Sanctum Config Sudah Setup

**File**: `config/sanctum.php`

```php
'stateful' => explode(',', env('SANCTUM_STATEFUL_DOMAINS', 'localhost,127.0.0.1,127.0.0.1:8000')),

// Tambahkan device IP jika diperlukan
'stateful' => explode(',', env(
    'SANCTUM_STATEFUL_DOMAINS',
    'localhost,127.0.0.1,127.0.0.1:8000,10.73.107.131'  // ← Tambahkan IP device
)),
```

---

### 6. ✅ Cek Middleware - auth:sanctum di Route

**File**: `routes/api.php`

```php
// PENTING: Protected routes HARUS punya 'auth:sanctum' middleware
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    // ... other protected routes
});

// PUBLIC route untuk login
Route::post('/login', [AuthController::class, 'login']);
```

---

### 7. ✅ Cek CORS Configuration (Jika ada masalah cross-origin)

**File**: `config/cors.php`

```php
'paths' => ['api/*'],
'allowed_methods' => ['*'],
'allowed_origins' => ['*'],  // Atau specific: ['http://10.73.107.131:*']
'allowed_headers' => ['*'],
```

---

### 8. ✅ Cek PresensiController (untuk endpoints presensi)

**File**: `app/Http/Controllers/PresensiController.php`

```php
class PresensiController extends Controller
{
    // Endpoint: GET /api/siswa/presensi/today
    public function today(Request $request)
    {
        try {
            $user = $request->user();
            
            $today = now()->toDateString();
            $presensi = Presensi::where('siswa_id', $user->nis)
                               ->whereDate('created_at', $today)
                               ->first();
            
            return response()->json([
                'data' => [
                    'status' => $presensi ? $presensi->status : 'belum_presensi',
                    'date'   => $today,
                ]
            ]);
        } catch (\Exception $e) {
            return response()->json(['message' => 'Error'], 500);
        }
    }

    // Endpoint: GET /api/siswa/presensi/history
    public function history(Request $request)
    {
        try {
            $user = $request->user();
            $limit = $request->query('limit', 10);
            
            $history = Presensi::where('siswa_id', $user->nis)
                              ->orderBy('created_at', 'desc')
                              ->limit($limit)
                              ->get(['created_at as date', 'status']);
            
            return response()->json([
                'data' => $history
            ]);
        } catch (\Exception $e) {
            return response()->json(['message' => 'Error'], 500);
        }
    }
}
```

---

## 🧪 Testing Endpoints Dengan Postman/cURL

### 1. Test Login
```bash
curl -X POST http://10.73.107.131:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "nis_or_email": "12345",
    "password": "password123"
  }'

# Response yang diharapkan:
{
  "token": "1|abc123xyz...",
  "user": {
    "id": 1,
    "name": "Budi Santoso",
    "nis": "12345",
    "kelas": "10A"
  }
}
```

### 2. Test /api/me (dengan token)
```bash
curl -X GET http://10.73.107.131:8000/api/me \
  -H "Authorization: Bearer 1|abc123xyz..." \
  -H "Content-Type: application/json"

# Response yang diharapkan:
{
  "data": {
    "user_id": 1,
    "name": "Budi Santoso",
    "nis": "12345",
    "kelas_id": "10A"
  }
}
```

### 3. Test /api/siswa/presensi/today
```bash
curl -X GET http://10.73.107.131:8000/api/siswa/presensi/today \
  -H "Authorization: Bearer 1|abc123xyz..." \
  -H "Content-Type: application/json"

# Response yang diharapkan:
{
  "data": {
    "status": "belum_presensi|hadir|terlambat|tidak_hadir",
    "date": "2026-03-30"
  }
}
```

---

## 🐛 Debug Steps Di Flutter Console

Ketika run Flutter, cari output ini di console:

```
🌐 [API] GET /me
📦 [API] Response type: <type>
📦 [API] Response: <response data>
```

### Jika error muncul:
```
🔴 [API] DioException on /me
   Type: <error type>
   Status: <status code>
   Message: <error message>
   Data: <response data>
```

**Error codes yang mungkin muncul:**
- `401 Unauthorized` → Token tidak valid atau expired
- `403 Forbidden` → User tidak punya permission
- `404 Not Found` → Endpoint tidak ada di routes
- `500 Internal Server Error` → Error di backend
- `Connection timeout` → Backend tidak running atau IP salah

---

## ✅ Checklist Eksekusi

- [ ] Routes `/api/me`, `/api/siswa/presensi/today`, `/api/siswa/presensi/history` terdaftar
- [ ] Semua routes menggunakan middleware `auth:sanctum`
- [ ] Login endpoint return token dengan format `"1|xxx"`
- [ ] `/api/me` return format: `{ "data": { "user_id", "name", "nis", "kelas_id" } }`
- [ ] User model punya relasi ke Kelas
- [ ] Sanctum sudah dikonfigurasi di `config/sanctum.php`
- [ ] CORS config allows Flutter app requests
- [ ] Test login di Postman berhasil
- [ ] Test `/api/me` di Postman berhasil dengan valid token
- [ ] Laravel backend running: `php artisan serve 0.0.0.0:8000`
- [ ] Flutter app IP setting cocok dengan laptop IP (cek `_defaultLanBaseUrl` di `api_service.dart`)
- [ ] Check Flutter console untuk 🌐 dan 📦 logs

---

## 🚀 Jika Masih Error

1. **Buka Dashboard Debug di Flutter app** (tombol 🔧 Debug di atas)
2. **Klik "Run Full Diagnostics"** - lihat output log
3. **Check error details** - cari 🔴 error messages
4. **Buka Postman/cURL** - test endpoint langsung ke Laravel
5. **Bandingkan response** - lihat field mana yang tidak cocok
6. **Fix Laravel backend** - sesuaikan field names dan structure
7. **Run Flutter app lagi** - test with debug log

---

**Generated**: March 30, 2026  
**Last Updated**: For debugging data siswa issue

