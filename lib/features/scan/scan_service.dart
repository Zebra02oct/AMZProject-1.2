import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/app_models.dart';
import '../../services/api_service.dart';

class ScanException implements Exception {
  ScanException(this.message);
  final String message;
}

class ScanAttendanceResult {
  final PresensiScanResult result;

  ScanAttendanceResult({
    required this.message,
    required this.status,
    required this.time,
  })  : result = PresensiScanResult(
    id: 0,
    siswaId: 0,
    sessionId: 0,
    tipeSesi: TipeSesi.unknown,
    tanggal: '',
    waktuScan: time,
    status: PresensiStatus.fromString(status),
    message: message,
  );

  final String message;
  final String status;
  final String time;

  factory ScanAttendanceResult.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data = (json['data'] as Map<String, dynamic>?) ?? json;
    return ScanAttendanceResult(
      message: json['message'] as String? ?? 'Presensi berhasil',
      status: data['status']?.toString() ?? 'hadir',
      time: data['waktu_scan']?.toString() ?? DateTime.now().toIso8601String().split('T').last.split('.').first,
    );
  }

  String get statusLabel => PresensiStatus.fromString(status).getLabel();
}

class ScanService {
  ScanService({
    ApiService? apiService,
    bool? disableGPS,
  })  : _apiService = apiService ?? ApiService(),
        _disableGPS = disableGPS ?? true;

  static const String _tokenKey = 'auth_token';
  final ApiService _apiService;
  final bool _disableGPS;

  Future<ScanAttendanceResult> submitAttendance({
    required String qrCode,
    double? latitude,
    double? longitude,
    double? accuracy,
  }) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(_tokenKey);

      if (token == null || token.isEmpty) {
        throw ScanException('Sesi login tidak ditemukan, silakan login ulang');
      }

      final normalizedQrData = ApiService.normalizeQrData(qrCode);
      final Map<String, dynamic> requestData = {'qr_token': normalizedQrData};

      if (!_disableGPS && latitude != null && longitude != null) {
        requestData['lat'] = latitude;
        requestData['lng'] = longitude;
        if (accuracy != null) requestData['accuracy'] = accuracy;
      }

      final response = await _apiService.post(
        '/attendance/scan',
        data: requestData,
      );


      if (response is! Map<String, dynamic>) {
        throw ScanException('Format respons dari server tidak sesuai.');
      }

      return ScanAttendanceResult.fromJson(response);

    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw ScanException('Koneksi timeout. Pastikan server Laravel aktif.');
      }

      final responseData = e.response?.data;
      String? laravelMessage;

      if (responseData is Map<String, dynamic> && responseData.containsKey('message')) {
        laravelMessage = responseData['message'].toString();
      }

      if (e.response?.statusCode == 401) throw ScanException(laravelMessage ?? 'Sesi login berakhir, silakan login ulang.');
      if (e.response?.statusCode == 409) throw ScanException(laravelMessage ?? 'Anda sudah absen pada sesi ini.');
      if (e.response?.statusCode == 403) throw ScanException(laravelMessage ?? 'Akses ditolak.');
      if (e.response?.statusCode == 400) throw ScanException(laravelMessage ?? 'QR Code tidak valid atau sesi sudah ditutup.');
      if (e.response?.statusCode == 422) throw ScanException(laravelMessage ?? 'Data scan tidak valid. Pastikan format QR benar.');

      // Deteksi cepat jika ternyata rute Laravelnya belum didaftarkan
      if (e.response?.statusCode == 404) throw ScanException('Error 404: Rute /attendance/scan tidak ditemukan di Laravel.');

      // Deteksi jika terjadi error pada database / kodingan Laravel
      if (e.response?.statusCode == 500) throw ScanException('Error 500: Terjadi masalah di server Laravel. Cek log Laravel!');

      throw ScanException(laravelMessage ?? 'Terjadi kesalahan sistem, coba lagi.');
    } on ScanException {
      rethrow;
    } catch (e) {
      throw ScanException('Terjadi kesalahan yang tidak diketahui: $e');
    }
  }
}