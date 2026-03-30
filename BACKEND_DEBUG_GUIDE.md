# 🔧 Backend Login Debug - Isolasi Masalah

## 📍 Langkah 1: Test Backend DULU (Sebelum Flutter)

Jangan test dari Flutter dulu! Test dari PowerShell terlebih dahulu untuk isolasi masalah.

### Command Test Login Endpoint

```powershell
curl.exe -X POST "http://10.73.107.131:8000/api/login" `
  -H "Content-Type: application/json" `
  -H "Accept: application/json" `
  -d "{\"nis\":\"12345\",\"password\":\"123456\"}"
```

### Expected Response (✅ Benar)

```json
{
  "token": "xxx",
  "user": {
    "id": 1,
    "name": "Ilan",
    "nis": "12345",
    "role": "siswa",
    "kelas": "10A"
  }
}
```

### ❌ Common Errors & Solutions

#### Error 1: HTTP 302 Found (Redirect)
```
Response: 302 Found
Headers: location: /
Body: HTML redirect page
```

**Penyebab:**
- Route login masih di `web.php` (bukan api.php)
- Ada middleware redirect (web, guest middleware)
- Route handler masih pakai `redirect()` function

**Fix:**
```php
// ❌ SALAH - di routes/web.php
Route::post('/login', [AuthController::class, 'login']);

// ✅ BENAR - di routes/api.php
Route::post('/login', [AuthController::class, 'login']);
```

---

#### Error 2: HTTP 404 Not Found
```
Response: 404 Not Found
```

**Penyebab:**
- Endpoint `/api/login` tidak terdaftar
- Route belum dibuat

**Fix:**
```bash
php artisan route:list --path=api/login -vv
```
Jika tidak muncul, tambahkan di `routes/api.php`:
```php
Route::post('/login', [AuthController::class, 'login']);
```

---

#### Error 3: HTTP 405 Method Not Allowed
```
Response: 405 Method Not Allowed
```

**Penyebab:**
- Route terdaftar tapi untuk method salah (GET daripada POST)

**Fix:**
```php
// ❌ SALAH
Route::get('/login', ...);

// ✅ BENAR
Route::post('/login', ...);
```

---

#### Error 4: HTTP 500 Internal Server Error
```
Response: 500 Internal Server Error
{
  "message": "Server Error",
  "exception": "..."
}
```

**Penyebab:**
- Controller method error
- Database connection error
- Model error

**Fix:**
- Cek Laravel logs: `storage/logs/laravel.log`
- Cek database connection
- Cek AuthController syntax

---

#### Error 5: HTTP 422 Unprocessable Entity
```
Response: 422
{
  "message": "...",
  "errors": {
    "nis": ["NIS harus diisi"],
    "password": ["Password harus diisi"]
  }
}
```

**Penyebab:**
- Validation error (input tidak sesuai requirement)

**Fix:**
- Pastikan NIS & password dikirim dengan key yang benar
- Check validation rules di AuthController

---

## 📍 Langkah 2: Jika Curl Test Berhasil (Response 200 + JSON)

Berarti backend OK. Masalah di Flutter / network.

### Test dari HP Browser

Buka di HP browser:
```
http://10.73.107.131:8000/api/login
```

Seharusnya error (karena GET, bukan POST), tapi minimal confirm server accessible dari HP.

Jika HP browser **tidak bisa akses** `http://10.73.107.131:8000`:
- Check firewall Windows (port 8000 blocked)
- Check Wi-Fi network (HP & laptop sama network?)
- Check Laravel server status

---

## 📍 Langkah 3: Debug dari Flutter

Setelah backend test OK dari curl, jalankan app:

```bash
flutter run
```

Lihat console output untuk:
```
🔐 Login attempt: NIS=12345
📦 Response: {...}
✅ Login success
```

Atau error log:
```
🔴 DioException: badResponse
   Status: 302
   Message: Found
   Data: <!DOCTYPE html>
```

---

## 🔍 Laravel AuthController Checklist

Pastikan `app/Http/Controllers/Api/AuthController.php` punya:

```php
<?php
namespace App\Http\Controllers\Api;

use Illuminate\Http\Request;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        // 1. ✅ Validasi input
        $validated = $request->validate([
            'nis' => ['required', 'string'],
            'password' => ['required', 'string', 'min:6'],
        ]);

        // 2. ✅ Cari user
        $user = \App\Models\User::where('nis', $validated['nis'])->first();

        // 3. ✅ Check password
        if (!$user || !\Illuminate\Support\Facades\Hash::check($validated['password'], $user->password)) {
            // Return JSON, bukan redirect!
            return response()->json(['message' => 'NIS atau password salah'], 401);
        }

        // 4. ✅ Generate token
        $token = $user->createToken('mobile')->plainTextToken;

        // 5. ✅ Return JSON response, BUKAN redirect()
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
}
```

**Key Rules:**
- ✅ ALWAYS return `response()->json(...)`
- ❌ NEVER use `redirect()`
- ❌ NEVER use `view()`
- ✅ Return status code (200, 401, 422, etc)

---

## 🚀 Quick Debug Flow

```
1. Test curl di PowerShell
   ├─ ✅ 200 + JSON → Backend OK, cek Flutter network/firewall
   ├─ ❌ 302 Redirect → Fix route/middleware
   ├─ ❌ 404 Not Found → Create route
   └─ ❌ 500 Error → Check Laravel logs

2. Test browser di HP
   ├─ ✅ Error (normal) → HP network OK
   └─ ❌ Cannot reach → Firewall/network issue

3. Test Flutter app
   └─ Lihat console log (🔐, 📦, ✅, ❌)
```

---

## 📝 File Reference

- `app/Http/Controllers/Api/AuthController.php` - Controller yang harus benar
- `routes/api.php` - Route yang harus benar
- `storage/logs/laravel.log` - Check logs jika error 500

---

**Next: Share curl test result jika masih error!** 🎯

