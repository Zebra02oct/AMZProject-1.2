# AGENTS.md - Aplikasi Presensi Siswa Flutter

**Status**: Active Development | **Last Updated**: March 28, 2026  
**Target Audience**: AI Agents, Developers

## Project Overview

**Aplikasi Mobile Presensi Siswa** - Flutter cross-platform app (Android, iOS) untuk sistem presensi berbasis QR code dengan backend Laravel. 

- **Framework**: Flutter 3.x + Provider state management
- **Backend**: Laravel 12 (separate project at `C:\laragon\www\admin-web`)
- **Current Status**: Login & Dashboard MVP implemented, debugging phase

---

## Architecture Overview

### Feature-First Structure
```
lib/
├── main.dart                    # App root + AuthGate
├── services/
│   └── api_service.dart         # HTTP client (Dio) + token management
├── features/
│   ├── auth/                    # Authentication module
│   │   ├── login_page.dart      # UI + Provider setup
│   │   ├── login_controller.dart # ChangeNotifier + validation
│   │   └── auth_service.dart    # API calls + token storage
│   ├── onboarding/              # Onboarding module (Welcome, QR, GPS)
│   │   └── onboarding_page.dart # 3-screen intro with animations
│   ├── dashboard/               # Dashboard module (MVP)
│   │   ├── dashboard_page.dart  # UI + navigation
│   │   ├── dashboard_controller.dart # State management
│   │   └── dashboard_service.dart    # API calls
│   ├── scan/                    # QR scan (TODO)
│   └── history/                 # History (TODO)
├── models/                      # Data models (defines in services for now)
└── widgets/                     # Shared UI components (planned)
```

**Key Principle**: Each feature is **self-contained** with Page → Controller → Service hierarchy.

---

## Critical Development Workflow

### Setup & First Run
```bash
cd C:\Users\62822\Downloads\fluterproject

# 1. Get dependencies
flutter pub get

# 2. Check for errors
flutter analyze

# 3. Run on device (physical device or emulator)
flutter run
```

### Network Configuration (CRITICAL)
The app uses **LAN IP for API communication**:

| Device Type | Base URL | Details |
|------------|----------|---------|
| **Physical Device (actual phone)** | `http://10.73.107.131:8000/api` | Use actual laptop IP on network |
| **Android Emulator** | `http://10.0.2.2:8000/api` | Special IP to reach host machine |
| **iOS Simulator** | `http://127.0.0.1:8000/api` | Localhost |

**Current Setup**: Using physical device on network `192.168.8.x` (WiFi).  
**IP Check**: Run `ipconfig` to find current IP. Update `_defaultLanBaseUrl` in `api_service.dart` if IP changes.

### Running Laravel Backend
```bash
cd C:\laragon\www\admin-web

# Start Laravel development server
php artisan serve 0.0.0.0:8000

# The 0.0.0.0 is CRITICAL - allows external connections from other devices
```

**Issue**: Server started with `php artisan serve` (defaults to 127.0.0.1) won't accept connections from physical devices. Must use `0.0.0.0`.

### Debug Mode During Development
Debug logs are printed with emoji prefixes:

```
✅ [Success operations]
❌ [Errors]
🌐 [API requests]
📦 [Response data]
📊 [Dashboard operations]
🔴 [Critical errors]
```

**To see logs**:
- Android: `flutter run` shows console output
- Check Flutter DevTools: `flutter run` then press `v` for verbose

---

## Core Patterns

### 1. Authentication Flow

**AuthGate** (main.dart):
1. Check if token exists in SharedPreferences (key: `auth_token`)
2. If token exists → Show DashboardPage
3. If no token → Show LoginPage

**Login Process**:
```
User input NIS + Password
→ LoginController validates (not empty, password ≥6 chars)
→ AuthService.login() calls POST /api/login
→ Backend returns {token, user}
→ Save token to SharedPreferences
→ Navigate to Dashboard
→ Dashboard auto-fetches user data
```

**Important**: Token is automatically sent in headers by ApiService (via Dio interceptor).

### 2. State Management (Provider + ChangeNotifier)

**Pattern** (used everywhere):
```dart
// 1. Service = Business Logic
class DashboardService {
  Future<UserData> fetchUserData() async { ... }
}

// 2. Controller = State (extends ChangeNotifier)
class DashboardController extends ChangeNotifier {
  Future<void> loadDashboardData() async {
    _isLoading = true;
    notifyListeners();
    // ... call service ...
  }
}

// 3. Page = Setup + Navigation
class DashboardPage extends StatelessWidget {
  MultiProvider(
    providers: [
      Provider<DashboardService>(create: ...),
      ChangeNotifierProvider<DashboardController>(create: ...),
    ],
    child: _DashboardView(),
  )
}

// 4. View = UI
class _DashboardView extends StatefulWidget {
  Consumer<DashboardController>(
    builder: (_, controller, __) {
      if (controller.isLoading) return LoadingWidget();
      if (controller.error != null) return ErrorWidget();
      return DataWidget(controller.userData);
    }
  )
}
```

**Why this pattern**:
- **Service** is testable and reusable
- **Controller** handles state without UI logic
- **Page** manages dependency injection
- **View** is pure presentation (rebuilds on state changes)

### 3. API Service Setup

**File**: `lib/services/api_service.dart`

**Features**:
- Wraps Dio with auto base URL resolution
- Built-in request/response logging
- Automatic token injection (if exists in SharedPreferences)
- Timeout handling (15s connect, 20s receive)

**Key Code**:
```dart
// Auto-resolves based on platform
static const String _defaultLanBaseUrl = 'http://10.73.107.131:8000/api';
static const String _androidEmulatorBaseUrl = 'http://10.0.2.2:8000/api';

// Can override via CLI
flutter run --dart-define API_BASE_URL=http://192.168.8.155:8000/api
```

### 4. Error Handling Pattern

**Custom exceptions** distinguish error types:
```dart
class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}

class DashboardException implements Exception {
  DashboardException(this.message);
  final String message;
}
```

**Usage**:
```dart
try {
  await service.login(...);
} on DioException catch (e) {
  if (e.response?.statusCode == 401) {
    throw AuthException('NIS atau password salah');
  }
  if (e.type == DioExceptionType.connectionTimeout) {
    throw AuthException('Tidak dapat terhubung ke server');
  }
} on AuthException {
  rethrow;
} catch (e) {
  throw AuthException('Terjadi kesalahan: ${e.toString()}');
}
```

**All error messages are in Indonesian (user-friendly)**

---

## API Contracts (Backend Integration)

### ✅ Implemented Endpoints

#### 1. POST `/api/login`
**Request**:
```json
{
  "nis_or_email": "12345",
  "password": "password"
}
```

**Response (Success 200)**:
```json
{
  "token": "1|abc123xyz",
  "user": {
    "id": 1,
    "name": "Budi Santoso",
    "kelas": "10A",
    "nis": "12345"
  }
}
```

**Response (Error 401)**:
```json
{
  "message": "Unauthorized"
}
```

#### 2. GET `/api/me` (Requires Token)
**Headers**: `Authorization: Bearer {token}`

**Response (Success 200)**:
```json
{
  "data": {
    "id": 1,
    "name": "Budi Santoso",
    "kelas": "10A",
    "nis": "12345"
  }
}
```

#### 3. GET `/api/siswa/presensi/today` (Requires Token)
**Response**:
```json
{
  "data": {
    "status": "belum_presensi|hadir|terlambat|tidak_hadir",
    "date": "2026-03-28"
  }
}
```

#### 4. GET `/api/siswa/presensi/history?limit=5` (Requires Token)
**Response**:
```json
{
  "data": [
    {"date": "2026-03-28", "status": "belum_presensi"},
    {"date": "2026-03-27", "status": "hadir"}
  ]
}
```

### 🔄 Current Issues & Debugging

**Endpoint Mismatch**: 
- App uses `/siswa/presensi/today` (correct based on route list)
- Old code referenced `/attendance/today` (outdated)
- Similar for history endpoint

**Debug Command**: Check real endpoints:
```bash
cd C:\laragon\www\admin-web
php artisan route:list | grep api
```

---

## File Reference Guide

| File | Purpose | Current State |
|------|---------|---------------|
| `lib/main.dart` | App entry + AuthGate | ✅ Complete - no bypass |
| `lib/services/api_service.dart` | HTTP wrapper + token injection | ✅ Complete |
| `lib/features/auth/auth_service.dart` | Login + token save/load | ✅ Complete - debug removed |
| `lib/features/auth/login_controller.dart` | State + validation | ✅ Complete - debug removed |
| `lib/features/auth/login_page.dart` | Login UI | ✅ Complete |
| `lib/features/dashboard/dashboard_service.dart` | Dashboard API calls | ⚠️ Debug added, endpoints under review |
| `lib/features/dashboard/dashboard_controller.dart` | Dashboard state | ⚠️ Debug added |
| `lib/features/dashboard/dashboard_page.dart` | Dashboard UI | ⚠️ WIP - error display needs refinement |

---

## Debugging Dashboard Error

**Error**: "Gagal mengambil data user"

**Root Causes to Check** (in order):
1. **Token not being sent** → Check ApiService token injection
2. **Endpoint wrong** → Check Laravel route list  
3. **Backend not running** → Check `php artisan serve 0.0.0.0:8000` is active
4. **IP address wrong** → Run `ipconfig` and update `_defaultLanBaseUrl`
5. **Response format mismatch** → Check `response['data']` parsing

**How to Debug**:
```
When dashboard loads:
1. Look for 🌐 [API] GET /me in console
2. Check 📦 Response output
3. If error: see 🔴 [API] error details
4. Match response structure to UserData.fromJson()
```

---

## Common Patterns & Conventions

### Input Validation
**Always validate before API call** (in Controller, not Service):
```dart
if (input.isEmpty) {
  _errorMessage = 'Field tidak boleh kosong';
  notifyListeners();
  return false;
}
```

### Loading States
- Set `_isLoading = true` BEFORE async operation
- Set `_isLoading = false` in finally block
- Always call `notifyListeners()` to trigger rebuild

### Error Messages
- **Login errors**: "NIS atau password salah", "Tidak dapat terhubung ke server"
- **Dashboard errors**: "Gagal mengambil data user", "Gagal mengambil status presensi"
- **All in Indonesian** (user-friendly)

### Widget Structure
- **Public Page** (stateless): MultiProvider setup
- **Private View** (stateful): Actual UI logic
- Separates dependency injection from presentation

---

## Development Commands (Quick Reference)

```bash
# Analysis & Linting
flutter analyze
dart format lib/

# Testing
flutter test
flutter test --coverage

# Run on specific device
flutter run -d emulator-5554
flutter run -d physical-device

# Clean rebuild (if issues)
flutter clean && flutter pub get

# Run with custom API URL
flutter run --dart-define API_BASE_URL=http://192.168.8.155:8000/api

# Show verbose output
flutter run -v
```

### Hot Reload vs Hot Restart
- **r (Hot Reload)**: Fast, keeps app state - use for UI changes
- **R (Hot Restart)**: Full reload - use when dependencies change or token clears

---

## Critical Notes for AI Agents

### ⚠️ High-Priority Issues
1. **Network setup is fragile** - IP addresses change, backend must use `0.0.0.0`
2. **Token management** - Token stored in SharedPreferences, no refresh mechanism yet
3. **Debug output** - Heavily instrumented with debugPrint, remove for production
4. **Endpoint names** - Check Laravel routes frequently, API contracts evolve

### 🔧 Common Debugging Steps
1. First check: Is backend running? (`php artisan serve 0.0.0.0:8000`)
2. Second check: What's the device IP? (`ipconfig`)
3. Third check: Are API endpoints matching route list?
4. Fourth check: Is response structure correct? (check `response['data']`)

### 📝 Code Style
- Use const constructors everywhere (performance)
- ChangeNotifier for state, not setState
- Service methods are async/await
- All strings in Indonesian
- Emoji prefix for debug logs

### 🚀 Next Steps After Dashboard
1. **QR Scanner Page** - Use `mobile_scanner` library
2. **GPS Location** - Validate location before scan
3. **Scan API** - POST to `/api/siswa/presensi/scan` with QR + GPS
4. **History Page** - Display attendance records
5. **Profile Page** - Edit user data

---

## Tech Stack & Key Dependencies

```yaml
provider: ^6.0.0          # State management
dio: ^5.4.0               # HTTP client
shared_preferences: ^2.5.3 # Token storage
mobile_scanner: ^3.5.0    # QR scanning
geolocator: ^11.0.0       # GPS location
flutter_lints: ^6.0.0     # Code quality
```

---

**Generated by AI Analysis** | Last synced with codebase March 28, 2026

