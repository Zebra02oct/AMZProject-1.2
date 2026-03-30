## 🔗 API CONTRACT MAPPING - Flutter ↔ Laravel

**Status**: Data Siswa Issue Debugging  
**Purpose**: Clear mapping of Flutter requests to Laravel responses

---

## 📱 Flutter API Calls vs Laravel Endpoints

### 1️⃣ LOGIN ENDPOINT

#### Flutter Request (dari `auth_service.dart`)
```dart
// Method: POST /api/login
// Body:
{
  "nis_or_email": "12345",
  "password": "password123"
}
```

#### Laravel Response (dari `AuthController@login()`)
```php
return response()->json([
    'token' => '1|abc123xyz...',  // Sanctum token format
    'user' => [
        'id'    => 1,
        'name'  => 'Budi Santoso',
        'nis'   => '12345',
        'kelas' => '10A',
    ]
]);
```

#### Flutter Parses To
```dart
// class LoginController
// Method: login(nis, password)

// Step 1: API call returns response
{
  'token': '1|abc123xyz...',
  'user': { 'id': 1, 'name': 'Budi Santoso', 'nis': '12345', 'kelas': '10A' }
}

// Step 2: Token saved to SharedPreferences
prefs.setString('auth_token', '1|abc123xyz...');

// Step 3: Navigate to Dashboard
```

**🔴 Common Issues:**
- ❌ `AuthException: 'NIS atau password salah'` → User tidak ditemukan atau password salah di Laravel
- ❌ Response format error → Laravel return format tidak sesuai

---

### 2️⃣ GET USER DATA ENDPOINT

#### Flutter Request (dari `dashboard_service.dart`)
```dart
// Trigger: Dashboard loads (ChangeNotifierProvider.create())
// Method: GET /api/me
// Headers: Authorization: Bearer {token}

debugPrint('🌐 [API] GET /me');
final dynamic response = await _apiService.get('/me');
```

#### Laravel Endpoint (harus di `routes/api.php`)
```php
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
});

// AuthController@me()
public function me(Request $request)
{
    $user = $request->user();  // Automatically injected from token
    
    return response()->json([
        'data' => [
            'user_id'  => $user->id,
            'name'     => $user->name,
            'nis'      => $user->nis,
            'kelas_id' => $user->kelas_id,
        ]
    ]);
}
```

#### Flutter Parses To (dari `UserData.fromJson()`)
```dart
// Response dari Laravel:
{
  'data': {
    'user_id': 1,
    'name': 'Budi Santoso',
    'nis': '12345',
    'kelas_id': '10A'
  }
}

// Flutter parsing:
UserData(
  id: 1,              // dari json['user_id']
  name: 'Budi Santoso',
  kelas: '10A',       // dari json['kelas_id']
  nis: '12345'
);

// State update:
_userData = userData;
notifyListeners();  // rebuild UI dengan data
```

**🔴 Critical Field Mapping (HARUS EXACT):**
| Laravel | Flutter `fromJson()` |
|---------|----------------------|
| `user_id` | `json['user_id']` |
| `name` | `json['name']` |
| `nis` | `json['nis']` |
| `kelas_id` | `json['kelas_id']` |

⚠️ **JANGAN**: Gunakan `id` instead of `user_id`  
⚠️ **JANGAN**: Gunakan `kelas` instead of `kelas_id`

---

### 3️⃣ GET TODAY ATTENDANCE STATUS ENDPOINT

#### Flutter Request (dari `dashboard_service.dart`)
```dart
// Trigger: Dashboard.loadDashboardData() → DashboardController
// Method: GET /api/siswa/presensi/today
// Headers: Authorization: Bearer {token}

debugPrint('🌐 [API] GET /siswa/presensi/today');
final dynamic response = await _apiService.get('/siswa/presensi/today');
```

#### Laravel Endpoint
```php
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/siswa/presensi/today', [PresensiController::class, 'today']);
});

// PresensiController@today()
public function today(Request $request)
{
    $user = $request->user();
    $today = now()->toDateString();  // 'YYYY-MM-DD'
    
    $presensi = Presensi::where('siswa_id', $user->nis)
                        ->whereDate('created_at', $today)
                        ->first();
    
    return response()->json([
        'data' => [
            'status' => $presensi ? $presensi->status : 'belum_presensi',
            'date'   => $today,
        ]
    ]);
}
```

**Valid status values**: `'hadir'`, `'terlambat'`, `'tidak_hadir'`, `'belum_presensi'`

#### Flutter Parses To (dari `AttendanceStatus.fromJson()`)
```dart
// Response dari Laravel:
{
  'data': {
    'status': 'hadir',
    'date': '2026-03-30'
  }
}

// Flutter parsing:
AttendanceStatus(
  status: 'hadir',      // determines icon, color, label
  date: '2026-03-30'
);

// In UI:
icon: status.getStatusIcon(),      // Returns: Icons.check_circle (green)
label: status.getStatusLabel(),    // Returns: 'Hadir'
color: status.getStatusColor(),    // Returns: Color(0xFF4CAF50) - green
```

**Status Icon Mapping:**
| Status | Icon | Color | Label |
|--------|------|-------|-------|
| `hadir` | ✔️ check_circle | 🟢 Green | Hadir |
| `terlambat` | ⏰ schedule | 🟡 Amber | Terlambat |
| `tidak_hadir` | ❌ cancel | 🔴 Red | Tidak Hadir |
| `belum_presensi` | ❓ help | ⚫ Grey | Belum Presensi |

---

### 4️⃣ GET ATTENDANCE HISTORY ENDPOINT

#### Flutter Request (dari `dashboard_service.dart`)
```dart
// Trigger: Dashboard.loadDashboardData()
// Method: GET /api/siswa/presensi/history?limit=5
// Headers: Authorization: Bearer {token}

debugPrint('🌐 [API] GET /siswa/presensi/history?limit=5');
final dynamic response = await _apiService.get(
    '/siswa/presensi/history',
    queryParameters: {'limit': 5}
);
```

#### Laravel Endpoint
```php
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/siswa/presensi/history', [PresensiController::class, 'history']);
});

// PresensiController@history()
public function history(Request $request)
{
    $user = $request->user();
    $limit = $request->query('limit', 10);
    
    $history = Presensi::where('siswa_id', $user->nis)
                       ->orderBy('created_at', 'desc')
                       ->limit($limit)
                       ->get(['created_at as date', 'status']);
    
    return response()->json([
        'data' => $history->map(function ($item) {
            return [
                'date'   => $item->date->format('Y-m-d'),
                'status' => $item->status,
            ];
        })->toArray()
    ]);
}
```

#### Flutter Parses To
```dart
// Response dari Laravel:
{
  'data': [
    { 'date': '2026-03-30', 'status': 'hadir' },
    { 'date': '2026-03-29', 'status': 'terlambat' },
    { 'date': '2026-03-28', 'status': 'hadir' },
  ]
}

// Flutter parsing (List<AttendanceHistory>):
List<AttendanceHistory> history = response['data']
    .map((item) => AttendanceHistory.fromJson(item))
    .toList();
// Result:
// [
//   AttendanceHistory(date: '2026-03-30', status: 'hadir'),
//   AttendanceHistory(date: '2026-03-29', status: 'terlambat'),
//   AttendanceHistory(date: '2026-03-28', status: 'hadir'),
// ]

// In UI: ListView.separated() menampilkan setiap item dengan status badge
```

---

## 🔐 Token Flow

### Token Injection Flow

```
1. Login successful
   └─> Token returned: "1|abc123xyz..."
       └─> Saved: SharedPreferences.setString('auth_token', token)

2. Next API request to protected endpoint
   └─> DashboardService.fetchUserData()
       └─> ApiService.get('/me')
           └─> _getHeadersWithToken()
               └─> SharedPreferences.getString('auth_token')
                   └─> Return: 'Authorization: Bearer 1|abc123xyz...'
                       └─> Dio injects header automatically
                           └─> Sent to Laravel

3. Laravel receives request with Authorization header
   └─> Middleware auth:sanctum checks token
       └─> Token valid? 
           ├─> YES: $request->user() is populated
           │   └─> Return user data
           └─> NO: Return 401 Unauthorized
```

### Code Flow in `api_service.dart`
```dart
Future<Map<String, dynamic>> _getHeadersWithToken({
    Map<String, dynamic>? customHeaders,
}) async {
    final headers = {...?customHeaders};
    
    try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final String? token = prefs.getString('auth_token');
        if (token != null && token.isNotEmpty) {
            // Format: "Bearer {token}"
            headers['Authorization'] = 'Bearer $token';
            debugPrint('🔐 [ApiService] Injecting token: $token');
        }
    } catch (e) {
        debugPrint('🔴 [ApiService] Error getting token: $e');
    }
    
    return headers;
}
```

---

## ❌ Common Mapping Errors

### Error 1: Wrong Response Wrapper
**❌ Wrong** (Laravel):
```php
return response()->json([
    'user_id' => 1,
    'name' => 'Budi'
]);
```

**✅ Correct** (Laravel):
```php
return response()->json([
    'data' => [
        'user_id' => 1,
        'name' => 'Budi'
    ]
]);
```

---

### Error 2: Wrong Field Names
**❌ Wrong** (Laravel):
```php
return response()->json([
    'data' => [
        'id' => 1,          // ← Should be 'user_id'
        'class' => '10A',   // ← Should be 'kelas_id'
    ]
]);
```

**✅ Correct** (Laravel):
```php
return response()->json([
    'data' => [
        'user_id' => 1,
        'kelas_id' => '10A'
    ]
]);
```

---

### Error 3: Missing Data Array
**❌ Wrong** (Laravel):
```php
// Endpoint /siswa/presensi/history returns
return response()->json([
    ['date' => '2026-03-30', 'status' => 'hadir']
]);
```

**✅ Correct** (Laravel):
```php
return response()->json([
    'data' => [
        ['date' => '2026-03-30', 'status' => 'hadir']
    ]
]);
```

---

### Error 4: Token Not Sent
**Symptom**: Always 401 Unauthorized

**Cause**: Laravel endpoint doesn't receive Authorization header  
**Check**: 
```bash
# In Laravel, add logging:
Log::info('Authorization: ' . request()->header('Authorization'));

# Should see: Authorization: Bearer 1|xxx...
# If empty, check Flutter _getHeadersWithToken()
```

---

## 🧪 Verification Checklist

- [ ] Login endpoint returns: `{ 'token': '1|xxx...', 'user': {...} }`
- [ ] `/api/me` endpoint returns: `{ 'data': { 'user_id': ..., 'name': ..., 'nis': ..., 'kelas_id': ... } }`
- [ ] `/api/siswa/presensi/today` returns: `{ 'data': { 'status': '...', 'date': '...' } }`
- [ ] `/api/siswa/presensi/history` returns: `{ 'data': [ { 'date': '...', 'status': '...' }, ... ] }`
- [ ] All protected endpoints have `auth:sanctum` middleware
- [ ] Token format is `1|xxx...` (Sanctum plain text format)
- [ ] Flutter received token and saved to SharedPreferences
- [ ] Dio injects `Authorization: Bearer {token}` header automatically
- [ ] Status values are one of: `hadir`, `terlambat`, `tidak_hadir`, `belum_presensi`

---

**Created**: March 30, 2026  
**Ref**: Flutter dashboard_service.dart ↔ Laravel API responses

