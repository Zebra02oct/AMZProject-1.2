## 🔍 FLUTTER CONSOLE DEBUG GUIDE - Menganalisis Error Data Siswa

**Status**: Data siswa tidak terambil di dashboard  
**Solusi**: Lihat Flutter console logs untuk menemukan root cause

---

## 📱 Cara Membuka Flutter Console Output

### Option 1: Terminal (Recommended)
```bash
cd C:\Users\62822\Downloads\fluterproject
flutter run
```

Console akan menampilkan live logs. Lihat output saat dashboard loading.

### Option 2: Android Studio / VS Code
- Buka bottom panel → Debug Console
- Run: `flutter run`
- Lihat semua output dari app

### Option 3: Flutter DevTools
```bash
cd C:\Users\62822\Downloads\fluterproject
flutter run
# Lalu tekan 'd' di terminal untuk open DevTools di browser
```

---

## 🔎 Apa yang Perlu Dicari di Console

### 1️⃣ API Request Logs
Cari output dengan prefix `🌐 [API]`:

```
🌐 [API] GET /me
```

**Artinya**: Flutter sedang mengirim request ke endpoint `/me`

---

### 2️⃣ Response Data Logs
Cari output dengan prefix `📦 [API]`:

```
📦 [API] Response type: Map<String, dynamic>
📦 [API] Response: {data: {user_id: 1, name: Budi Santoso, nis: 12345, kelas_id: 10A}}
```

**Artinya**: Response dari backend sudah diterima dengan benar

---

### 3️⃣ Error Logs
Cari output dengan prefix `🔴 [API]`:

```
🔴 [API] DioException on /me
   Type: connectionError
   Status: null
   Message: null
   Data: null
```

**Ini adalah CRITICAL** - menandakan error terjadi

---

## 🚨 Error Scenarios & Solusinya

### Scenario 1: Connection Error
```
🌐 [API] GET /me
🔴 [API] DioException on /me
   Type: connectionError
   Status: null
```

**Root Cause**: Backend tidak reachable  
**Checklist**:
- [ ] Laravel server running? (`php artisan serve 0.0.0.0:8000`)
- [ ] IP address benar di `api_service.dart` (_defaultLanBaseUrl)?
- [ ] Device dan laptop same network (WiFi)?
- [ ] Firewall tidak block port 8000?

**Solusi**:
```bash
# Di terminal laptop
ipconfig
# Cari IPv4 Address: xxx.xxx.x.xxx
# Update di Flutter: lib/services/api_service.dart
# Line: static const String _defaultLanBaseUrl = 'http://10.73.107.131:8000/api';
```

---

### Scenario 2: 401 Unauthorized
```
🌐 [API] GET /me
📦 [API] Response type: Map<String, dynamic>
📦 [API] Response: {message: Unauthorized}
```

**Root Cause**: Token tidak valid atau tidak dikirim  
**Checklist**:
- [ ] Login berhasil? (check di login page)
- [ ] Token tersimpan di SharedPreferences? (check Dashboard Debug)
- [ ] Token format benar? (harus `1|xxx`, bukan `Bearer 1|xxx`)

**Solusi**:
```dart
// Di auth_service.dart, cek method saveToken()
// Harus: prefs.setString('auth_token', token);
// Bukan: prefs.setString('auth_token', 'Bearer $token');
```

---

### Scenario 3: 404 Not Found
```
🌐 [API] GET /me
🔴 [API] DioException on /me
   Type: badResponse
   Status: 404
```

**Root Cause**: Endpoint `/me` tidak terdaftar di Laravel  
**Checklist**:
- [ ] Routes api.php terdaftar?
- [ ] Path benar? (harus `/api/me` bukan `/me`)
- [ ] Middleware `auth:sanctum` terpasang?

**Solusi**:
```bash
cd C:\laragon\www\admin-web
php artisan route:list | grep me
# Harus ada: GET /api/me
```

---

### Scenario 4: 500 Internal Server Error
```
🌐 [API] GET /me
🔴 [API] DioException on /me
   Type: badResponse
   Status: 500
```

**Root Cause**: Error di Laravel backend  
**Solusi**:
```bash
# Di terminal Laravel:
cd C:\laragon\www\admin-web
tail -f storage/logs/laravel.log
# Buka Flutter app dan trigger dashboard load
# Lihat error detail di log
```

---

### Scenario 5: Response Format Mismatch
```
🌐 [API] GET /me
📦 [API] Response: {user_id: 1, name: Budi}
🔴 [API] Unexpected error on /me: type 'String' is not a subtype of type 'Map<String, dynamic>'
```

**Root Cause**: Response format tidak sesuai dengan `UserData.fromJson()`  
**Checklist**:
- [ ] Response punya `{ "data": { ... } }` wrapper?
- [ ] Field names sesuai?

**Solusi**:
```dart
// Di dashboard_service.dart, UserData.fromJson() mengharapkan:
// {
//   'user_id': 1,        ← PENTING: user_id, bukan id
//   'name': 'Budi',
//   'kelas': '10A',
//   'nis': '12345'
// }

// Laravel harus return:
// { "data": { "user_id": 1, "name": "Budi", "kelas_id": "10A", "nis": "12345" } }
```

---

## 🔧 Langkah-Langkah Debugging Praktis

### Step 1: Cek Backend Running
```bash
cd C:\laragon\www\admin-web
php artisan serve 0.0.0.0:8000

# Output harus seperti:
# Laravel development server started: http://127.0.0.1:8000
# WARNING: This server is for local development only. Do not use it in production.
```

### Step 2: Cek IP Address
```bash
ipconfig
# Cari IPv4 Address di section "Wireless LAN adapter WiFi"
# Contoh: 192.168.8.155
```

### Step 3: Update API URL di Flutter
```dart
// File: lib/services/api_service.dart
// Line ~9
static const String _defaultLanBaseUrl = 'http://192.168.8.155:8000/api';
```

### Step 4: Run Flutter
```bash
cd C:\Users\62822\Downloads\fluterproject
flutter run
```

### Step 5: Trigger Data Load
- Buka app → login → tekan button refresh atau tunggu dashboard load
- Lihat console output

### Step 6: Analyze Console Output
1. **Search `🌐 [API] GET /me`** → Apakah request dikirim?
2. **Search `📦 [API] Response`** → Apakah response diterima?
3. **Search `🔴 [API]`** → Apakah ada error?
4. **Check log sequence** → Lihat order of events

---

## 📋 Console Output Analysis Checklist

Ketika dashboard loading, output harus seperti ini:

```
[✅] 🌐 [API] GET /me
     (request dikirim ke backend)

[✅] 📦 [API] Response type: Map<String, dynamic>
     (response diterima dari backend)

[✅] 📦 [API] Response: {data: {user_id: 1, name: ..., nis: ..., kelas_id: ...}}
     (response berisi data yang diharapkan)

[✅] 🌐 [API] GET /siswa/presensi/today
[✅] 📦 [API] Response: {data: {status: ..., date: ...}}

[✅] 🌐 [API] GET /siswa/presensi/history?limit=5
[✅] 📦 [API] Response: {data: [{date: ..., status: ...}, ...]}
```

**Jika ada ❌ di step manapun, ada masalah!**

---

## 🎯 Quick Issue Resolution Guide

| Gejala | Kemungkinan Penyebab | Solusi |
|--------|----------------------|--------|
| `connectionError` | Backend tidak running | Jalankan `php artisan serve 0.0.0.0:8000` |
| `connectionError` | IP salah | Update `_defaultLanBaseUrl` di `api_service.dart` |
| `401 Unauthorized` | Token tidak valid | Login ulang atau check token di SharedPreferences |
| `404 Not Found` | Route tidak terdaftar | Cek `routes/api.php` dan jalankan `php artisan route:list` |
| `500 Internal Error` | Error di Laravel | Check `storage/logs/laravel.log` |
| Response format error | Mismatch field names | Compare response dengan `UserData.fromJson()` |
| Token tidak terkirim | Auth header tidak diset | Check interceptor di `api_service.dart` |

---

## 🐛 Advanced Debugging: Test Endpoint Manually

### Test dengan cURL
```bash
# 1. Login dulu
curl -X POST http://192.168.8.155:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "nis_or_email": "12345",
    "password": "password"
  }'

# Response:
# {"token":"1|xxx...","user":{...}}

# 2. Copy token, test /api/me
curl -X GET http://192.168.8.155:8000/api/me \
  -H "Authorization: Bearer 1|xxx..." \
  -H "Content-Type: application/json"
```

### Menggunakan Dashboard Debug Di Flutter App
1. Buka app → tap ⋮ menu → **🔧 Debug**
2. Klik **Run Full Diagnostics**
3. Lihat output log
4. Klik individual endpoint buttons untuk test one by one
5. Check **Dashboard State** section untuk melihat controller state

---

## 📝 Template Error Report

Jika perlu bantuan lebih lanjut, kumpulkan info ini:

```
## Console Output:
[Paste complete console log here]

## Error Message:
[Paste exact error message]

## Steps to Reproduce:
1. 
2. 
3. 

## Backend Status:
- Laravel running: YES / NO
- Backend URL: http://192.168.x.x:8000
- Login status: SUCCESS / FAILED

## Network:
- Laptop IP: 192.168.x.x
- Device/Emulator IP: [if applicable]
- Same network: YES / NO
```

---

**Created**: March 30, 2026  
**For**: Debugging Flutter-Laravel integration issues

