# Dependencies Installation Guide

## Dependency yang Telah Ditambahkan ✅

Berikut ini adalah dependency yang telah ditambahkan ke `pubspec.yaml` untuk memenuhi kebutuhan Anda:

### 1. **QR Scanner** - `mobile_scanner: ^3.5.0`
   - Package untuk scanning QR code menggunakan kamera device
   - Mendukung Android, iOS, dan Web
   - [Dokumentasi](https://pub.dev/packages/mobile_scanner)

### 2. **GPS Location** - `geolocator: ^11.0.0`
   - Package untuk mendapatkan lokasi GPS perangkat
   - Akurat dan hemat battery
   - Mendukung Android, iOS, dan Windows
   - [Dokumentasi](https://pub.dev/packages/geolocator)

### 3. **API** - `dio: ^5.4.0`
   - Package untuk HTTP requests yang powerful dan fleksibel
   - Support interceptors, timeout, retry logic
   - Lebih modern dari package `http`
   - [Dokumentasi](https://pub.dev/packages/dio)

### 4. **State Management** - `provider: ^6.0.0`
   - Package untuk state management yang mudah digunakan
   - Official recommendation dari Flutter team
   - Kombinasi dari InheritedWidget dan ChangeNotifier
   - [Dokumentasi](https://pub.dev/packages/provider)

## Cara Menginstall Dependencies

### Prasyarat
- Flutter SDK harus terinstall dan ada di PATH environment variable
- Pastikan `pubspec.yaml` sudah ter-update dengan dependency di atas

### Langkah 1: Refresh pubspec.yaml
```bash
flutter pub get
# atau
flutter pub upgrade
```

### Langkah 2: Verifikasi Installation
```bash
flutter pub deps
```

## Konfigurasi Platform-Specific

### Android (geolocator & mobile_scanner)
Tambahkan permissions di `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.CAMERA" />
```

### iOS (geolocator & mobile_scanner)
Tambahkan keys di `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Aplikasi membutuhkan akses lokasi untuk fitur GPS</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>Aplikasi membutuhkan akses lokasi untuk fitur GPS</string>
<key>NSCameraUsageDescription</key>
<string>Aplikasi membutuhkan akses kamera untuk scanning QR code</string>
```

## Quick Start Examples

### QR Scanner
```dart
import 'package:mobile_scanner/mobile_scanner.dart';

MobileScanner(
  onDetect: (capture) {
    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      print('Barcode found: ${barcode.rawValue}');
    }
  },
)
```

### GPS Location
```dart
import 'package:geolocator/geolocator.dart';

Position position = await Geolocator.getCurrentPosition();
print('Lat: ${position.latitude}, Lng: ${position.longitude}');
```

### API Requests
```dart
import 'package:dio/dio.dart';

final dio = Dio();
final response = await dio.get('https://api.example.com/data');
print(response.data);
```

### State Management
```dart
import 'package:provider/provider.dart';

class Counter with ChangeNotifier {
  int _count = 0;
  int get count => _count;
  
  void increment() {
    _count++;
    notifyListeners();
  }
}

// Di widget:
Provider<Counter>(create: (_) => Counter())
Consumer<Counter>(
  builder: (_, counter, __) => Text('Count: ${counter.count}'),
)
```

## Next Steps
1. Pastikan Flutter SDK terinstall dan di PATH
2. Jalankan `flutter pub get` dari root project
3. Ikuti konfigurasi platform-specific di atas
4. Gunakan contoh kode di atas untuk mulai develop fitur-fitur baru

## Troubleshooting

Jika ada error saat `flutter pub get`:
```bash
# Bersihkan cache
flutter clean
flutter pub cache clean

# Update dependencies
flutter pub upgrade

# Atau download ulang
flutter pub get
```

Untuk info lebih lanjut tentang masing-masing package, kunjungi dokumentasi resmi mereka di pub.dev.

