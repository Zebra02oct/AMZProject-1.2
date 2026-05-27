# Dashboard Siswa - Dokumentasi

## Overview
Halaman dashboard adalah halaman utama yang dilihat siswa setelah login. Dashboard menampilkan:
- Greeting personal dengan nama siswa
- Status presensi hari ini
- Tombol scan QR untuk presensi
- Riwayat presensi terakhir (5 hari)
- Bottom navigation untuk navigasi ke halaman lain

## Struktur File

```
lib/features/dashboard/
├── dashboard_page.dart      # UI dan layout utama dashboard
├── dashboard_controller.dart # State management dengan ChangeNotifier
├── dashboard_service.dart   # Service untuk API calls
```

## Architecture & Flow

### 1. dashboard_service.dart
Service layer untuk handling semua API calls terkait dashboard.

**Classes:**
- `DashboardException` - Custom exception untuk error handling
- `UserData` - Model data user (id, name, kelas, nis)
- `AttendanceStatus` - Model status presensi hari ini
- `AttendanceHistory` - Model riwayat presensi
- `DashboardService` - Service untuk fetch data dari API
