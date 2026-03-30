# 🎯 CHEAT SHEET - API & Login Quick Reference

**Bookmark ini untuk referensi cepat!**

---

## ❓ Common Questions & Answers

### Q: Apakah setelah login ada halaman web?
**A:** ❌ TIDAK! Semua tetap di aplikasi Flutter mobile.

### Q: Di mana token disimpan?
**A:** Di SharedPreferences (memori lokal HP). Bukan di cloud.

### Q: Apakah token dikirim setiap request?
**A:** ✅ YA! Di Authorization header: `Bearer {token}`

### Q: Apakah user bisa lihat token?
**A:** Ya, bisa dilihat di SharedPreferences dengan developer tools. Tapi user normal tidak bisa.

### Q: Berapa lama token berlaku?
**A:** Depends on backend config. Biasanya 24 jam atau lebih.

### Q: Bagaimana jika token expired?
**A:** Backend return 401 Unauthorized → App redirect ke login page.

### Q: Apakah password dikirim setiap request?
**A:** ❌ TIDAK! Hanya di login pertama. Setelahnya pakai token.

---

## 📊 API Quick Reference

```
LOGIN:
  POST /api/login
  Input: nis, password
  Output: token, user
  Auth: NO

GET USER:
  GET /api/me
  Input: token (header)
  Output: user data
  Auth: YES

STATUS TODAY:
  GET /api/siswa/presensi/today
  Input: token
  Output: status (hadir/terlambat/belum)
  Auth: YES

HISTORY:
  GET /api/siswa/presensi/history?limit=5
  Input: token
  Output: list 5 presensi terakhir
  Auth: YES

SCAN QR:
  POST /api/siswa/presensi/scan
  Input: token, qr_code, latitude, longitude
  Output: status presensi
  Auth: YES

LOGOUT:
  POST /api/logout
  Input: token
  Output: success message
  Auth: YES
```

---

## 🔑 Token Flow

```
FIRST TIME:
  NIS + Password → Backend → Generate Token → Save Local

SUBSEQUENT:
  Token → Backend → Validate Token → Process Request

LOGOUT:
  Token → Backend → Delete Token → Delete Local
```

---

## 📱 Pages di App (Tidak Ada Web!)

```
1. Login Page → Input NIS + Password
2. Dashboard → Status + Menu
3. Scan QR → Kamera
4. History → Riwayat presensi
5. Profile → Data + Logout

Semua di Flutter App!
```

---

## 🔒 Important Security Notes

✅ Password di-hash di database (bukan plaintext)  
✅ Token unik & random (Sanctum)  
✅ Token di lokal HP (OS-encrypted)  
✅ Token di-validate setiap request  
⚠️ TODO: Token refresh mechanism  
⚠️ TODO: Secure storage di production  

---

## 🐛 Debug Commands

**Test Login Endpoint:**
```powershell
curl.exe -X POST "http://10.73.107.131:8000/api/login" `
  -H "Content-Type: application/json" `
  -H "Accept: application/json" `
  -d "{\"nis\":\"12345\",\"password\":\"123456\"}"
```

**Expected Response:**
```json
{
  "token": "1|abc123xyz...",
  "user": {"id": 1, "name": "Ilan", "nis": "12345"}
}
```

---

## 📂 File References

**Dokumentasi:**
- `QUICK_ANSWER.md` - Jawaban singkat
- `VISUAL_API_EXPLANATION.md` - Diagram
- `API_LOGIN_FLOW_EXPLAINED.md` - Detail
- `COMPLETE_API_REFERENCE.md` - API reference
- `API_DOCS_INDEX.md` - Navigation

**Code:**
- `lib/features/auth/auth_service.dart` - Login logic
- `lib/features/auth/login_controller.dart` - State management
- `lib/services/api_service.dart` - HTTP client
- `lib/features/debug/debug_page.dart` - Debug screen

---

## ✅ Checklist Before Testing

- [ ] Backend running: `php artisan serve --host=0.0.0.0 --port=8000`
- [ ] API reachable: `http://10.73.107.131:8000`
- [ ] Database has user with NIS
- [ ] Flutter app compiled: `flutter run`
- [ ] Debug screen accessible (🐛 icon on login page)

---

## 🎯 Quick Flow

```
User Opens App
    ↓
Check token lokal
    ├─ Tidak ada → Show Login Page
    └─ Ada → Go to Dashboard
    ↓
Login (Jika baru):
    1. Input NIS + Password
    2. Send to POST /api/login
    3. Get token from backend
    4. Save token lokal
    5. Go to Dashboard
    ↓
Dashboard:
    1. GET /api/me (send token)
    2. Show user data
    3. GET /api/siswa/presensi/today
    4. Show status
    ↓
Scan QR:
    1. Click Scan
    2. Get GPS
    3. POST /api/siswa/presensi/scan (send token + qr + gps)
    4. Show success
    ↓
Logout:
    1. Click Logout
    2. POST /api/logout (send token)
    3. Delete token lokal
    4. Back to Login Page
```

---

**Bookmark this for quick reference!** 📌

