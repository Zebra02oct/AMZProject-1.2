# API Response Examples - Testing Reference

Gunakan file ini sebagai referensi untuk testing atau setup mock API.

## Login Endpoint

### POST /login
**Request:**
```json
{
  "nis": "12345",
  "password": "password123"
}
```

**Success Response (200):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "name": "Ilan",
    "role": "siswa"
  }
}
```

**Error Response (401):**
```json
{
  "message": "Unauthorized",
  "code": "invalid_credentials"
}
```

**Error Response (500):**
```json
{
  "message": "Server error",
  "code": "server_error"
}
```

---

## User Endpoint

### GET /me
**Headers:**
```
Authorization: Bearer {token}
```

**Success Response (200):**
```json
{
  "data": {
    "id": 1,
    "name": "Ilan",
    "kelas": "10A",
    "nis": "12345"
  }
}
```

**Response jika tidak ada data:**
```json
{
  "data": null
}
```

---

## Attendance Status - Today

### GET /attendance/today
**Headers:**
```
Authorization: Bearer {token}
```

**Response - Hadir (200):**
```json
{
  "data": {
    "status": "hadir",
    "date": "2026-03-25"
  }
}
```

**Response - Terlambat (200):**
```json
{
  "data": {
    "status": "terlambat",
    "date": "2026-03-25",
    "time": "07:35"
  }
}
```

**Response - Belum Presensi (200):**
```json
{
  "data": {
    "status": "belum_presensi",
    "date": "2026-03-25"
  }
}
```

**Response - Tidak Hadir (200):**
```json
{
  "data": {
    "status": "tidak_hadir",
    "date": "2026-03-25"
  }
}
```

---

## Attendance History

### GET /attendance/history?limit=5
**Headers:**
```
Authorization: Bearer {token}
```

**Success Response (200):**
```json
{
  "data": [
    {
      "date": "2026-03-25",
      "status": "hadir"
    },
    {
      "date": "2026-03-24",
      "status": "terlambat"
    },
    {
      "date": "2026-03-23",
      "status": "hadir"
    },
    {
      "date": "2026-03-22",
      "status": "hadir"
    },
    {
      "date": "2026-03-21",
      "status": "tidak_hadir"
    }
  ]
}
```

**Empty Response:**
```json
{
  "data": []
}
```

---

## Testing dengan Postman / cURL

### Example: Login dengan cURL
```bash
curl -X POST http://localhost:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{"nis":"12345","password":"password123"}'
```

### Example: Get User Data
```bash
curl -X GET http://localhost:8000/api/me \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json"
```

### Example: Get Today Status
```bash
curl -X GET http://localhost:8000/api/attendance/today \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json"
```

### Example: Get History
```bash
curl -X GET "http://localhost:8000/api/attendance/history?limit=5" \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json"
```

---

## Status Values Reference

| Status | Tipe | Deskripsi |
|--------|------|-----------|
| `hadir` | string | Siswa hadir tepat waktu |
| `terlambat` | string | Siswa datang terlambat |
| `tidak_hadir` | string | Siswa tidak hadir sama sekali |
| `belum_presensi` | string | Sesi presensi belum dimulai atau siswa belum submit |

---

## API Base URLs (Development)

Sesuaikan dengan backend server:

```dart
// LAN (Physical Device)
http://10.23.50.131:8000/api

// Android Emulator
http://10.0.2.2:8000/api

// iOS Simulator / Desktop
http://127.0.0.1:8000/api

// Custom via CLI
flutter run --dart-define API_BASE_URL=http://your-server:port/api
```

---

## Mock API untuk Development

Jika belum punya backend, bisa gunakan:

1. **Postman Mock Server**
   - Setup di Postman
   - Get mock server URL
   - Run dengan: `flutter run --dart-define API_BASE_URL=https://mock-server-url`

2. **Mockoon** (Desktop app)
   - Install Mockoon
   - Create environment dengan endpoints di atas
   - Export & run
   - Usually: `http://localhost:3000/api`

3. **JSON Server** (Node.js)
   ```bash
   npm install -g json-server
   json-server --watch db.json --port 3000
   ```
   Create `db.json`:
   ```json
   {
     "login": { "token": "test-token", "user": {...} },
     "me": { "data": {...} },
     "attendance": { "today": {...}, "history": [...] }
   }
   ```

---

## Troubleshooting API Calls

### Issue: "Tidak dapat terhubung ke server"
- Cek base URL di ApiService
- Cek jika server sedang running
- Cek network connectivity
- Try ping server: `ping 10.23.50.131`

### Issue: "NIS atau password salah"
- Backend return 401 status code
- Check credentials yang dikirim
- Check backend validation logic

### Issue: Response parsing error
- Cek format JSON response
- Pastikan field names sesuai dengan model
- Lihat console output untuk response body

### Issue: Token expired
- TODO: Implement token refresh mechanism
- Currently: User perlu login ulang

---

## Response Format Standards

All API responses should follow:

**Success Response:**
```json
{
  "status": true,
  "message": "Success",
  "data": { ... }
}
```

**Error Response:**
```json
{
  "status": false,
  "message": "Error message",
  "code": "error_code"
}
```

**Current implementation handles flexible format:**
- Response dari `/me` bisa direct object atau nested di `data`
- Response dari `/login` bisa berbentuk `{token, user}` atau `{data: {token, user}}`
- Service akan parse otomatis

---

Last Updated: March 25, 2026

