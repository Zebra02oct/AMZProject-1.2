/// Configuration file untuk mengontrol feature flags aplikasi
///
/// Usage:
///   - AppConfig.enableGPS = true/false untuk mengaktifkan/nonaktifkan GPS
///   - Berguna untuk testing dan development

class AppConfig {
  /// Flag untuk mengaktifkan/menonaktifkan GPS saat presensi
  ///
  /// Default: false (GPS dinonaktifkan)
  ///
  /// Setiap fitur yang memerlukan GPS harus check flag ini
  /// sebelum meminta izin atau data lokasi
  static bool enableGPS = false;

  /// Timeout duration untuk koneksi API (dalam detik)
  ///
  /// Default: 15
  static int apiConnectionTimeout = 15;

  /// Base URL untuk API Server
  /// 
  /// Dapat di-override via CLI:
  /// flutter run --dart-define API_BASE_URL=http://192.168.x.x:8000/api/v1
  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');

  /// Reset ke default configuration (berguna untuk testing)
  static void resetToDefault() {
    enableGPS = false;
    apiConnectionTimeout = 15;
  }
}

