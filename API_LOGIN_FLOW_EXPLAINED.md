# 🔐 API Login Flow - Penjelasan Lengkap

**Ini adalah dokumentasi penting untuk memahami arsitektur login kamu!**

---

## 🎯 TL;DR (Singkat)

```
Siswa input NIS & password di APP
        ↓
APP kirim ke BACKEND via POST /api/login
        ↓
BACKEND validasi di DATABASE
        ↓
BACKEND generate TOKEN (string unik)
        ↓
BACKEND kirim token ke APP
        ↓
APP simpan token ke memory lokal (SharedPreferences)
        ↓
APP redirect ke Dashboard (TETAP DI APP, bukan ke web!)
        ↓
Siswa lihat Dashboard dengan data dari API
```

---

## 🌐 Architecture Overview

```
┌─────────────────────────────┐
│     FLUTTER APP (Mobile)    │
│   - Berjalan di HP Android  │
│   - UI/UX untuk siswa       │
│   - Simpan token lokal      │
└──────────┬──────────────────┘
           │ Network Request
           │ (HTTP/REST API)
           ▼
┌─────────────────────────────┐
│   LARAVEL BACKEND (Web)     │
│   - Berjalan di Laptop      │
│   - Database user/presensi  │
│   - Generate token          │
│   - Validate credentials    │
└─────────────────────────────┘
```

**PENTING:** Frontend (Flutter) dan Backend (Laravel) adalah **2 aplikasi terpisah**
- Flutter = aplikasi yang berjalan di HP
- Laravel = server yang menjalankan logika bisnis & database

---

## 📱 Login Flow - Step by Step

### Step 1: User Input di Flutter App
```
HP Screen:
┌─────────────────────┐
│  NIS: 12345         │
│  Password: ●●●●●●  │
│  [Masuk]            │
└─────────────────────┘

User klik "Masuk"
```

### Step 2: Flutter App Kirim Request ke Backend
```
HTTP Request:
POST http://10.73.107.131:8000/api/login
Content-Type: application/json

Body:
{
  "nis": "12345",
  "password": "123456"
}
```

### Step 3: Laravel Backend Terima & Proses
```
Laravel menerima request di AuthController@login

Step 3a: Validasi input
- Apakah NIS kosong? ❌
- Apakah password ada? ✅

Step 3b: Cari user di database
SELECT * FROM users WHERE nis = '12345'
Hasil: User ditemukan dengan ID 1

Step 3c: Cek password
password_input = "123456"
password_db = "hashed_password_dari_db"
Match? ✅ BENAR

Step 3d: Generate token
Token = "1|abc123xyz..." (token unik dengan Sanctum)

Step 3e: Kirim response JSON ke Flutter
```

### Step 4: Laravel Backend Kirim Response ke Flutter
```
HTTP Response:
Status: 200 OK
Content-Type: application/json

Body:
{
  "token": "1|abc123xyz...",
  "user": {
    "id": 1,
    "name": "Ilan",
    "nis": "12345",
    "role": "siswa",
    "kelas": "10A"
  }
}
```

### Step 5: Flutter App Terima Token
```
App Console:
🔐 Login attempt: NIS=12345
📦 Response: {"token": "1|abc123xyz...", "user": {...}}
```

### Step 6: Flutter Simpan Token
```
SharedPreferences (memori lokal HP):
key: "auth_token"
value: "1|abc123xyz..."

Token disimpan di HP, bukan di cloud/server
```

### Step 7: Flutter Redirect ke Dashboard
```
❌ TIDAK ke web browser
❌ TIDAK ke halaman login web

✅ Ke halaman Dashboard DALAM APP (Flutter)
```

### Step 8: Dashboard Fetch Data User
```
Flutter kirim request ke API dengan token:

GET http://10.73.107.131:8000/api/me
Authorization: Bearer 1|abc123xyz...

Backend validate token ✅
Backend return user data
Flutter tampilkan di Dashboard
```

---

## 🔑 Apa Itu Token?

Token adalah **string unik** yang membuktikan user sudah login.

**Analogi dunia nyata:**
- User login = masuk ke toko
- Token = kartu member
- Setiap request ke API = gunakan kartu member sebagai bukti

```
Login pertama kali:
- Input username/password
- Terverifikasi ✅
- Dapat kartu member (token)

Request berikutnya:
- Tidak perlu input password lagi
- Cukup tunjukkan kartu member (token)
- Server verifikasi kartu valid ✅
```

---

## 🗄️ Relasi Token & Database

```
FIRST TIME (Login):
1. Kirim NIS + password
2. Backend cari user di DB
3. Validate password
4. Generate token + store di personal token table
5. Return token ke app
6. App simpan token di SharedPreferences

SUBSEQUENT REQUESTS:
1. App kirim request + token di header
2. Backend validate token (apakah ada di personal token table?)
3. Jika valid → Process request
4. Jika invalid/expired → Return 401 Unauthorized

LOGOUT:
1. App kirim logout request + token
2. Backend delete token dari personal token table
3. App delete token dari SharedPreferences
4. Redirect ke login page
```

---

## 🚀 API Endpoints Lengkap

### 1️⃣ Login (Public - Tidak Perlu Token)
```
Endpoint: POST /api/login
Input: NIS, Password
Output: Token, User Data
Status Code: 200 (sukses), 401 (gagal), 422 (invalid input)

Request:
{
  "nis": "12345",
  "password": "123456"
}

Response 200:
{
  "token": "1|abc123xyz",
  "user": {
    "id": 1,
    "name": "Ilan",
    "nis": "12345",
    "role": "siswa",
    "kelas": "10A"
  }
}

Response 401:
{
  "message": "NIS atau password salah"
}
```

### 2️⃣ Get Current User (Protected - Perlu Token)
```
Endpoint: GET /api/me
Header: Authorization: Bearer {token}
Output: User Data

Request:
GET /api/me
Authorization: Bearer 1|abc123xyz

Response 200:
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

Response 401:
{
  "message": "Unauthorized"
}
```

### 3️⃣ Get Attendance Today (Protected)
```
Endpoint: GET /api/siswa/presensi/today
Header: Authorization: Bearer {token}
Output: Status presensi hari ini

Response 200:
{
  "data": {
    "status": "hadir",          // atau: terlambat, tidak_hadir, belum_presensi
    "date": "2026-03-28",
    "time": "08:05:30"
  }
}
```

### 4️⃣ Get Attendance History (Protected)
```
Endpoint: GET /api/siswa/presensi/history?limit=5
Header: Authorization: Bearer {token}
Query Param: limit (default 5)

Response 200:
{
  "data": [
    {
      "date": "2026-03-28",
      "status": "hadir"
    },
    {
      "date": "2026-03-27",
      "status": "terlambat"
    },
    ...
  ]
}
```

### 5️⃣ Scan QR Attendance (Protected)
```
Endpoint: POST /api/siswa/presensi/scan
Header: Authorization: Bearer {token}
Input: QR Code, GPS Location

Request:
{
  "qr_code": "SESSION_123",
  "latitude": -6.2088,
  "longitude": 106.8456
}

Response 200:
{
  "message": "Presensi berhasil",
  "data": {
    "status": "hadir",
    "time": "08:05:30"
  }
}

Response 400:
{
  "message": "Anda sudah melakukan presensi"
}
```

### 6️⃣ Logout (Protected)
```
Endpoint: POST /api/logout
Header: Authorization: Bearer {token}

Response 200:
{
  "message": "Logout berhasil"
}
```

---

## 🎯 User Journey - Selengkapnya

### Day 1: First Time Login

```
Monday 08:00 AM
├─ Open Flutter App
├─ Input NIS: 12345
├─ Input Password: 123456
├─ Click "Masuk"
├─ App kirim ke POST /api/login
├─ Backend validasi ✅
├─ Backend return token: "1|abc123xyz"
├─ App save token ke SharedPreferences
├─ App redirect ke Dashboard
├─ Dashboard GET /api/me
├─ Show: "Halo, Ilan! Kelas: 10A"
└─ Display status presensi hari ini

08:05 AM
├─ Click "Scan QR Presensi"
├─ Arahkan camera ke QR
├─ Scan berhasil, ambil GPS
├─ App POST /api/siswa/presensi/scan
├─ Backend validasi GPS (dalam radius?)
├─ Backend validasi QR (valid & belum expired?)
├─ Backend update database presensi
├─ Backend return: "Presensi berhasil - Hadir"
├─ App show success popup
└─ Dashboard update status → "Hadir ✅"
```

### Day 2-N: Subsequent Logins

```
Tuesday 07:55 AM
├─ Open Flutter App
├─ App check SharedPreferences: token ada? ✅
├─ App bypass login page → langsung Dashboard
├─ Dashboard GET /api/me (kirim token)
├─ Backend validate token ✅
├─ Show user data
└─ Ready to scan
```

### Logout

```
├─ Click "Logout"
├─ App POST /api/logout (kirim token)
├─ Backend delete token dari DB
├─ App delete token dari SharedPreferences
├─ App redirect ke Login Page
├─ Next time: harus input NIS + password lagi
```

---

## ❓ FAQ

### Q: Apakah setelah login akan dibuka web browser?
**A:** ❌ TIDAK! Login hanya membuka halaman Dashboard DALAM aplikasi Flutter. Web browser tetap tidak terbuka.

### Q: Di mana token disimpan?
**A:** Di SharedPreferences (memori lokal HP). Bukan di cloud/server, bukan di web.

### Q: Apa bedanya login sekali vs login berulang-ulang?
**A:**
- **Login Pertama:** Input NIS + password → Backend validasi → Generate token
- **Login Kedua:** Check token di lokal → Jika valid → Langsung ke Dashboard (bypass login form)

### Q: Bagaimana jika token expire?
**A:** Backend return 401 Unauthorized → App redirect ke login page → User harus login lagi

### Q: Apakah token dikirim dengan setiap request ke API?
**A:** ✅ YA! Header: `Authorization: Bearer {token}`

### Q: Apakah backend menyimpan token?
**A:** ✅ YA! Laravel Sanctum menyimpan token di tabel `personal_access_tokens`. Setiap request, backend validate token ada di tabel & belum expired.

### Q: Apakah token bisa dilihat di HP?
**A:** Ya, bisa dilihat di SharedPreferences (developer tools), tapi user normal tidak bisa akses.

---

## 🔒 Security Points

✅ **Password hashed di database** - Tidak disimpan plaintext
✅ **Token unik & random** - Sulit di-brute force
✅ **Token expiry** - Otomatis expired setelah waktu tertentu
✅ **Token di lokal HP** - Tidak di-transmit via HTTP (HTTPS digunakan)
⚠️ **TODO:** Implement token refresh mechanism
⚠️ **TODO:** Use secure storage (flutter_secure_storage) di production

---

## 📊 Database Schema Yang Digunakan

### Table: users
```
Column         | Type      | Info
---------------|-----------|------------------
id             | int       | Primary Key
nis            | string    | Unique identifier siswa
name           | string    | Nama siswa
email          | string    | Email (optional)
password       | string    | Hashed password
role           | enum      | siswa, guru, admin
kelas          | string    | Class (e.g., 10A)
created_at     | timestamp | Created date
updated_at     | timestamp | Updated date
```

### Table: personal_access_tokens (Laravel Sanctum)
```
Column         | Type      | Info
---------------|-----------|------------------
id             | int       | Primary Key
tokenable_id   | int       | Foreign key to users.id
tokenable_type | string    | Model name (User)
name           | string    | Token name (e.g., "mobile")
token          | string    | Hashed token
abilities      | json      | Permissions
last_used_at   | timestamp | Last used
created_at     | timestamp | Created
expires_at     | timestamp | Expiration
```

### Table: presensi (attendance)
```
Column         | Type      | Info
---------------|-----------|------------------
id             | int       | Primary Key
user_id        | int       | FK to users.id
date           | date      | Attendance date
time_in        | time      | Check-in time
status         | enum      | hadir, terlambat, sakit, izin
latitude       | decimal   | GPS latitude
longitude      | decimal   | GPS longitude
accuracy       | decimal   | GPS accuracy
qr_code        | string    | QR code scanned
created_at     | timestamp |
updated_at     | timestamp |
```

---

## 🎓 Summary

**Jadi intinya:**

1. **Flutter App** = Interface untuk siswa (di HP)
2. **Laravel Backend** = Server yang handle logic & database (di laptop)
3. **Login** = Process siswa buktiin dirinya via NIS+password, dapat token sebagai bukti
4. **Token** = Kartu member yang digunakan untuk request API selanjutnya
5. **Dashboard** = Halaman dalam app (bukan web) yang menampilkan data siswa
6. **Scan QR** = Presensi dengan scan QR + validasi GPS
7. **Logout** = Delete token & redirect ke login

---

**Jadi tidak ada "halaman di web" yang dibuka. Semua tetap di aplikasi Flutter mobile!** ✅

Apakah sudah jelas? Ada yang perlu ditanya lebih lanjut? 🎯

