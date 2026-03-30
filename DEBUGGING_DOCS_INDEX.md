## 📚 DEBUGGING DOCUMENTATION - Data Siswa Issue

**Created**: March 30, 2026  
**Purpose**: Complete debugging guide for Flutter-Laravel integration  
**Status**: Ready for implementation

---

## 📖 Documentation Created

### 1️⃣ **QUICK_FIX_DATA_SISWA.md** (⭐ START HERE)
**Read time**: 5 minutes  
**What**: Quick step-by-step fix guide  
**Includes**:
- Backend running checklist
- IP address update procedure
- Console output verification
- Error-to-solution mapping table
- Manual cURL testing commands

👉 **Buka file ini dulu untuk quick reference**

---

### 2️⃣ **FLUTTER_CONSOLE_DEBUG_GUIDE.md** (🔍 For Deep Debugging)
**Read time**: 10 minutes  
**What**: How to analyze Flutter console output  
**Includes**:
- Opening Flutter console (3 methods)
- Console log prefix explanation
- 5 error scenarios dengan solusi
- Step-by-step debugging workflow
- Advanced troubleshooting guide

👉 **Gunakan untuk menganalisis error detail di console**

---

### 3️⃣ **LARAVEL_BACKEND_CHECKLIST.md** (✅ For Backend Verification)
**Read time**: 15 minutes  
**What**: Complete Laravel backend setup verification  
**Includes**:
- Routes registration checklist
- AuthController `me()` implementation
- Sanctum configuration
- Middleware setup
- CORS configuration
- PresensiController implementation
- Testing with Postman/cURL
- Field names mapping

👉 **Gunakan untuk memverifikasi Laravel code**

---

### 4️⃣ **FLUTTER_LARAVEL_API_MAPPING.md** (🔗 For API Contract)
**Read time**: 12 minutes  
**What**: Exact request/response mapping  
**Includes**:
- 4 main endpoints with full details
- Request format (from Flutter)
- Response format (from Laravel)
- How Flutter parses responses
- Token flow explanation
- Common mapping errors
- Field name verification

👉 **Gunakan untuk memahami API contract details**

---

## 🎯 Quick Navigation

### Scenario: "App dapat login tapi tidak muncul user data"

1. **First**: Buka `QUICK_FIX_DATA_SISWA.md`
2. **Check**: Backend running + IP address benar
3. **Run**: Flutter dan lihat console
4. **Look for**: `🌐 [API] GET /me` dan response-nya
5. **If error**: Buka `FLUTTER_CONSOLE_DEBUG_GUIDE.md` section "Error Scenarios"
6. **If Laravel error**: Buka `LARAVEL_BACKEND_CHECKLIST.md` untuk verifikasi code

---

### Scenario: "Tidak tahu endpoint Laravel mana yang salah"

1. **Buka**: `FLUTTER_LARAVEL_API_MAPPING.md`
2. **Lihat**: Section untuk endpoint yang error
3. **Compare**: Field names dan structure
4. **Fix**: Laravel code sesuai contoh
5. **Test**: dengan cURL di section testing

---

### Scenario: "Dashboard Debug page error"

1. **Buka** app → menu → 🔧 Debug
2. **Klik** "Run Full Diagnostics"
3. **Lihat** "Debug Log" section
4. **Check** "Dashboard State" untuk controller data
5. **Buka** `FLUTTER_CONSOLE_DEBUG_GUIDE.md` untuk interpretasi log

---

## 🔄 Complete Debugging Flow

```
┌─────────────────────────────────┐
│ 1. Check Backend (1 min)        │
│    php artisan serve 0.0.0.0:8000
└─────────────┬───────────────────┘
              │
┌─────────────▼───────────────────┐
│ 2. Update IP Address (1 min)    │
│    ipconfig & update flutter    │
└─────────────┬───────────────────┘
              │
┌─────────────▼───────────────────┐
│ 3. Run Flutter (2 min)          │
│    flutter run                  │
└─────────────┬───────────────────┘
              │
┌─────────────▼───────────────────┐
│ 4. Monitor Console (2 min)      │
│    Look for 🌐 🔴 logs         │
└─────────────┬───────────────────┘
              │
        ┌─────┴─────┐
        │           │
    ✅ Works    ❌ Error
        │           │
        ▼           ▼
    Enjoy!    Analyze Console
                    │
        ┌───────────┴───────────┐
        │                       │
   Check Flutter         Check Laravel
   Console Log              Code
        │                       │
        ▼                       ▼
   See Guide #2           See Guide #3
```

---

## 📱 Flutter Console Log Reference

### Request Log
```
🌐 [API] GET /me
```
**Meaning**: Request sent to `/me` endpoint

### Response Log
```
📦 [API] Response type: Map<String, dynamic>
📦 [API] Response: {data: {user_id: 1, name: Budi, ...}}
```
**Meaning**: Response received and parsed

### Token Injection Log
```
🔐 [ApiService] Injecting token: 1|abc123xyz...
```
**Meaning**: Token found and added to Authorization header

### Error Log
```
🔴 [API] DioException on /me
   Type: connectionError
   Status: null
```
**Meaning**: Error occurred, check type and status

---

## 🧪 Testing Commands

### Test Backend Running
```bash
cd C:\laragon\www\admin-web
php artisan serve 0.0.0.0:8000
```

### Test Routes Registered
```bash
php artisan route:list | grep api
```

### Test Endpoint with cURL (after login)
```bash
curl -X GET http://192.168.8.155:8000/api/me \
  -H "Authorization: Bearer 1|TOKEN_HERE" \
  -H "Content-Type: application/json"
```

### Test Flutter App
```bash
cd C:\Users\62822\Downloads\fluterproject
flutter run
```

---

## ✅ Success Indicators

✅ **Dashboard Loading Correctly When**:
- User name displayed (e.g., "Halo, Budi Santoso 👋")
- Kelas displayed (e.g., "Kelas: 10A")
- Status Hari Ini card shows status with icon
- Riwayat Terakhir shows attendance records
- 🔧 Debug page shows green indicators

❌ **Error Signs**:
- Circular loading spinner forever
- "Gagal mengambil data user" error message
- Empty profile info
- Console shows 🔴 error logs

---

## 📞 Support Checklist

When asking for help, include:

- [ ] Backend running: `php artisan serve 0.0.0.0:8000` (YES/NO)
- [ ] IP address used: `http://XXX.XXX.X.XXX:8000/api`
- [ ] Error message from Flutter: (copy-paste)
- [ ] Console output: (screenshot or copy relevant logs)
- [ ] Laravel route list output: `php artisan route:list | grep api` (paste)
- [ ] Manual cURL test result: (paste response)

---

## 🚀 Files Included in Project

```
fluterproject/
├── QUICK_FIX_DATA_SISWA.md                   ⭐ Start here
├── FLUTTER_CONSOLE_DEBUG_GUIDE.md            🔍 Deep debug
├── LARAVEL_BACKEND_CHECKLIST.md              ✅ Backend verify
├── FLUTTER_LARAVEL_API_MAPPING.md            🔗 API contract
└── lib/features/dashboard/
    ├── dashboard_debug_page.dart             🔧 Debug UI
    └── [other dashboard files]
```

---

## 🎓 Learning Path

**Beginner** (5 min):
→ Read `QUICK_FIX_DATA_SISWA.md`

**Intermediate** (20 min):
→ Read `FLUTTER_CONSOLE_DEBUG_GUIDE.md` + `LARAVEL_BACKEND_CHECKLIST.md`

**Advanced** (30 min):
→ Read `FLUTTER_LARAVEL_API_MAPPING.md` + implement fixes

**Expert** (60 min):
→ Master all docs + can debug any issue independently

---

## 💡 Pro Tips

1. **Always start with backend running**
   ```bash
   php artisan serve 0.0.0.0:8000
   ```
   Check terminal shows "Laravel development server started"

2. **Use 🔧 Debug page in Flutter**
   - Quick endpoint testing
   - See current state
   - No need to open browser

3. **Check console BEFORE opening issue**
   - 70% of issues visible in console logs
   - 🌐 logs show requests
   - 🔴 logs show errors

4. **Use cURL to verify endpoint**
   ```bash
   curl -X GET http://IP:8000/api/me \
     -H "Authorization: Bearer TOKEN"
   ```
   - Isolates Flutter from equation
   - Verifies Laravel working correctly

5. **Compare response with mapping doc**
   - Use `FLUTTER_LARAVEL_API_MAPPING.md`
   - Check field names are EXACT
   - Check response wrapper format

---

## 📝 Version Info

**Created**: March 30, 2026  
**Flutter Version**: 3.x  
**Laravel Version**: 12+  
**State Management**: Provider  
**HTTP Client**: Dio  
**Authentication**: Sanctum

---

**🎯 Next Steps**:
1. Open `QUICK_FIX_DATA_SISWA.md`
2. Follow steps 1-4
3. Check console output
4. Use this docs to resolve any issues

Good luck! 🚀


