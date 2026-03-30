import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_service.dart';

class ScanException implements Exception {
  ScanException(this.message);

  final String message;
}

class ScanAttendanceResult {
  ScanAttendanceResult({
    required this.message,
    required this.status,
    required this.time,
  });

  final String message;
  final String status;
  final String time;

  factory ScanAttendanceResult.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        (json['data'] as Map<String, dynamic>?) ?? json;

    return ScanAttendanceResult(
      message: json['message'] as String? ?? 'Presensi berhasil',
      status:
          data['status'] as String? ??
          data['attendance_status'] as String? ??
          'hadir',
      time: data['time'] as String? ?? data['waktu'] as String? ?? '-',
    );
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'hadir':
        return 'Hadir';
      case 'terlambat':
        return 'Terlambat';
      case 'tidak_hadir':
        return 'Tidak Hadir';
      default:
        return status;
    }
  }
}

class ScanService {
  ScanService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  static const String _tokenKey = 'auth_token';
  final ApiService _apiService;

  Future<ScanAttendanceResult> submitAttendance({
    required String qrCode,
    required double latitude,
    required double longitude,
    required double accuracy,
  }) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(_tokenKey);

      if (token == null || token.isEmpty) {
        throw ScanException('Sesi login tidak ditemukan, silakan login ulang');
      }

      final dynamic response = await _apiService.post(
        '/siswa/presensi/scan',
        data: <String, dynamic>{
          'qr_data': qrCode,
          'lat': latitude,
          'lng': longitude,
          'accuracy': accuracy,
        },
        headers: <String, dynamic>{'Authorization': 'Bearer $token'},
      );

      if (response is! Map<String, dynamic>) {
        throw ScanException('Terjadi kesalahan, coba lagi');
      }

      return ScanAttendanceResult.fromJson(response);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw ScanException('Periksa koneksi internet Anda');
      }

      if (e.response?.statusCode == 401) {
        throw ScanException('Sesi login berakhir, silakan login ulang');
      }

      if (e.response?.statusCode == 409) {
        throw ScanException('Anda sudah melakukan presensi');
      }

      if (e.response?.statusCode == 410) {
        throw ScanException('QR Code sudah tidak berlaku');
      }

      if (e.response?.statusCode == 422) {
        throw ScanException('Anda berada di luar area sekolah');
      }

      if (e.response?.statusCode == 400) {
        throw ScanException('QR tidak dikenali');
      }

      throw ScanException('Terjadi kesalahan, coba lagi');
    } on ScanException {
      rethrow;
    } catch (_) {
      throw ScanException('Terjadi kesalahan, coba lagi');
    }
  }
}
