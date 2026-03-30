# 🎯 CRITICAL CHECKLIST - Backend Login Fix

**HANYA 3 YANG PERLU DICHECK DI BACKEND** - Jangan lebih dari itu!

---

## ✅ Check 1: Route Path

**File:** `routes/api.php`

**Must Have This Line:**
```php
Route::post('/login', [AuthController::class, 'login']);
```

**NOT This:**
```php
// ❌ SALAH - ini di web.php
Route::post('/login', [AuthController::class, 'login']);
```

**Verify dengan:**
```powershell
php artisan route:list --path=api/login -vv
```

Must output: `POST | api/login | Api\AuthController@login`

✅ **Status:** _____________

---

## ✅ Check 2: Controller Return Type

**File:** `app/Http/Controllers/Api/AuthController.php`

**Method `login()` Must Have:**
```php
return response()->json([
    'token' => $token,
    'user' => [...]
], 200);
```

**NOT Have:**
```php
❌ return redirect('/');
❌ return view('login');
❌ return redirect()->route('dashboard');
```

**Test dengan curl:**
```powershell
curl.exe -X POST "http://10.73.107.131:8000/api/login" `
  -H "Content-Type: application/json" `
  -H "Accept: application/json" `
  -d "{\"nis\":\"12345\",\"password\":\"123456\"}"
```

Must output: `{"token": "...", "user": {...}}`

NOT output: `302 Found` or `<html>...` redirect

✅ **Status:** _____________

---

## ✅ Check 3: Model Sanctum

**File:** `app/Models/User.php`

**Must Have This:**
```php
use Laravel\Sanctum\HasApiTokens;

class User extends Model
{
    use HasApiTokens, ...
}
```

**And in login() method:**
```php
$token = $user->createToken('mobile')->plainTextToken;
```

✅ **Status:** _____________

---

## 🚀 After Checks

```powershell
cd C:\laragon\www\admin-web
php artisan optimize:clear
php artisan serve --host=0.0.0.0 --port=8000
```

Then test curl command above.

---

## If Still Error

Run this to get logs:
```powershell
cd C:\laragon\www\admin-web
tail -f storage/logs/laravel.log
```

(Then try login, error will show in logs)

---

**Check all 3 above, then run curl test. Done! ✅**

