# ✅ Checklist untuk Perbaikan Backend Laravel

## 🎯 Status Sekarang
- Debug screen menunjukkan: **API 401 (Unauthorized)**
- Artinya: Server **terjangkau** ✓, tapi endpoint membutuhkan authentication ✓
- Masalah: `POST /api/login` masih **redirect 302** ke `/` dengan HTML (bukan JSON)

## 🔧 Steps yang Perlu Dilakukan di Laravel

### 1. ✅ Pastikan Sanctum Terinstall
```bash
composer require laravel/sanctum
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
php artisan migrate
```

### 2. ✅ Setup Model User dengan Sanctum
Di `app/Models/User.php`:
```php
use Laravel\Sanctum\HasApiTokens;

class User extends Model
{
    use HasApiTokens, HasFactory, Notifiable;
    
    // ... existing code ...
}
```

### 3. ✅ Check Routes Configuration
Di `bootstrap/app.php` (Laravel 11) atau `routes/web.php`:
- Pastikan `routes/api.php` di-register dengan benar
- Pastikan prefix `/api` tidak di-override dengan redirect

### 4. ✅ Update `routes/api.php`
- Copy isi dari file: `LARAVEL_API_ROUTES_TEMPLATE.php`
- Atau minimal pastikan:
  ```php
  Route::post('/login', [AuthController::class, 'login']);
  ```
  Tanpa middleware `web`, `guest`, atau redirect

### 5. ✅ Update `app/Http/Controllers/Api/AuthController.php`
- Copy dari file: `LARAVEL_AUTH_CONTROLLER_TEMPLATE.php`
- Key points:
  - `login()` harus `return response()->json(...)` **bukan redirect()**
  - Gunakan `$user->createToken('mobile')` untuk generate token
  - Response format HARUS:
    ```json
    {
      "token": "...",
      "user": {
        "id": 1,
        "name": "...",
        "nis": "...",
        "role": "...",
        "kelas": "..."
      }
    }
    ```

### 6. ✅ Check Middleware di Route
Pastikan `POST /api/login` **TIDAK** punya middleware seperti:
- `web` (web middleware punya session redirect)
- `guest` (redirect jika sudah login)
- `auth:web` (hanya untuk web auth)

Route harus di grup `api` middleware saja (atau tanpa middleware untuk public endpoint).

### 7. ✅ Configure CORS dan Sanctum Stateful
Di `config/cors.php`:
```php
'supports_credentials' => true,
'allowed_origins' => ['*'], // atau specific IP: '10.73.107.131'
```

Di `config/sanctum.php`:
```php
'stateful' => [
    'localhost',
    '127.0.0.1',
    '10.73.107.131', // Laptop IP
],
```

### 8. ✅ Handle Validation Errors (harus JSON)
Di `app/Http/Exceptions/Handler.php`, pastikan validation errors return JSON:
```php
protected function invalidJson($request, ValidationException $exception)
{
    return response()->json(
        $exception->errors(),
        $exception->status
    );
}
```

### 9. ✅ Clear Cache dan Restart
```bash
php artisan optimize:clear
php artisan serve --host=0.0.0.0 --port=8000
```

### 10. ✅ Test Endpoint dari PowerShell
```powershell
curl.exe -X POST "http://10.73.107.131:8000/api/login" `
  -H "Content-Type: application/json" `
  -H "Accept: application/json" `
  -d "{\"nis\":\"12345\",\"password\":\"123456\"}"
```

**Hasil yang diharapkan:**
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

**Jika masih 302 redirect:**
- Cek route mana yang handle `/api/login` (gunakan `php artisan route:list --path=api/login -vv`)
- Pastikan middleware tidak ada yang redirect

---

## 📝 File Referensi yang Sudah Saya Buat

1. **`LARAVEL_AUTH_CONTROLLER_TEMPLATE.php`**
   - Template AuthController yang benar untuk mobile
   - Copy-paste ke: `app/Http/Controllers/Api/AuthController.php`

2. **`LARAVEL_API_ROUTES_TEMPLATE.php`**
   - Template routes/api.php yang benar
   - Update: `routes/api.php`

3. **Database Schema yang Dibutuhkan**
   - Tabel `users` harus punya kolom: `nis`, `password`, `role`, `kelas`
   - Contoh migration:
   ```php
   Schema::create('users', function (Blueprint $table) {
       $table->id();
       $table->string('nis')->unique();
       $table->string('name');
       $table->string('email')->unique()->nullable();
       $table->string('password');
       $table->enum('role', ['siswa', 'guru', 'admin'])->default('siswa');
       $table->string('kelas')->nullable();
       $table->timestamps();
   });
   ```

---

## 🚀 Next Steps

1. **Apply template ke AuthController dan routes/api.php**
2. **Run `php artisan optimize:clear`**
3. **Restart Laravel: `php artisan serve --host=0.0.0.0 --port=8000`**
4. **Test dari PowerShell (curl command di atas)**
5. **Jalankan debug screen dari Flutter**
6. **Cek output, seharusnya sekarang "Connected ✓" (hijau)**

---

**Kalau masih ada error, screenshot output dari:**
- `curl.exe` test result
- Debug screen dari Flutter
- Laravel logs: `storage/logs/laravel.log`

Nanti saya bantu debug lebih lanjut! 🎯

