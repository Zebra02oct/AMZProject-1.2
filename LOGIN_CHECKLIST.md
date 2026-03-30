# ☑️ Interactive Login Debug Checklist

Ikuti checklist ini satu per satu. Centang (✅) setiap item setelah selesai.

---

## 🏁 PHASE 1: Backend Validation (5 menit)

### ☐ 1.1 Cek Route Terdaftar
**Jalankan:**
```powershell
cd C:\laragon\www\admin-web
php artisan route:list --path=api/login -vv
```

**Harusnya muncul:**
```
POST | api/login | Api\AuthController@login
```

✅ Jika ada → Lanjut 1.2  
❌ Jika tidak ada → Buka `routes/api.php`, tambahkan:
```php
Route::post('/login', [AuthController::class, 'login']);
```

### ☐ 1.2 Cek AuthController Exist
**File:** `app/Http/Controllers/Api/AuthController.php`

**Check:**
```php
class AuthController extends Controller
{
    public function login(Request $request) { ... }
}
```

✅ Jika ada → Lanjut 1.3  
❌ Jika tidak ada → Create file atau rename file yang ada

### ☐ 1.3 Cek Login Return JSON (CRITICAL!)
**File:** `app/Http/Controllers/Api/AuthController.php` → `login()` method

**Harus punya:**
```php
return response()->json([
    'token' => $token,
    'user' => [...]
], 200);
```

**TIDAK boleh punya:**
```php
❌ return redirect('/');
❌ return view('login');
❌ return response()->html(...);
```

✅ Benar → Lanjut 1.4  
❌ Salah → Fix method return type

### ☐ 1.4 Cek Sanctum Installed
**Jalankan:**
```powershell
cd C:\laragon\www\admin-web
composer show | findstr sanctum
```

**Harusnya ada output:** `laravel/sanctum`

✅ Ada → Lanjut 1.5  
❌ Tidak ada → Install:
```powershell
composer require laravel/sanctum
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
php artisan migrate
```

### ☐ 1.5 Cek User Model punya HasApiTokens
**File:** `app/Models/User.php`

**Harus ada:**
```php
use Laravel\Sanctum\HasApiTokens;

class User extends Model
{
    use HasApiTokens, ...
}
```

✅ Ada → Lanjut 1.6  
❌ Tidak ada → Tambahkan

### ☐ 1.6 Cek Database User Table
**Jalankan:**
```powershell
cd C:\laragon\www\admin-web
php artisan tinker
>>> \App\Models\User::first()
```

**Harusnya return data user:**
```
=> App\Models\User {
     id: 1,
     name: "Ilan",
     nis: "12345",
     password: "..."
   }
```

✅ Ada user → Lanjut 1.7  
❌ Tidak ada user → Buat user atau seed database

### ☐ 1.7 Clear Cache & Restart
**Jalankan:**
```powershell
cd C:\laragon\www\admin-web
php artisan optimize:clear
php artisan serve --host=0.0.0.0 --port=8000
```

✅ Server running → Lanjut PHASE 2

---

## 🧪 PHASE 2: Curl Test (2 menit)

### ☐ 2.1 Test dengan Curl
**Jalankan di PowerShell:**
```powershell
curl.exe -X POST "http://10.73.107.131:8000/api/login" `
  -H "Content-Type: application/json" `
  -H "Accept: application/json" `
  -d "{\"nis\":\"12345\",\"password\":\"123456\"}"
```

**Expected Result:**
```
HTTP/1.1 200 OK

{
  "token": "1|abc123xyz",
  "user": {
    "id": 1,
    "name": "Ilan",
    "nis": "12345"
  }
}
```

✅ Status 200 + JSON → Lanjut 2.2  
❌ Status error → Lihat tabel Troubleshooting di bawah

### ☐ 2.2 Verify Token Format
**Expected token format:** `1|xxxxx` (angka|huruf)

✅ Format benar → Lanjut PHASE 3  
❌ Format salah → Cek `createToken()` di AuthController

---

## 📱 PHASE 3: Flutter Test (5 menit)

### ☐ 3.1 Run Flutter App
**Jalankan:**
```bash
cd C:\Users\62822\Downloads\fluterproject
flutter run
```

### ☐ 3.2 Buka Debug Screen Dulu
- Tekan 🐛 (bug icon) di AppBar
- Verifikasi API Status = Connected ✓
- Close debug screen

### ☐ 3.3 Test Login
- Input NIS: `12345`
- Input Password: `123456`
- Tekan Masuk

**Lihat Console Output:**

```
🔐 Login attempt: NIS=12345
📦 Response: {"token": "...", "user": {...}}
✅ Login success
```

✅ Semua berwarna benar & ada ✅ → Berhasil! 🎉  
❌ Ada error → Share output console

### ☐ 3.4 Verifikasi Dashboard Terbuka
**Expected:** App redirect ke Dashboard page

✅ Dashboard terbuka → LOGIN BERHASIL! 🎉  
❌ Masih error → Lihat tabel Troubleshooting

---

## 🚨 Troubleshooting

### Jika Curl Return 302 (Redirect)
```
HTTP/1.1 302 Found
Location: /
```

**Penyebab:** Route masih di `web.php` atau ada middleware redirect  
**Fix:**
1. Pastikan route ada di `routes/api.php`, bukan `web.php`
2. Hapus middleware `web` atau `guest` dari route ini
3. Run `php artisan optimize:clear`

### Jika Curl Return 404 (Not Found)
```
HTTP/1.1 404 Not Found
```

**Penyebab:** Route tidak terdaftar  
**Fix:**
1. Pastikan `routes/api.php` terbuka
2. Tambahkan: `Route::post('/login', [AuthController::class, 'login']);`
3. Run `php artisan optimize:clear`

### Jika Curl Return 401 (Unauthorized)
```
HTTP/1.1 401 Unauthorized
{"message": "NIS atau password salah"}
```

**Penyebab:** NIS atau password tidak cocok  
**Fix:**
1. Cek NIS yang ada di database: `php artisan tinker` → `\App\Models\User::first()`
2. Gunakan NIS & password yang benar untuk test
3. Atau buat user baru dengan seeder

### Jika Curl Return 500 (Server Error)
```
HTTP/1.1 500 Internal Server Error
```

**Penyebab:** Error di controller / database / model  
**Fix:**
1. Cek logs: `storage/logs/laravel.log`
2. Cek syntax di `AuthController` → `login()` method
3. Run `php artisan tinker` untuk test query manual

### Jika Flutter Console Punya Tanda ❌
```
🔴 DioException: badResponse
   Status: 302
   Message: Found
```

**Penyebab:** Backend masih return redirect (302)  
**Fix:**
1. Jalankan curl test dulu (cek di Phase 2)
2. Jika curl juga 302, fix backend dulu
3. Jika curl 200 tapi Flutter error, cek network/firewall HP

---

## ✅ Success Checklist

Semua harus ✅:
- ☑️ Curl test return 200 + JSON
- ☑️ Token format: `1|xxxxx`
- ☑️ Flutter console: `✅ Login success`
- ☑️ App redirect ke Dashboard
- ☑️ Token saved di SharedPreferences

---

## 📞 Stuck?

**Share ini di debug session:**
1. Output dari `php artisan route:list --path=api/login -vv`
2. Output dari curl test
3. Flutter console output (🔐, 📦, ✅, ❌)
4. Screenshot dari debug screen

---

**Status:** Siap untuk mulai dari PHASE 1 ☑️

