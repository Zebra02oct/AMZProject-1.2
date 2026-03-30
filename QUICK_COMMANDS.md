# 🚀 IMMEDIATE ACTION - Copy-Paste Commands

Ikuti urutan ini dan copy-paste commands. Tidak perlu edit apapun.

---

## Step 1: Verify Route (Copy-Paste di PowerShell)

```powershell
cd C:\laragon\www\admin-web
php artisan route:list --path=api/login -vv
```

**Expected output:**
```
POST     | api/login | Api\AuthController@login
```

**⏭️ Next:** Jika tidak ada, stop dan baca `LOGIN_CHECKLIST.md` section 1.1

---

## Step 2: Clear Cache (Copy-Paste)

```powershell
cd C:\laragon\www\admin-web
php artisan optimize:clear
php artisan serve --host=0.0.0.0 --port=8000
```

**Expected output:**
```
Laravel development server started: http://0.0.0.0:8000
```

**⏭️ Next:** Server running, lanjut Step 3

---

## Step 3: Test Login Endpoint (Copy-Paste di PowerShell Baru)

```powershell
curl.exe -X POST "http://10.73.107.131:8000/api/login" `
  -H "Content-Type: application/json" `
  -H "Accept: application/json" `
  -d "{\"nis\":\"12345\",\"password\":\"123456\"}"
```

**Harusnya output:**
```json
{
  "token": "1|......",
  "user": {
    "id": 1,
    "name": "...",
    "nis": "12345"
  }
}
```

**Jika error:**
- `302 Redirect` → Cek route di `routes/api.php`
- `404 Not Found` → Route tidak ada, tambahkan
- `401 Unauthorized` → NIS/password salah
- `500 Server Error` → Cek `storage/logs/laravel.log`

**⏭️ Next:** Jika curl berhasil (status 200), lanjut Step 4

---

## Step 4: Run Flutter App (Copy-Paste)

```bash
cd C:\Users\62822\Downloads\fluterproject
flutter run
```

**Nanti di app:**
1. Tekan 🐛 icon di login page
2. Verifikasi: API Status = Connected ✓
3. Close debug screen
4. Input NIS: `12345`, Password: `123456`
5. Tekan Masuk

**Expected console output:**
```
🔐 Login attempt: NIS=12345
📦 Response: {"token":"1|...","user":{...}}
✅ Login success
```

---

## ✅ Success = Redirect ke Dashboard

Jika berhasil, akan redirect otomatis ke Dashboard page.

---

## ❌ Jika Masih Error

**Share ini:**
1. Output dari `php artisan route:list --path=api/login -vv`
2. Output dari curl command
3. Flutter console output (copy-paste baris 🔐, 📦, ❌)
4. Screenshot debug screen

---

**Siap? Mulai dari Step 1! 🎯**

