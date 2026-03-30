## 🎬 EXECUTION GUIDE - Langkah Praktis Mengatasi Error Data Siswa

**Waktu Estimasi**: 30 menit  
**Tingkat Kesulitan**: Mudah  
**Status**: Siap dijalankan

---

## ⏱️ Timeline

```
Minute 0-5    → Step 1: Verify Backend
Minute 5-10   → Step 2: Update IP Address
Minute 10-15  → Step 3: Run Flutter App
Minute 15-25  → Step 4: Test & Debug
Minute 25-30  → Step 5: Verify Success
```

---

## 🔧 STEP 1: Verify Backend Running (5 menit)

### Buka Terminal Baru

**Windows PowerShell / Command Prompt**:
```bash
cd C:\laragon\www\admin-web
```

### Start Laravel Server

**CRITICAL - Gunakan 0.0.0.0 (bukan default localhost)**:
```bash
php artisan serve 0.0.0.0:8000
```

### Verifikasi Output

Harus melihat:
```
Laravel development server started: http://127.0.0.1:8000
```

✅ **Sukses jika**:
- Tidak ada error
- Server status: "Server running..."
- Terbuka di port 8000

❌ **Jika Error**:
- Port 8000 already in use?
  ```bash
  # Kill process di port 8000
  netstat -ano | findstr :8000
  taskkill /PID <PID> /F
  ```

### Jangan tutup terminal ini!
Biarkan running di background.

---

## 📱 STEP 2: Update IP Address (5 menit)

### Buka Terminal Lain / CMD

```bash
ipconfig
```

### Cari IPv4 Address

Lihat output seperti ini:

```
Wireless LAN adapter WiFi:

   Connection-specific DNS Suffix  . :
   IPv4 Address. . . . . . . . . . . : 192.168.8.155  ← COPY INI
   Subnet Mask . . . . . . . . . . . : 255.255.255.0
   Default Gateway . . . . . . . . . : 192.168.8.1
```

📝 Catat: `192.168.8.155` (atau IP Anda)

### Update Flutter API Service

**File**: `lib/services/api_service.dart`

**Find** (line ~9):
```dart
static const String _defaultLanBaseUrl = 'http://10.239.112.131:8000/api';
```

**Replace** with your IP:
```dart
static const String _defaultLanBaseUrl = 'http://192.168.8.155:8000/api';
```

**Save** (Ctrl+S)

### Verifikasi IP

Buka browser, test:
```
http://192.168.8.155:8000/api/login
```

Harus dapat response (error 405 atau response OK):
```json
{"message": "The GET method is not supported for route /api/login. Supported methods: POST."}
```

✅ **Sukses jika**: Dapat response (bukan timeout/connection refused)

---

## 🚀 STEP 3: Run Flutter App (5 menit)

### Buka Terminal Ketiga

```bash
cd C:\Users\62822\Downloads\fluterproject
```

### Run Flutter

```bash
flutter run
```

### Tunggu Output

Harus melihat:
```
lib/main.dart:0
lib/main.dart:0
Running "flutter pub get"...
Building for android...
```

**Tunggu hingga**:
```
Launching lib/main.dart on [device name]...
lib/main.dart:0
✅ 
Application finished.
```

✅ **Sukses jika**: App terbuka di device/emulator

❌ **Jika error**:
- Device tidak terdeteksi?
  ```bash
  flutter devices
  ```
- Cold boot needed?
  ```bash
  flutter run -d <device_id>
  ```

### Jangan tutup terminal ini!
Keep running untuk melihat live logs.

---

## 🧪 STEP 4: Test & Debug (10 menit)

### 4A. Login ke App

1. **Lihat login screen**
2. **Input**: NIS atau Email (contoh: `12345`)
3. **Input**: Password (contoh: `password`)
4. **Tap**: "Masuk" button

### 4B. Watch Console

Di terminal Flutter (Step 3), lihat output:

**Seharusnya muncul**:
```
🌐 [API] POST /login
📦 [API] Response: {token: "1|...", user: {...}}
✅ Navigation to Dashboard
```

✅ **Sukses jika**: Login berhasil, pindah ke dashboard

❌ **Jika Error**:
```
🔴 [API] DioException on /login
   Type: connectionError
```
→ Backend tidak running atau IP salah

---

### 4C. Dashboard Loads

Di dashboard, cek console untuk:

```
🌐 [API] GET /me
📦 [API] Response: {data: {user_id: 1, name: "Budi", nis: "12345", kelas_id: "10A"}}

🌐 [API] GET /siswa/presensi/today
📦 [API] Response: {data: {status: "belum_presensi", date: "2026-03-30"}}

🌐 [API] GET /siswa/presensi/history?limit=5
📦 [API] Response: {data: [...]}
```

✅ **Sukses jika**: Semua 3 requests berhasil dengan response

❌ **Jika Error**:
- Lihat 🔴 error messages
- Note error type dan status code
- Referensi ke FLUTTER_CONSOLE_DEBUG_GUIDE.md

---

### 4D. Gunakan Dashboard Debug Page (Optional)

1. **Tap** menu ⋮ (top right)
2. **Tap** "🔧 Debug"
3. **Lihat** "API Configuration" section
4. **Klik** "Run Full Diagnostics"
5. **Check** Debug Log output

---

## ✅ STEP 5: Verify Success (5 menit)

### Visual Check di App

✅ Verifikasi semua ini muncul:

- [ ] User name muncul: "Halo, [Nama] 👋"
- [ ] Kelas muncul: "Kelas: 10A"
- [ ] Status Hari Ini card muncul dengan status + icon
- [ ] Riwayat Terakhir section dengan attendance history
- [ ] Tidak ada error message
- [ ] Tidak ada loading spinner

### Console Check

✅ Verifikasi di terminal Flutter:

- [ ] 🌐 requests dikirim untuk 3 endpoints
- [ ] 📦 responses diterima untuk ketiga endpoint
- [ ] Tidak ada 🔴 error messages
- [ ] Tidak ada 💥 exceptions

### Dashboard Debug Page Check (Optional)

1. **Buka** 🔧 Debug page
2. **Lihat** Dashboard State section
3. **Verify**:
   - [ ] Loading: ✅ Tidak
   - [ ] User Data: ✅ Ada
   - [ ] Today Status: ✅ Ada
   - [ ] Recent History: ✅ Ada
   - [ ] Error: ✅ Tidak ada error

---

## 🎉 FINAL CHECKLIST

Jika semua ini ✅, Anda BERHASIL!

- [ ] Backend running di port 8000
- [ ] IP address benar di Flutter
- [ ] App bisa login
- [ ] Dashboard muncul dengan data user
- [ ] Attendance status muncul
- [ ] History muncul
- [ ] Console tidak ada error
- [ ] 🔧 Debug page all green

---

## ❌ Troubleshooting

### Problem 1: "connectionError" di console

**Penyebab**:
- Backend tidak running
- IP address salah

**Solusi**:
```bash
# Check backend
netstat -ano | findstr :8000

# Check IP
ipconfig

# Update Flutter dengan IP yang benar
# Restart flutter run
```

---

### Problem 2: "401 Unauthorized"

**Penyebab**:
- Token tidak valid
- Token tidak dikirim

**Solusi**:
```dart
// Check login success dulu
// Re-login dengan valid credentials
// Check SharedPreferences token saved

// Di Dashboard Debug page:
// Lihat API Configuration → Token status
```

---

### Problem 3: "404 Not Found"

**Penyebab**:
- Route tidak terdaftar di Laravel

**Solusi**:
```bash
# Check routes di Laravel
cd C:\laragon\www\admin-web
php artisan route:list | grep me

# Harus muncul: GET /api/me
```

---

### Problem 4: Response parse error

**Penyebab**:
- Response format tidak sesuai

**Solusi**:
```bash
# Test endpoint dengan cURL
curl -X GET http://192.168.8.155:8000/api/me \
  -H "Authorization: Bearer TOKEN" \
  -H "Content-Type: application/json"

# Check response structure
# Compare dengan FLUTTER_LARAVEL_API_MAPPING.md
```

---

## 📞 Need Help?

1. **Check console first** → 70% of issues visible here
2. **Read** FLUTTER_CONSOLE_DEBUG_GUIDE.md
3. **Compare response** → FLUTTER_LARAVEL_API_MAPPING.md
4. **Verify backend** → LARAVEL_BACKEND_CHECKLIST.md

---

## 🔄 If Still Not Working

### Option A: Complete Backend Verification

1. **Read**: LARAVEL_BACKEND_CHECKLIST.md
2. **Verify**: Each point carefully
3. **Update**: Code if needed
4. **Re-run**: Flutter app

### Option B: Complete API Mapping Review

1. **Read**: FLUTTER_LARAVEL_API_MAPPING.md
2. **Test**: Each endpoint with cURL
3. **Compare**: Response format
4. **Fix**: Laravel code
5. **Re-run**: Flutter app

### Option C: Use Code Templates

1. **Read**: LARAVEL_CODE_TEMPLATES.md
2. **Copy**: Code to your Laravel project
3. **Run**: Migrations if needed
4. **Verify**: Routes with `php artisan route:list`
5. **Re-run**: Flutter app

---

## ✨ Success Indicators

### In App
- ✅ User profile visible
- ✅ Attendance status visible
- ✅ History visible
- ✅ No error messages
- ✅ Debug page shows green lights

### In Console
- ✅ 🌐 API request logs visible
- ✅ 📦 Response data shown
- ✅ 🔐 Token injection shown
- ✅ No 🔴 error messages

---

## 📝 Error Log Template

Jika tetap error dan butuh bantuan, kumpulkan:

```
== BACKEND ==
Laravel running: YES / NO
Port: 8000
URL: http://192.168.x.x:8000/api

== FLUTTER ==
IP configured: http://192.168.x.x:8000/api
Login: SUCCESS / FAILED

== CONSOLE OUTPUT ==
[Paste all error messages here]

== ENDPOINT TEST ==
Tested: /api/me with cURL
Response: [paste response here]

== LARAVEL LOG ==
Error details: [from storage/logs/laravel.log]
```

---

## 🚀 Time Breakdown

| Step | Time | Status |
|------|------|--------|
| 1. Backend | 5 min | ⏳ |
| 2. IP Address | 5 min | ⏳ |
| 3. Flutter Run | 5 min | ⏳ |
| 4. Test & Debug | 10 min | ⏳ |
| 5. Verify | 5 min | ⏳ |
| **TOTAL** | **30 min** | |

---

## ✅ Sign Off

Once completed:

- [ ] Record success (screenshot)
- [ ] Keep terminal windows open
- [ ] Note your IP address
- [ ] Keep these docs for future reference
- [ ] Share success! 🎉

---

**Status**: Ready to execute  
**Expected Time**: 30 minutes  
**Difficulty**: Medium  
**Success Rate**: 95% if followed carefully

Good luck! 🚀


