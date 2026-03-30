# Debug Screen - Panduan Penggunaan

## Akses Debug Screen

1. **Di Halaman Login**:
   - Tekan tombol **🐛 (bug icon)** di sudut kanan atas AppBar
   - Debug screen akan terbuka tanpa perlu login

## Informasi yang Ditampilkan

### 🌐 API Configuration
- **Base URL**: Alamat server yang sedang digunakan (contoh: `http://10.73.107.131:8000/api`)
- **Status**: 
  - ✓ Connected = API terjangkau
  - ✗ Failed = API tidak terjangkau
- **Error**: Pesan error jika ada (connection timeout, unauthorized, dll)

### 🗄️ Database Status
- **Status**: 
  - "Connected ✓" = Database bisa diakses dari API
  - "Unknown" = Tidak bisa dipastikan (mungkin endpoint belum return data)
  - "API Error" = Ada error dari server
- **Error**: Jenis error yang terjadi (jika ada)

### ⏰ Check Time
- **Last Check**: Waktu terakhir kali diagnostics dijalankan

### 📋 API Response (jika berhasil)
- Raw JSON response dari server untuk debugging lebih lanjut

## Response Time
- Menampilkan berapa milidetik (`ms`) yang dibutuhkan untuk API merespons
- Waktu **< 1000ms** = normal
- Waktu **> 2000ms** = mungkin server lambat atau jaringan jelek

## Tombol Refresh
- Tekan **"Refresh Diagnostics"** untuk menjalankan cek ulang kapan saja

## Troubleshooting Dari Output Debug

| Status | Penyebab | Solusi |
|--------|---------|--------|
| API Tidak Terjangkau | Connection timeout | Pastikan Laravel running, check IP address, firewall |
| API Tidak Terjangkau | Network error | Check koneksi WiFi HP & laptop |
| Database Status: "Unknown" | API response error | Check `/api/me` endpoint di Laravel |
| Response time > 3000ms | Server lambat | Check Laravel performance, database query |
| Error: "Unauthorized" | Token invalid/expired | Perlu login terlebih dahulu |

## Contoh Output Berhasil

```
🌐 API Configuration
Base URL: http://10.73.107.131:8000/api
Status: Connected ✓
Response: 245ms

🗄️ Database Status
Status: Connected ✓

📋 API Response
{
  "data": {
    "id": 1,
    "name": "Ilan",
    "kelas": "10A"
  }
}
```

## Contoh Output Error

```
🌐 API Configuration
Base URL: http://10.73.107.131:8000/api
Status: Failed ✗
Error: Connection timeout - Server unreachable or too slow

🗄️ Database Status
Status: Could not verify (API unreachable)
```

## Tips

1. **Cek sekali sebelum login** - Pastikan API & database sudah siap
2. **Gunakan saat debugging** - Jika login error, cek debug screen dulu
3. **Perhatikan Response Time** - Bisa jadi masalah jaringan atau server lambat
4. **Simpan output** - Screenshot output bisa membantu debugging lebih lanjut

---

**File Terkait**:
- `lib/services/debug_service.dart` - Logic untuk health check
- `lib/features/debug/debug_page.dart` - UI debug screen
- `lib/features/auth/login_page.dart` - Integration dengan login page

