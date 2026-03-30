# Next Features - Implementation Guide

Dokumen ini memandu implementasi fitur berikutnya.

## 1. QR Scanner Page

### Location
```
lib/features/scan/
├── scan_page.dart
├── scan_controller.dart
├── scan_service.dart
└── README.md
```

### Architecture
Sama seperti dashboard - Service → Controller → Page pattern

### Dependencies
- `mobile_scanner: ^3.5.0` ✅ (already installed)

### Implementation Steps

#### Step 1: Create scan_service.dart
```dart
class ScanException implements Exception {
  final String message;
  ScanException(this.message);
}

class ScanResult {
  final String qrCode;
  final DateTime scannedAt;
  final bool success;
}

class ScanService {
  Future<ScanResult> submitQRCode(String qrCode) async {
    try {
      final response = await _apiService.post(
        '/attendance/scan',
        data: {'qr_code': qrCode},
      );
      
      return ScanResult(
        qrCode: qrCode,
        scannedAt: DateTime.now(),
        success: true,
      );
    } on DioException catch (e) {
      throw ScanException('Gagal scan QR code');
    }
  }
}
```

#### Step 2: Create scan_controller.dart
```dart
class ScanController extends ChangeNotifier {
  bool _isScanning = false;
  String? _lastQRCode;
  String? _message;
  
  Future<void> handleQRCode(String qrCode) async {
    _isScanning = true;
    notifyListeners();
    
    try {
      final result = await _scanService.submitQRCode(qrCode);
      _message = 'Presensi berhasil! ✅';
      _lastQRCode = qrCode;
    } on ScanException catch (e) {
      _message = e.message;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }
}
```

#### Step 3: Create scan_page.dart (UI)
```dart
class ScanPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ScanService>(create: (_) => ScanService()),
        ChangeNotifierProvider<ScanController>(
          create: (_) => ScanController(...),
        ),
      ],
      child: _ScanView(),
    );
  }
}

class _ScanView extends StatefulWidget {
  @override
  State<_ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<_ScanView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Scan QR Code')),
      body: MobileScanner(
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          
          for (final barcode in barcodes) {
            final String code = barcode.rawValue ?? '';
            
            // Handle QR code
            context.read<ScanController>().handleQRCode(code);
          }
        },
      ),
    );
  }
}
```

### API Endpoint Required
```http
POST /attendance/scan
Authorization: Bearer {token}

Request:
{
  "qr_code": "12345-ABCDE"
}

Response 200:
{
  "data": {
    "success": true,
    "message": "Presensi berhasil",
    "timestamp": "2026-03-25T10:30:00Z"
  }
}

Response 400:
{
  "message": "QR code tidak valid",
  "code": "invalid_qr"
}
```

### Testing
```bash
# Create dummy QR code untuk testing
echo "12345-ABCDE" | qrencode -o test.png

# Scan dengan camera atau test image
```

---

## 2. Attendance History Detail Page

### Location
```
lib/features/history/
├── history_page.dart
├── history_controller.dart
├── history_service.dart
└── README.md
```

### Features
- Show full month history dengan filter
- Statistics (hadir %, terlambat count, dll)
- Export ke PDF

### Implementation Steps

#### Step 1: API Endpoints
```http
GET /attendance/history?month=2026-03&limit=100
Response:
{
  "data": [
    {
      "date": "2026-03-25",
      "status": "hadir",
      "time": "07:00:25",
      "location": "Lantai 1"
    },
    ...
  ]
}

GET /attendance/statistics
Response:
{
  "data": {
    "total_hadir": 20,
    "total_terlambat": 3,
    "total_tidak_hadir": 2,
    "percentage": 87.5
  }
}
```

#### Step 2: Models
```dart
class HistoryDetail {
  final String date;
  final String status;
  final String time;
  final String? location;
}

class AttendanceStats {
  final int totalHadir;
  final int totalTerlambat;
  final int totalTidakHadir;
  final double percentage;
}
```

#### Step 3: UI Components
- Calendar widget untuk select bulan
- List view dengan grouped by week
- Stats card di top
- Export button

---

## 3. Profile Page

### Location
```
lib/features/profile/
├── profile_page.dart
├── profile_controller.dart
├── profile_service.dart
└── README.md
```

### Features
- Show user info (NIS, nama, kelas, email)
- Edit profile capability
- Change password
- Logout button

### API Endpoints
```http
GET /profile
Response: { "data": { ...user info } }

PUT /profile
Request: { "name": "...", "email": "..." }
Response: { "data": { ...updated user } }

POST /change-password
Request: { "old_password": "...", "new_password": "..." }
Response: { "message": "Password changed" }
```

---

## 4. Bottom Navigation Wiring

### Current State
Bottom nav tabs sudah ada di dashboard tapi belum di-wire.

### Implementation
```dart
class _DashboardViewState extends State<_DashboardView> {
  int _selectedIndex = 0;
  
  late final List<Widget> _screens = [
    DashboardPage(authService: widget.authService),
    ScanPage(authService: widget.authService),
    HistoryPage(authService: widget.authService),
    ProfilePage(authService: widget.authService),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ...,
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [...],
      ),
    );
  }
}
```

---

## 5. Token Refresh Mechanism

### Problem
Token bisa expired, user harus login ulang.

### Solution
Implement refresh token flow:

```dart
// 1. Add refresh token endpoint
POST /refresh
Request: { "refresh_token": "..." }
Response: { "token": "new_token", "refresh_token": "..." }

// 2. Store both tokens
SharedPreferences:
- auth_token (access token)
- refresh_token (refresh token)

// 3. Add interceptor ke Dio
_dio.interceptors.add(
  InterceptorsWrapper(
    onError: (e, handler) async {
      if (e.response?.statusCode == 401) {
        // Try refresh token
        final newToken = await refreshToken();
        if (newToken != null) {
          e.requestOptions.headers['Authorization'] = 'Bearer $newToken';
          return handler.resolve(await _dio.request(e.requestOptions));
        }
      }
      return handler.next(e);
    },
  ),
);
```

---

## 6. Offline Support with SQLite

### Installation
```bash
flutter pub add sqflite sqflite_common_ffi
```

### Implementation
```dart
class LocalDatabase {
  static const String _dbName = 'presensi.db';
  static const int _version = 1;
  
  Future<void> init() async {
    await openDatabase(
      _dbName,
      version: _version,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE attendance (
            id INTEGER PRIMARY KEY,
            date TEXT,
            status TEXT,
            synced INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }
  
  Future<void> saveOfflineAttendance(AttendanceHistory record) async {
    // Save locally
    // Sync when online
  }
}
```

---

## 7. Testing

### Unit Tests
```bash
flutter test test/features/scan/scan_controller_test.dart
```

### Widget Tests
```dart
testWidgets('ScanPage shows scanner', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.byType(MobileScanner), findsOneWidget);
});
```

### Integration Tests
```bash
flutter test integration_test/app_test.dart
```

---

## 8. Push Notifications

### Installation
```bash
flutter pub add firebase_messaging firebase_core
```

### Implementation
```dart
class NotificationService {
  Future<void> init() async {
    final messaging = FirebaseMessaging.instance;
    
    // Request permission
    await messaging.requestPermission();
    
    // Listen for messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got notification: ${message.notification?.title}');
    });
  }
}
```

### Server Side
Backend send notification via FCM untuk:
- Presensi dibuka
- Presensi ditutup
- Reminder presensi

---

## Development Priority

### Phase 1 (MVP) ✅ DONE
- [x] Login page
- [x] Dashboard
- [x] API service
- [x] Token management

### Phase 2 (Core)
- [ ] QR Scanner (1-2 hari)
- [ ] History page (1 hari)
- [ ] Bottom nav wiring (2 jam)

### Phase 3 (Polish)
- [ ] Profile page (1 hari)
- [ ] Token refresh (2 jam)
- [ ] Error handling improvements (1 hari)

### Phase 4 (Advanced)
- [ ] Offline support (2 hari)
- [ ] Push notifications (1 hari)
- [ ] Analytics (1 hari)

---

## Code Quality Checklist

Sebelum merge feature baru:

- [ ] `flutter analyze` - No errors/warnings
- [ ] `dart format lib/` - Properly formatted
- [ ] Unit tests - 80%+ coverage
- [ ] Widget tests - All UI tested
- [ ] API integration - Tested dengan real API
- [ ] Error handling - All error cases handled
- [ ] Documentation - Docs & comments added
- [ ] Performance - No memory leaks

---

## Useful Resources

- **Flutter Packages**: https://pub.dev
- **Dart Docs**: https://dart.dev/guides
- **Flutter Docs**: https://flutter.dev/docs
- **State Management**: https://flutter.dev/docs/development/data-and-backend/state-mgmt/intro
- **Testing**: https://flutter.dev/docs/testing

---

Last Updated: March 25, 2026
Target: Completion by April 2026

