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

**API Endpoints yang diperlukan:**
```
GET /me
Response: {
  "data": {
    "id": 1,
    "name": "Ilan",
    "kelas": "10A",
    "nis": "12345"
  }
}

GET /attendance/today
Response: {
  "data": {
    "status": "hadir", // hadir, terlambat, tidak_hadir, belum_presensi
    "date": "2026-03-25"
  }
}

GET /attendance/history?limit=5
Response: {
  "data": [
    {
      "date": "2026-03-25",
      "status": "hadir"
    },
    ...
  ]
}
```

### 2. dashboard_controller.dart
State management menggunakan `ChangeNotifier` dari Provider package.

**State yang dikelola:**
- `userData` - Data user dari API /me
- `todayStatus` - Status presensi hari ini
- `recentHistory` - Riwayat presensi terakhir
- `isLoading` - Flag loading state
- `error` - Error message jika ada

**Methods:**
- `loadDashboardData()` - Fetch semua data dari API
- `clearError()` - Clear error state

### 3. dashboard_page.dart
UI layer dengan widget hierarchy:

```
DashboardPage (StatelessWidget)
└── MultiProvider
    ├── Provider<DashboardService>
    └── ChangeNotifierProvider<DashboardController>
        └── _DashboardView (StatefulWidget)
            ├── AppBar
            ├── Body
            │   ├── _buildHeader() - Greeting + Kelas
            │   ├── _buildAttendanceStatusCard() - Status hari ini
            │   ├── _buildScanQRButton() - Tombol utama
            │   ├── _buildInfoBox() - Info helper
            │   └── _buildRecentHistory() - Riwayat presensi
            └── BottomNavigationBar
```

## Status Presensi

Sistem mengenali 4 status presensi:

| Status | Warna | Icon | Keterangan |
|--------|-------|------|-----------|
| hadir | Hijau (#4CAF50) | check_circle | Siswa hadir tepat waktu |
| terlambat | Kuning (#FFC107) | schedule | Siswa terlambat |
| tidak_hadir | Merah (#F44336) | cancel | Siswa tidak hadir |
| belum_presensi | Abu-abu (#9E9E9E) | help | Belum melakukan presensi |

## Features & UI Elements

### 1. Header Section
- Greeting: "Halo, [nama_siswa] 👋"
- Kelas: "Kelas: [kelas_siswa]"

### 2. Attendance Status Card
- Centered icon dengan warna sesuai status
- Tulisan status besar dan tebal
- Auto-refresh saat pull-to-refresh

### 3. Scan QR Button
- Button full-width dengan background deepPurple
- Icon: qr_code_2
- Text: "Scan QR Presensi"
- TODO: Navigate ke halaman scan QR

### 4. Info Box
- Blue background dengan border
- Icon info
- Text: "Presensi dibuka saat guru memulai sesi. Pastikan kamu berada di area sekolah."

### 5. Recent History List
- List 5 riwayat presensi terakhir
- Tampil tanggal + badge status
- Jika kosong, tampilkan "Belum ada riwayat presensi"

### 6. Bottom Navigation Bar
- Dashboard (home icon)
- Scan (qr_code_2 icon)
- Riwayat (history icon)
- Profil (person icon)

## State Management Pattern

Menggunakan Provider dengan pattern:
1. `DashboardService` - dependency injection untuk API calls
2. `DashboardController(ChangeNotifier)` - manage state
3. `Consumer<DashboardController>` - rebuild widget saat state berubah

## Error Handling

- Connection error: "Tidak dapat terhubung ke server"
- API error: Sesuai response dari server
- Show retry button jika error terjadi saat load data awal

## Pull-to-Refresh

Dashboard support pull-to-refresh untuk reload data:
```dart
RefreshIndicator(
  onRefresh: () => controller.loadDashboardData(),
  ...
)
```

## Persiapan untuk Feature Selanjutnya

1. **QR Scanner Page** - akan di-link ke tombol "Scan QR Presensi"
2. **History Page** - show detail riwayat presensi
3. **Profile Page** - show dan edit profile siswa
4. **Navigation** - implement routing di bottom nav bar

## Testing

Unit tests untuk:
- DashboardService API calls
- DashboardController state updates
- Error handling

Widget tests untuk:
- UI rendering
- Button interactions
- Pull-to-refresh

---

## Cara Menggunakan

Untuk menampilkan dashboard:
```dart
Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => DashboardPage(authService: authService),
  ),
);
```

Dashboard akan otomatis:
1. Load user data dari /me
2. Load status presensi dari /attendance/today
3. Load riwayat dari /attendance/history
4. Display data dengan error handling

Semua data di-cache dalam controller, tinggal panggil `loadDashboardData()` untuk refresh.

