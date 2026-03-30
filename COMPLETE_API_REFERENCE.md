# 📚 Complete API Reference - Semua Endpoints Dijelaskan

---

## 📋 Table of Contents

1. **Authentication APIs** - Login, Logout, Get User
2. **Attendance APIs** - Scan, History, Status
3. **Request/Response Format**
4. **Error Codes**
5. **Common Scenarios**

---

## 🔐 AUTHENTICATION APIs

### API 1: Login (Mendapatkan Token)

**Endpoint:** `POST /api/login`  
**Auth Required:** ❌ NO (Public endpoint)  
**Fungsi:** Siswa login dengan NIS dan password, mendapat token

**Request:**
```http
POST /api/login HTTP/1.1
Host: 10.73.107.131:8000
Content-Type: application/json

{
  "nis": "12345",
  "password": "123456"
}
```

**Success Response (200 OK):**
```json
{
  "token": "1|abc123xyz456def789...",
  "user": {
    "id": 1,
    "name": "Ilan",
    "nis": "12345",
    "role": "siswa",
    "kelas": "10A"
  }
}
```

**Error Response (401):**
```json
{
  "message": "NIS atau password salah"
}
```

**Apa yang terjadi di backend:**
1. Validasi input (NIS kosong? Password ada?)
2. Cari user di tabel `users` WHERE `nis = 12345`
3. Compare password input dengan password di database (hashed)
4. Jika cocok → Generate token unik pakai Sanctum
5. Simpan token di tabel `personal_access_tokens`
6. Return token ke app
7. Jika tidak cocok → Return 401 error

**Di Flutter app:**
```dart
// Login controller memanggil:
await authService.login(nis: "12345", password: "123456");

// AuthService melakukan:
// 1. POST ke /api/login
// 2. Dapat response dengan token
// 3. Simpan token ke SharedPreferences
// 4. Return success atau error
```

---

### API 2: Get Current User Profile (Verifikasi Token)

**Endpoint:** `GET /api/me`  
**Auth Required:** ✅ YES (Need token in header)  
**Fungsi:** Ambil data user yang sedang login (verifikasi token sekaligus)

**Request:**
```http
GET /api/me HTTP/1.1
Host: 10.73.107.131:8000
Authorization: Bearer 1|abc123xyz456def789...
Accept: application/json
```

**Success Response (200 OK):**
```json
{
  "data": {
    "id": 1,
    "name": "Ilan",
    "nis": "12345",
    "role": "siswa",
    "kelas": "10A",
    "email": "ilan@school.com"
  }
}
```

**Error Response (401):**
```json
{
  "message": "Unauthorized"
}
```

**Apa yang terjadi di backend:**
1. Extract token dari Authorization header
2. Cari token di tabel `personal_access_tokens`
3. Validasi token ada & belum expired
4. Jika valid → Get user data → Return data
5. Jika invalid → Return 401 Unauthorized

**Di Flutter app - Dashboard:**
```dart
// Saat dashboard pertama kali dibuka:
Future<void> loadUserData() async {
  try {
    final userData = await apiService.get('/me');
    setState(() {
      user = userData['data'];
    });
  } catch (e) {
    // Jika 401 → token invalid/expired
    // Redirect ke login page
  }
}
```

---

### API 3: Logout (Hapus Token)

**Endpoint:** `POST /api/logout`  
**Auth Required:** ✅ YES (Need token in header)  
**Fungsi:** Logout siswa, token dihapus dari database

**Request:**
```http
POST /api/logout HTTP/1.1
Host: 10.73.107.131:8000
Authorization: Bearer 1|abc123xyz456def789...
```

**Success Response (200 OK):**
```json
{
  "message": "Logout berhasil"
}
```

**Apa yang terjadi di backend:**
1. Extract token dari header
2. Cari token di tabel `personal_access_tokens`
3. Delete token dari database
4. Return success message

**Di Flutter app:**
```dart
// User click logout button:
Future<void> logout() async {
  await apiService.post('/logout');
  // Delete token dari SharedPreferences
  await prefs.remove('auth_token');
  // Redirect ke login page
  Navigator.pushReplacementNamed(context, '/login');
}
```

---

## 📍 ATTENDANCE APIs

### API 4: Get Attendance Status Today (Status Hari Ini)

**Endpoint:** `GET /api/siswa/presensi/today`  
**Auth Required:** ✅ YES (Need token)  
**Fungsi:** Ambil status presensi siswa hari ini

**Request:**
```http
GET /api/siswa/presensi/today HTTP/1.1
Host: 10.73.107.131:8000
Authorization: Bearer 1|abc123xyz...
```

**Success Response (200 OK):**
```json
{
  "data": {
    "status": "hadir",
    "date": "2026-03-28",
    "time": "08:05:30"
  }
}
```

**Jika belum presensi:**
```json
{
  "data": {
    "status": "belum_presensi",
    "date": "2026-03-28"
  }
}
```

**Apa yang terjadi di backend:**
1. Get user ID dari token
2. Query tabel `presensi` WHERE `user_id = X AND date = TODAY`
3. Return status presensi hari ini
4. Jika tidak ada record → Status "belum_presensi"

**Di Flutter app - Dashboard:**
```dart
// Dashboard widget menampilkan:
String status = userData['status'];

if (status == 'belum_presensi') {
  // Tampilkan: "Status: Belum Presensi ⚪"
  // Tombol "Scan QR" aktif
} else if (status == 'hadir') {
  // Tampilkan: "Status: Hadir ✅"
  // Tampilkan waktu
} else if (status == 'terlambat') {
  // Tampilkan: "Status: Terlambat 🟡"
}
```

---

### API 5: Get Attendance History (Riwayat)

**Endpoint:** `GET /api/siswa/presensi/history`  
**Auth Required:** ✅ YES (Need token)  
**Query Parameters:** `?limit=5` (default 5)  
**Fungsi:** Ambil riwayat presensi (misal 5 hari terakhir)

**Request:**
```http
GET /api/siswa/presensi/history?limit=5 HTTP/1.1
Host: 10.73.107.131:8000
Authorization: Bearer 1|abc123xyz...
```

**Success Response (200 OK):**
```json
{
  "data": [
    {
      "date": "2026-03-28",
      "status": "hadir",
      "time": "08:05:30"
    },
    {
      "date": "2026-03-27",
      "status": "terlambat",
      "time": "08:15:45"
    },
    {
      "date": "2026-03-26",
      "status": "hadir",
      "time": "07:55:00"
    },
    {
      "date": "2026-03-25",
      "status": "tidak_hadir"
    },
    {
      "date": "2026-03-24",
      "status": "hadir",
      "time": "08:00:15"
    }
  ]
}
```

**Apa yang terjadi di backend:**
1. Get user ID dari token
2. Query tabel `presensi` WHERE `user_id = X` ORDER BY date DESC LIMIT 5
3. Return riwayat presensi

**Di Flutter app - History Page:**
```dart
// List riwayat presensi
Future<void> loadHistory() async {
  final historyData = await apiService.get(
    '/siswa/presensi/history',
    queryParameters: {'limit': 10}
  );
  
  setState(() {
    historyList = historyData['data'];
  });
}

// Tampilkan di list:
// 28 Mar → Hadir ✅
// 27 Mar → Terlambat 🟡
// 26 Mar → Hadir ✅
// 25 Mar → Tidak Hadir ❌
// 24 Mar → Hadir ✅
```

---

### API 6: Scan QR (Presensi via QR Code)

**Endpoint:** `POST /api/siswa/presensi/scan`  
**Auth Required:** ✅ YES (Need token)  
**Fungsi:** Siswa scan QR code untuk melakukan presensi

**Request:**
```http
POST /api/siswa/presensi/scan HTTP/1.1
Host: 10.73.107.131:8000
Authorization: Bearer 1|abc123xyz...
Content-Type: application/json

{
  "qr_code": "SESSION_123",
  "latitude": -6.2088,
  "longitude": 106.8456,
  "accuracy": 5.5
}
```

**Success Response (200 OK):**
```json
{
  "message": "Presensi berhasil",
  "data": {
    "status": "hadir",
    "time": "08:05:30"
  }
}
```

**Error Response (400 - Sudah Presensi):**
```json
{
  "message": "Anda sudah melakukan presensi hari ini"
}
```

**Error Response (400 - QR Expired):**
```json
{
  "message": "QR code sudah tidak berlaku"
}
```

**Error Response (400 - Diluar Area):**
```json
{
  "message": "Anda berada diluar area sekolah"
}
```

**Apa yang terjadi di backend:**
1. Extract token & get user ID
2. Validasi QR code ada & valid
3. Validasi QR code belum expired
4. Validasi user belum presensi hari ini
5. Validasi GPS dalam radius sekolah (misal 100m)
6. Create record di tabel `presensi` dengan status "hadir"
7. Return success

**Di Flutter app - Scan Page:**
```dart
// Saat scan berhasil:
Future<void> onQRCodeScanned(String qrCode) async {
  // Get GPS location
  Position position = await getCurrentLocation();
  
  // Send to API
  final response = await apiService.post(
    '/siswa/presensi/scan',
    data: {
      'qr_code': qrCode,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'accuracy': position.accuracy
    }
  );
  
  // Success → Show: "Presensi berhasil - Hadir!"
  // Error → Show error message
}
```

---

## 📤 Request/Response Format

### Header yang Selalu Dikirim

```http
Content-Type: application/json
Accept: application/json
Authorization: Bearer {token}  // Untuk protected endpoints
```

### Response Format

**Success (2xx):**
```json
{
  "data": {...},           // or array
  "message": "Success"     // optional
}
```

**Error (4xx, 5xx):**
```json
{
  "message": "Error description",
  "errors": {              // optional - untuk validation error
    "field_name": ["Error message"]
  }
}
```

---

## 🚨 Error Codes

| Code | Meaning | Solution |
|------|---------|----------|
| 200 | OK | Request sukses |
| 400 | Bad Request | Cek input format |
| 401 | Unauthorized | Token invalid/expired, login ulang |
| 404 | Not Found | Endpoint tidak ada |
| 422 | Validation Error | Input tidak valid |
| 500 | Server Error | Server error, coba lagi |

---

## 🎯 Common Scenarios

### Scenario 1: Siswa Login Pertama Kali

```
1. APP: POST /api/login
   Input: nis=12345, password=123456
   
2. BACKEND: Validate & generate token
   
3. APP: Receive token
   Result: {"token": "1|abc123...", "user": {...}}
   
4. APP: Save token to SharedPreferences
   key: auth_token
   value: 1|abc123...
   
5. APP: Redirect ke Dashboard
   
6. APP: GET /api/me
   Header: Authorization: Bearer 1|abc123...
   
7. BACKEND: Validate token & return user data
   
8. APP: Display "Halo, Ilan! Kelas 10A"
```

### Scenario 2: Siswa Login Kedua Kali (Keesokan Harinya)

```
1. APP: Open app
   
2. APP: Check SharedPreferences
   Question: Token ada?
   Answer: Yes! Token: 1|abc123...
   
3. APP: Bypass login page
   Redirect langsung ke Dashboard
   
4. APP: GET /api/me
   Header: Authorization: Bearer 1|abc123...
   
5. BACKEND: Validate token
   Question: Token ada di personal_access_tokens?
   Question: Token belum expired?
   Answer: YES ke keduanya
   
6. APP: Display dashboard dengan user data
```

### Scenario 3: Siswa Scan QR untuk Presensi

```
1. APP: Open Scan QR page
   
2. APP: Get permission (camera, location)
   
3. APP: Show camera + frame
   
4. SISWA: Point camera ke QR
   
5. APP: QR detected → "SESSION_123"
   
6. APP: Get GPS location
   Result: lat=-6.2088, lon=106.8456
   
7. APP: POST /api/siswa/presensi/scan
   Body: {
     qr_code: "SESSION_123",
     latitude: -6.2088,
     longitude: 106.8456
   }
   Header: Authorization: Bearer 1|abc123...
   
8. BACKEND: Validasi QR (ada? expired?)
   Validasi GPS (dalam radius?)
   Validasi sudah presensi hari ini? (belum)
   
9. BACKEND: Create record presensi
   INSERT INTO presensi (user_id, date, time, status, latitude, longitude)
   VALUES (1, TODAY, NOW, "hadir", -6.2088, 106.8456)
   
10. APP: Receive success response
    Display: "Presensi berhasil - Hadir! 🎉"
    
11. APP: Dashboard refresh
    Status berubah: "Status: Hadir ✅"
```

### Scenario 4: Siswa Logout

```
1. SISWA: Click "Logout" button
   
2. APP: POST /api/logout
   Header: Authorization: Bearer 1|abc123...
   
3. BACKEND: Delete token from personal_access_tokens table
   
4. APP: Receive success response
   
5. APP: Delete token from SharedPreferences
   
6. APP: Redirect ke Login Page
   
7. NEXT TIME: Must input NIS + password again
```

---

## 💡 Important Points

✅ **Token adalah satu-satunya bukti login**  
- Setiap request protected endpoint = kirim token
- Tidak pernah kirim password setelah login pertama

✅ **Backend validate setiap request**  
- Extract token dari header
- Check di database apakah token valid & belum expired

✅ **Token disimpan lokal di HP**  
- Shared Preferences (OS-encrypted)
- Tidak dikirim ke cloud atau third-party

✅ **Semua endpoint return JSON**  
- Tidak ada HTML response
- Konsisten format

❌ **Jangan pernah**
- Hardcode token di app
- Simpan password di local storage
- Kirim password di setiap request (hanya login pertama)

---

**Sudah jelas semua API endpoints dan flow-nya?** 🎯

