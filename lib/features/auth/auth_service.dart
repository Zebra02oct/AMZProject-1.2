import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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

  Future<void> login({required String nis, required String password}) async {
    try {
      final dynamic response = await _apiService.post(
        '/login',
        data: <String, String>{
          'nis_or_email': nis,
          'password': password,
        },
      );

      if (response is! Map<String, dynamic>) {
        throw AuthException('Response format tidak sesuai');
      }

      final String? token = response['token'] as String?;
      if (token == null || token.isEmpty) {
        throw AuthException('Token tidak diterima dari server');
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      debugPrint('✅ [Auth] Token saved to SharedPreferences: $token');
    } on DioException catch (e) {

      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw AuthException('Tidak dapat terhubung ke server');
      }

      if (e.response?.statusCode == 401) {
        throw AuthException('NIS atau password salah');
      }

      if (e.response?.statusCode == 302 || e.response?.statusCode == 301) {
        throw AuthException(
            'Server redirect (${e.response?.statusCode}) - endpoint mungkin bermasalah');
      }

      if (e.response?.statusCode == 422) {
        // Ambil detail error langsung dari Laravel
        final responseData = e.response?.data;
        String errorMessage = 'Data yang dikirim tidak valid';

        if (responseData != null && responseData['message'] != null) {
          errorMessage = responseData['message']; // Menampilkan pesan asli dari Laravel
        }

        throw AuthException(errorMessage);
      }

      throw AuthException(
          'Error ${e.response?.statusCode}: ${e.response?.statusMessage ?? 'Unknown error'}');
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Terjadi kesalahan: ${e.toString()}');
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

    // Tidak ada token sama sekali
    if (token == null || token.isEmpty) return false;

    try {
      // Cek token ke backend; ApiService sudah menyisipkan bearer
      await _apiService.get('/me');
      return true;
    } on DioException catch (e) {
      // Jika token invalid/expired atau akun sudah tidak ada, hapus token lokal
      final status = e.response?.statusCode;
      if (status == 401 || status == 404) {
        await logout();
        return false;
      }

      // Untuk error lain (jaringan/timeouts), fallback ke status token lokal
      return true;
    } catch (_) {
      // Jika ada error tak terduga, tetap anggap perlu login ulang
      await logout();
      return false;
    }
  }

  Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}

