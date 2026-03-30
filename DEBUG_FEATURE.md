# ✨ Debug Screen untuk Troubleshooting API & Database

Saya sudah membuat **Debug Screen** yang memudahkan kamu untuk diagnostics masalah koneksi API dan database tanpa perlu login dulu.

## 📋 Apa yang Dibuat

### 1. **Debug Service** (`lib/services/debug_service.dart`)
Service yang handle:
- Cek API reachability dengan endpoint `/me`
- Ukur response time dari server
- Deteksi jenis error (timeout, connection error, unauthorized, dll)
- Validasi database status melalui API response

### 2. **Debug Page** (`lib/features/debug/debug_page.dart`)
UI screen yang menampilkan:
- Status API (Connected ✓ atau Failed ✗)
- Base URL yang sedang digunakan
- Response time dalam milliseconds
- Detailed error messages
- Database status dari API
- Raw JSON response dari server
- Tombol Refresh untuk re-check

### 3. **Integration di Login Page**
- Tombol **🐛 bug icon** di AppBar
- Bisa diakses langsung tanpa login
- Membantu debug sebelum coba login

## 🚀 Cara Menggunakan

1. **Jalankan app**:
   ```bash
   flutter run
   ```

2. **Di halaman login**, tekan tombol **🐛** (bug icon) di sudut kanan atas

3. **Debug screen** akan menampilkan:
   - Status koneksi API
   - IP/URL yang digunakan
   - Response time
   - Database connectivity info
   - Error details (jika ada)

4. **Tekan "Refresh Diagnostics"** untuk re-check kapan saja

## 📊 Interpretasi Output

### ✓ Semua Hijau (Berhasil)
```
API Status: Connected ✓
Response: 245ms
Database Status: Connected ✓
```
→ Berarti API & database siap, bisa coba login

### ✗ API Merah (Error)
```
API Status: Failed ✗
Error: Connection timeout - Server unreachable
```
→ Cek:
- Laravel sudah running?
- IP address benar?
- Firewall Windows membuka port 8000?
- HP dan laptop di jaringan yang sama?

### 🟡 Response Time Lambat (> 2000ms)
```
Response: 3500ms
```
→ Cek:
- Server Laravel performance
- Database query yang berat
- Kecepatan jaringan

## 🔧 Troubleshooting Checklist

| Masalah | Solusi |
|---------|--------|
| "Connection timeout" | Jalankan `php artisan serve --host=0.0.0.0 --port=8000` |
| "Network error" | Periksa IP laptop dengan `ipconfig`, update di `api_service.dart` |
| "Unauthorized" | Perlu valid token (login dulu) untuk endpoint tertentu |
| "Unknown error" | Cek Laravel logs di `storage/logs/` |

## 📝 File Terkait

- `lib/services/debug_service.dart` - Logic debugging
- `lib/features/debug/debug_page.dart` - UI screen
- `lib/features/auth/login_page.dart` - Tombol akses debug
- `DEBUG_SCREEN_GUIDE.md` - Panduan lengkap

## 💡 Tips

1. **Jalankan debug screen dulu** sebelum coba login jika ada error
2. **Screenshot output** jika perlu bantuan debugging lebih lanjut
3. **Perhatikan response time** - sering kali masalah adalah jaringan/server lambat, bukan kode
4. **Refresh berkala** saat developmentUntuk testing, cek endpoint Laravel:

```bash
curl -X GET "http://10.73.107.131:8000/api/me" -H "Accept: application/json"
```

Kalau endpoint ini error/timeout di curl juga, berarti masalah di backend Laravel, bukan Flutter app.

---

**Next Steps**:
1. Coba akses debug screen dari HP
2. Share output jika ada error
3. Fix backend berdasarkan error message yang muncul
4. Re-check sampai semua hijau

