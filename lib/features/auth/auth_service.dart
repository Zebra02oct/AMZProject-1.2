import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_service.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}

class AuthService {
  AuthService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  static const String _tokenKey = 'auth_token';
  final ApiService _apiService;

  /// Cek apakah identifier adalah email format yang valid
  bool _isValidEmail(String input) {
    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(input);
  }

  /// Cek apakah identifier adalah NISN (numeric, length 10)
  bool _isValidNisn(String input) {
    final RegExp nisnRegex = RegExp(r'^\d{10}$');
    return nisnRegex.hasMatch(input);
  }

  Future<void> login({required String identifier, required String password}) async {
    try {
      // Deteksi apakah identifier adalah email atau NISN
      final bool isEmail = _isValidEmail(identifier);
      final bool isNisn = _isValidNisn(identifier);
      
      // Kirim email ke field email (backend membutuhkannya)
      // Jika input adalah NISN, gunakan placeholder email atau kirim nisn juga
      final Map<String, String> payload = {
        'email': isEmail ? identifier : '$identifier@school.local',
        if (isNisn) 'nisn': identifier,
        'password': password,
        'device_name': 'flutter-client',
      };

      dynamic response;
      try {
        response = await _apiService.post('/auth/login', data: payload);
      } catch (e) {
        // Jika endpoint /auth/login tidak tersedia (404), coba /login
        if (e is DioException && e.response?.statusCode == 404) {
          response = await _apiService.post('/login', data: payload);
        } else {
          rethrow;
        }
      }

      if (response is! Map<String, dynamic>) {
        throw AuthException('Response format tidak sesuai dari server.');
      }
      final String? token = response['token'] as String?;

      if (token == null || token.isEmpty) {
        throw AuthException('Token tidak diterima dari server.');
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);

    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw AuthException('Periksa koneksi internet Anda. Pastikan HP dan Laptop 1 WiFi, dan Laravel di-run dengan --host=0.0.0.0');
      }

      // 401: Password / NIS Salah
      if (e.response?.statusCode == 401) {
        throw AuthException('NISN/email atau password yang Anda masukkan salah!');
      }

      // 422: Validasi Laravel gagal
      if (e.response?.statusCode == 422) {
        final Map<String, dynamic>? errorData = e.response?.data;
        final String errMsg = errorData?['message'] ?? 'Format NISN/email atau password tidak valid.';
        throw AuthException(errMsg);
      }

      throw AuthException(e.response?.data?['message'] ?? 'Gagal menghubungi server.');
    } catch (e) {
      throw AuthException('Terjadi kesalahan sistem: ${e.toString()}');
    }
  }

  Future<bool> hasToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<bool> hasValidSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString(_tokenKey);

    if (token == null || token.isEmpty) return false;

    try {
      // Try both common endpoints used by different backends
      try {
        await _apiService.get('/auth/me');
      } catch (e) {
        // If /auth/me fails try /me
        await _apiService.get('/me');
      }
      return true;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 404) {
        await logout();
        return false;
      }
      return true;
    } catch (_) {
      await logout();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(_tokenKey);

      if (token != null && token.isNotEmpty) {
        // Try /auth/logout first (Laravel common), fallback to /logout
        try {
          await _apiService.post('/auth/logout', data: {});
        } catch (e) {
          if (e is DioException && e.response?.statusCode == 404) {
            await _apiService.post('/logout', data: {});
          } else {
            rethrow;
          }
        }
      }
    } catch (e) {
    } finally {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    }
  }
}