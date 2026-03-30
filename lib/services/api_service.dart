// lib/services/api_service.dart
// API service wrapper menggunakan Dio

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // IP laptop aktif di network saat ini (update jika IP berubah).
  static const String _defaultLanBaseUrl = 'http://10.239.112.131:8000/api';
  static const String _androidEmulatorBaseUrl = 'http://10.0.2.2:8000/api';
  static const String _localBaseUrl = 'http://127.0.0.1:8000/api';
  static const bool _useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: false,
  );
  static const String _apiBaseUrlFromDefine = String.fromEnvironment(
    'API_BASE_URL',
  );

  late final Dio _dio;
  late final String resolvedBaseUrl;

  ApiService({String? baseUrl}) {
    resolvedBaseUrl = baseUrl ?? _resolveAutoBaseUrl();

    _dio = Dio(
      BaseOptions(
        baseUrl: resolvedBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add logging interceptor
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );
  }

  String _resolveAutoBaseUrl() {
    if (_apiBaseUrlFromDefine.isNotEmpty) {
      return _apiBaseUrlFromDefine;
    }

    if (kIsWeb) {
      return _localBaseUrl;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // For physical device: gunakan IP laptop di network (contoh: 10.73.107.131)
        return _defaultLanBaseUrl;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return _localBaseUrl;
      case TargetPlatform.fuchsia:
        return _defaultLanBaseUrl;
    }
  }

  static String get androidEmulatorBaseUrl => _androidEmulatorBaseUrl;

  String get baseUrl => resolvedBaseUrl;

  String get platform {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android (Physical Device)';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.macOS:
        return 'macOS';
      case TargetPlatform.windows:
        return 'Windows';
      case TargetPlatform.linux:
        return 'Linux';
      case TargetPlatform.fuchsia:
        return 'Fuchsia';
    }
  }

  bool get hasToken {
    // This will be checked asynchronously in the page
    return true; // dummy value, actual check is async
  }

  Future<bool> checkToken() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> _getHeadersWithToken({
    Map<String, dynamic>? customHeaders,
  }) async {
    final Map<String, dynamic> headers = <String, dynamic>{
      ...?customHeaders,
    };

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');
      if (token != null && token.isNotEmpty) {
        debugPrint('🔐 [ApiService] Injecting token: $token');
        headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      debugPrint('🔴 [ApiService] Error getting token: $e');
    }

    return headers;
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    if (_useMockApi) {
      return _mockRequest(
        method: 'GET',
        path: path,
        queryParameters: queryParameters,
      );
    }

    try {
      final Map<String, dynamic> headersWithToken = await _getHeadersWithToken(customHeaders: headers);
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: Options(headers: headersWithToken),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
  }) async {
    if (_useMockApi) {
      return _mockRequest(method: 'POST', path: path, data: data);
    }

    try {
      final Map<String, dynamic> headersWithToken = await _getHeadersWithToken(customHeaders: headers);
      final response = await _dio.post(
        path,
        data: data,
        options: Options(headers: headersWithToken),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
  }) async {
    if (_useMockApi) {
      return _mockRequest(method: 'PUT', path: path, data: data);
    }

    try {
      final Map<String, dynamic> headersWithToken = await _getHeadersWithToken(customHeaders: headers);
      final response = await _dio.put(
        path,
        data: data,
        options: Options(headers: headersWithToken),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> delete(String path, {Map<String, dynamic>? headers}) async {
    if (_useMockApi) {
      return _mockRequest(method: 'DELETE', path: path);
    }

    try {
      final Map<String, dynamic> headersWithToken = await _getHeadersWithToken(customHeaders: headers);
      final response = await _dio.delete(
        path,
        options: Options(headers: headersWithToken),
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> _mockRequest({
    required String method,
    required String path,
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    // Simulate network latency so loading states are still testable.
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final String today = DateTime.now().toIso8601String().split('T').first;
    final String nowTime = DateTime.now()
        .toIso8601String()
        .split('T')
        .last
        .split('.')
        .first;

    if (method == 'POST' && path == '/login') {
      final Map<String, dynamic> payload =
          (data as Map<String, dynamic>?) ?? <String, dynamic>{};
      final String nis = (payload['nis'] ?? '').toString().trim();
      final String password = (payload['password'] ?? '').toString();

      if (nis.isEmpty || password.length < 6) {
        throw DioException(
          requestOptions: RequestOptions(path: path),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: path),
            statusCode: 401,
            data: <String, dynamic>{'message': 'Unauthorized'},
          ),
        );
      }

      return <String, dynamic>{
        'token': 'mock-token-123',
        'user': <String, dynamic>{
          'id': 1,
          'name': 'Ilan',
          'role': 'siswa',
          'nis': nis,
          'kelas': '10A',
        },
      };
    }

    if (method == 'GET' && path == '/me') {
      return <String, dynamic>{
        'data': <String, dynamic>{
          'id': 1,
          'name': 'Ilan',
          'kelas': '10A',
          'nis': '12345',
        },
      };
    }

    if (method == 'GET' && path == '/attendance/today') {
      return <String, dynamic>{
        'data': <String, dynamic>{'status': 'belum_presensi', 'date': today},
      };
    }

    if (method == 'GET' && path == '/attendance/history') {
      final int limit = (queryParameters?['limit'] as int?) ?? 5;
      final List<Map<String, dynamic>> history = <Map<String, dynamic>>[
        <String, dynamic>{'date': '2026-03-24', 'status': 'hadir'},
        <String, dynamic>{'date': '2026-03-23', 'status': 'terlambat'},
        <String, dynamic>{'date': '2026-03-22', 'status': 'hadir'},
      ];

      return <String, dynamic>{'data': history.take(limit).toList()};
    }

    if (method == 'POST' &&
        (path == '/presensi/scan' || path == '/siswa/presensi/scan')) {
      return <String, dynamic>{
        'message': 'Presensi berhasil',
        'data': <String, dynamic>{
          'status': 'hadir',
          'attendance_status': 'Hadir',
          'time': nowTime,
        },
      };
    }

    if (method == 'POST' && path == '/logout') {
      return <String, dynamic>{'message': 'Logout berhasil'};
    }

    throw DioException(
      requestOptions: RequestOptions(path: path),
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 404,
        data: <String, dynamic>{
          'message': 'Mock endpoint not found: $method $path',
        },
      ),
    );
  }
}


