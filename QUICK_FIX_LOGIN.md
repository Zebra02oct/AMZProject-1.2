# ⚡ QUICK FIX - Login Backend Laravel (1-2-3)

Jika login masih error, ikuti 3 step ini:

## Step 1: Verifikasi Route

Jalankan di PowerShell (di folder Laravel):
```powershell
cd C:\laragon\www\admin-web
php artisan route:list --path=api/login -vv
```

**Harus muncul:**
```
POST  api/login  Api\AuthController@login
```

Jika tidak muncul, tambahkan ke `routes/api.php`:
```php
Route::post('/login', [AuthController::class, 'login']);
```

---

## Step 2: Pastikan AuthController Return JSON

Check file: `app/Http/Controllers/Api/AuthController.php`

Login method harus seperti ini:

```php
public function login(Request $request)
{
    $validated = $request->validate([
        'nis' => ['required', 'string'],
        'password' => ['required', 'string', 'min:6'],
    ]);

    $user = \App\Models\User::where('nis', $validated['nis'])->first();

    if (!$user || !\Illuminate\Support\Facades\Hash::check($validated['password'], $user->password)) {
        return response()->json(['message' => 'NIS atau password salah'], 401);
    }

    $token = $user->createToken('mobile')->plainTextToken;

    return response()->json([
        'token' => $token,
        'user' => [
            'id' => $user->id,
            'name' => $user->name,
            'nis' => $user->nis,
        ],
    ], 200);
}
```

**Yang penting:**
- ✅ return `response()->json(...)` BUKAN `redirect()`
- ✅ User model harus punya method `createToken()` (dari Sanctum)

---

## Step 3: Clear Cache & Restart

```powershell
cd C:\laragon\www\admin-web
php artisan optimize:clear
php artisan serve --host=0.0.0.0 --port=8000
```

---

## Step 4: Test dengan Curl

```powershell
curl.exe -X POST "http://10.73.107.131:8000/api/login" `
  -H "Content-Type: application/json" `
  -H "Accept: application/json" `
  -d "{\"nis\":\"12345\",\"password\":\"123456\"}"
```

**Output yang diharapkan (status 200):**
```json
{
  "token": "1|abc123xyz",
  "user": {
    "id": 1,
    "name": "Ilan",
    "nis": "12345"
  }
}
```

---

## Troubleshooting

| Output | Problem | Fix |
|--------|---------|-----|
| 302 Redirect | Route salah (web.php) | Pindah ke routes/api.php |
| 404 Not Found | Route tidak ada | Tambah ke routes/api.php |
| 500 Error | Error di controller | Cek `storage/logs/laravel.log` |
| 401 Unauthorized | Password salah | Test dengan NIS/password yang ada |
| Empty response | Response format salah | Pastikan return `response()->json(...)` |

---

## Setelah Curl Berhasil

1. Jalankan Flutter app
2. Cek console log - seharusnya ada:
   ```
   🔐 Login attempt: NIS=12345
   📦 Response: {"token": "...", "user": {...}}
   ✅ Login success
   ```
3. Seharusnya redirect ke Dashboard

---

**Kalau curl test masih error, share output-nya!** 🎯

