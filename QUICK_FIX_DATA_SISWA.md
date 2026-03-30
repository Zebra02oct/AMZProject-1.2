## 🚀 QUICK START - Data Siswa Debugging (TL;DR)

**Problem**: Data siswa tidak berhasil diambil di Flutter dashboard  
**Time to solve**: ~15 minutes

---

## ⚡ Step-by-Step Quick Fix

### Step 1: Cek Backend Running (30 detik)
```bash
cd C:\laragon\www\admin-web
php artisan serve 0.0.0.0:8000
```

✅ Harus lihat output: `Laravel development server started`

---

### Step 2: Cek IP Address (1 menit)
```bash
ipconfig
```

Cari: **IPv4 Address** di WiFi section  
Contoh output: `192.168.8.155`

Update di Flutter:
```dart
// File: lib/services/api_service.dart (line ~9)
static const String _defaultLanBaseUrl = 'http://192.168.8.155:8000/api';
```

---

### Step 3: Run Flutter (2 menit)
```bash
cd C:\Users\62822\Downloads\fluterproject
flutter run
```

Buka app → Login → Dashboard loads

---

### Step 4: Check Console Output (3 menit)

**Look for this pattern:**
```
✅ 🌐 [API] GET /me
✅ 📦 [API] Response: {data: {user_id: 1, name: Budi, ...}}
✅ Profile loads with user data
```

**If error, look for:**
```
❌ 🔴 [API] DioException on /me
   Type: ???
   Status: ???
```

---

## 🔍 Error to Solution Mapping

| Error | Cause | Fix |
|-------|-------|-----|
| `connectionError` | Backend not running | Run `php artisan serve 0.0.0.0:8000` |
| `connectionError` | Wrong IP | Update `_defaultLanBaseUrl` in `api_service.dart` |
| `401 Unauthorized` | Invalid token | Login again or clear SharedPreferences |
| `404 Not Found` | Route not registered | Check routes in Laravel `api.php` |
| Response parse error | Wrong field names | Ensure Laravel returns: `{data: {user_id, name, nis, kelas_id}}` |

---

## 📋 Laravel API Requirements

**File**: `routes/api.php`
```php
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::get('/siswa/presensi/today', [PresensiController::class, 'today']);
    Route::get('/siswa/presensi/history', [PresensiController::class, 'history']);
});
```

**File**: `app/Http/Controllers/AuthController.php`
```php
// Must return exact format:
public function me(Request $request)
{
    return response()->json([
        'data' => [
            'user_id'  => $request->user()->id,          // NOT 'id'
            'name'     => $request->user()->name,
            'nis'      => $request->user()->nis,
            'kelas_id' => $request->user()->kelas_id,    // NOT 'kelas'
        ]
    ]);
}
```

---

## 🧪 Manual Test dengan cURL

```bash
# 1. Login
curl -X POST http://192.168.8.155:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{"nis_or_email": "12345", "password": "password"}'

# Copy token from response

# 2. Test /api/me
curl -X GET http://192.168.8.155:8000/api/me \
  -H "Authorization: Bearer 1|YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"

# Should return:
# {"data":{"user_id":1,"name":"Budi","nis":"12345","kelas_id":"10A"}}
```

---

## 🔧 Debug Dashboard in Flutter

1. **Open app** → tap ⋮ menu → **🔧 Debug**
2. **Click** "Run Full Diagnostics"
3. **Look for**:
   - ✅ `API Configuration` section
   - ✅ `Test Endpoints` buttons
   - ✅ `Debug Log` output
4. **Test individual endpoints** one by one
5. **Check Dashboard State** section for controller data

---

## 📁 Documentation Files Created

1. **LARAVEL_BACKEND_CHECKLIST.md** ← Complete Laravel setup checklist
2. **FLUTTER_CONSOLE_DEBUG_GUIDE.md** ← How to read Flutter console logs
3. **FLUTTER_LARAVEL_API_MAPPING.md** ← Request/response mapping details
4. **QUICK_FIX_DATA_SISWA.md** ← THIS FILE

---

## ✅ Final Verification

After fixes, run this command in both terminals:

**Terminal 1 (Laravel)**:
```bash
cd C:\laragon\www\admin-web
php artisan serve 0.0.0.0:8000
```

**Terminal 2 (Flutter)**:
```bash
cd C:\Users\62822\Downloads\fluterproject
flutter run
```

**Then**:
- ✅ App loads
- ✅ Login successful
- ✅ Dashboard shows user name, NIS, kelas
- ✅ Status Hari Ini card shows status
- ✅ Riwayat Terakhir shows attendance history
- ✅ 🔧 Debug page shows all green lights

---

**If still error**: 
→ Check `FLUTTER_CONSOLE_DEBUG_GUIDE.md` section "Error Scenarios"

**If Laravel issue**:
→ Check `LARAVEL_BACKEND_CHECKLIST.md` full checklist

---

Generated: March 30, 2026

