# Getting Started - Panduan Menjalankan Aplikasi

## 📋 Pre-requisites

Pastikan sudah install:
- ✅ Flutter 3.x (check: `flutter --version`)
- ✅ Dart 3.11.3+ (included dengan Flutter)
- ✅ Android Studio / Xcode / Visual Studio (sesuai platform)
- ✅ Connected device atau emulator/simulator

## 🚀 Quick Start

### 1. Install Dependencies
```bash
cd fluterproject
flutter pub get
```

**Output yang diharapkan:**
```
Got dependencies!
7 packages have newer versions incompatible with dependency constraints.
```

### 2. Check Setup
```bash
flutter doctor
```

Pastikan semua ✅ verde (atau minimal Android dan Dart).

### 3. Run App
```bash
# Auto-detect device
flutter run

# Atau specific device
flutter run -d emulator-5554
flutter run -d <device_id>
```

### 4. Login
**Test credentials:**
```
NIS: 12345
Password: password123
```

(Sesuaikan dengan backend Anda)

### 5. View Dashboard
Setelah login, akan melihat:
- ✅ Greeting dengan nama
- ✅ Status presensi hari ini
- ✅ Tombol scan QR
- ✅ Riwayat presensi terakhir

## 🛠️ Common Commands

### Development
```bash
# Hot reload (UI changes)
flutter run

# Full restart
flutter run -R

# Debug mode (default)
flutter run --debug

# Release build
flutter run --release
```

### Code Quality
```bash
# Check for errors
flutter analyze

# Format code
dart format lib/

# Run tests (when available)
flutter test
```

### Cleanup
```bash
# Remove build artifacts
flutter clean

# Reinstall dependencies
flutter pub get

# Full reset
flutter clean && flutter pub get
```

## 🔧 API Configuration

### Option 1: Default (LAN)
Aplikasi akan otomatis menggunakan:
```
http://10.23.50.131:8000/api
```

Pastikan backend running di URL ini.

### Option 2: Custom URL via CLI
```bash
flutter run --dart-define API_BASE_URL=http://192.168.1.100:8000/api
```

### Option 3: Android Emulator
Emulator tidak bisa akses `10.23.50.131` secara default.
Gunakan:
```bash
flutter run -d emulator-5554 --dart-define API_BASE_URL=http://10.0.2.2:8000/api
```

(Replace `10.0.2.2` dengan IP emulator yang benar)

## 📱 Testing on Different Devices

### Physical Android Device
1. Connect via USB
2. Enable USB Debugging di device
3. Run: `flutter run`

### Android Emulator
1. Buka Android Studio
2. Launch AVD (Android Virtual Device)
3. Run: `flutter run`
4. Use `10.0.2.2` for localhost

### iOS Simulator
1. Buka Xcode atau Terminal
2. Run: `open -a Simulator`
3. Run: `flutter run`
4. Use `127.0.0.1` for localhost

### Windows Desktop
1. Enable Windows as development device
2. Run: `flutter run -d windows`

## 🧪 Testing Flow

### Manual Testing Checklist

**Login Screen:**
- [ ] Open app → See login page
- [ ] Empty NIS → Error message
- [ ] Password < 6 char → Error message
- [ ] Valid NIS + password → Dashboard
- [ ] Invalid credentials → Error "NIS atau password salah"
- [ ] Network error → Error "Tidak dapat terhubung ke server"

**Dashboard:**
- [ ] See user greeting with name
- [ ] See user class
- [ ] See attendance status with color
- [ ] Pull-to-refresh → Reload data
- [ ] See recent history list
- [ ] Click bottom nav tabs (placeholder)
- [ ] Click logout → Back to login
- [ ] Close app & reopen → Still logged in

**Error Scenarios:**
- [ ] Disconnect wifi → Error state
- [ ] Invalid token → Logout & go to login
- [ ] API timeout → Retry button

## 🔍 Debug Tips

### View Console Logs
API calls akan di-log otomatis:
```
[INFO] POST /login
[INFO] REQUEST: {nis: 12345, password: ***}
[INFO] RESPONSE: {token: ..., user: ...}
```

### Use Flutter DevTools
```bash
flutter run
# Tekan 'd' untuk open DevTools
```

### Hot Reload Shortcut
Saat `flutter run` aktif:
- Press 'r' → Hot Reload (cepat, keep state)
- Press 'R' → Hot Restart (full reload)
- Press 'q' → Quit

## 🚨 Troubleshooting

### "Device not found"
```bash
flutter devices  # List available devices

# Build & deploy
flutter run -d <device_id>
```

### "Gradle build failed"
```bash
flutter clean
cd android && ./gradlew clean && cd ..
flutter pub get
flutter run
```

### "NDK error"
```bash
# Delete corrupted NDK
rm -rf ~/AppData/Local/Android/sdk/ndk/

# Let Android Studio re-download
flutter run
```

### "API connection timeout"
- Check server is running
- Check API_BASE_URL is correct
- Check firewall/network
- Try: `ping 10.23.50.131`

### "Provider errors in analyzer"
Cache issue (false positive):
```bash
flutter clean && flutter pub get
# Errors will disappear
```

App tetap jalan meski analyzer error.

## 📦 Building for Production

### Android APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (Google Play)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS
```bash
flutter build ios --release
# Output: build/ios/iphoneos/Runner.app
```

### Windows EXE
```bash
flutter build windows --release
# Output: build/windows/runner/Release/fluterproject.exe
```

## 📚 Documentation Files

Project includes:
- **AGENTS.md** - Comprehensive architecture guide
- **IMPLEMENTATION_SUMMARY.md** - What's implemented
- **API_EXAMPLES.md** - Sample API responses
- **lib/features/dashboard/README.md** - Dashboard docs

## 🎯 Next Steps

1. **Setup Backend** - Make sure API endpoints are ready
2. **Test Login** - Verify authentication works
3. **Test Dashboard** - Check all data loads correctly
4. **Configure API URL** - Update if using custom server
5. **Test on Device** - Physical device testing
6. **Implement QR Scanner** - Next feature
7. **Add Tests** - Unit & widget tests

## 💡 Tips

- Use `flutter run -d chrome` for web debugging (if supported)
- Set breakpoints in VS Code for debugging
- Use `--verbose` flag for detailed logs: `flutter run --verbose`
- Check `pubspec.lock` if dependencies conflict

## 📞 Support

If issues:
1. Check **AGENTS.md** troubleshooting section
2. Run `flutter doctor` to diagnose
3. Check API endpoint with Postman
4. Review console output for errors

---

**Happy coding! 🎉**

For more details, see AGENTS.md and IMPLEMENTATION_SUMMARY.md

