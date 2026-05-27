import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';

class ApiService {
  static const String _defaultLanBaseUrl = 'http://192.168.8.155:8000/api/v1';
  static const String _androidEmulatorBaseUrl = 'http://192.168.8.155:8000/api/v1';
  static const String _localBaseUrl = 'http://127.0.0.1:8000/api/v1';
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
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add logging interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            if (e.requestOptions.path.contains('/login')) {
              return handler.next(e);
            }
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('auth_token');
            _showSessionExpiredDialog();
          }
          return handler.next(e);
        },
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
        return _defaultLanBaseUrl;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return _localBaseUrl;
      case TargetPlatform.fuchsia:
        return _androidEmulatorBaseUrl;
    }
  }

  static String get androidEmulatorBaseUrl => _androidEmulatorBaseUrl;

  String get baseUrl => resolvedBaseUrl;

  String get platform => defaultTargetPlatform.name;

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
        headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      // ignore: avoid_print
    }

    return headers;
  }

  Future<dynamic> get(
      String path, {
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
      }) async {
    final Map<String, dynamic> headersWithToken = await _getHeadersWithToken(customHeaders: headers);
    final response = await _dio.get(
      path,
      queryParameters: queryParameters,
      options: Options(headers: headersWithToken),
    );
    return response.data;
  }

  Future<dynamic> post(
      String path, {
        dynamic data,
        Map<String, dynamic>? headers,
      }) async {
    final Map<String, dynamic> headersWithToken = await _getHeadersWithToken(customHeaders: headers);
    final response = await _dio.post(
      path,
      data: data,
      options: Options(headers: headersWithToken),
    );
    return response.data;
  }

  Future<dynamic> put(
      String path, {
        dynamic data,
        Map<String, dynamic>? headers,
      }) async {
    final Map<String, dynamic> headersWithToken = await _getHeadersWithToken(customHeaders: headers);
    final response = await _dio.put(
      path,
      data: data,
      options: Options(headers: headersWithToken),
    );
    return response.data;
  }

  Future<dynamic> delete(String path, {Map<String, dynamic>? headers}) async {
    final Map<String, dynamic> headersWithToken = await _getHeadersWithToken(customHeaders: headers);
    final response = await _dio.delete(
      path,
      options: Options(headers: headersWithToken),
    );
    return response.data;
  }

  static String normalizeQrData(String rawScannedValue) {
    final String value = rawScannedValue.trim();
    if (value.isEmpty) return value;

    String? extractTokenFromMap(Map<String, dynamic> data) {
      final dynamic candidates = [
        data['qr_token'],
        data['token'],
        data['value'],
        data['code'],
      ];

      for (final candidate in candidates) {
        if (candidate is String && candidate.trim().isNotEmpty) {
          return candidate.trim();
        }
      }

      if (data['data'] is Map) {
        final nested = data['data'];
        if (nested is Map<String, dynamic>) {
          return extractTokenFromMap(nested);
        }
      }

      return null;
    }

    String? extractFromUri(String input) {
      try {
        final Uri uri = Uri.parse(input);
        final List<String?> candidates = <String?>[
          uri.queryParameters['qr_token'],
          uri.queryParameters['token'],
          uri.queryParameters['code'],
        ];
        for (final candidate in candidates) {
          if (candidate != null && candidate.trim().isNotEmpty) {
            return candidate.trim();
          }
        }

        // Jika path terakhir memang token-nya
        if (uri.pathSegments.isNotEmpty) {
          final String lastSegment = uri.pathSegments.last.trim();
          if (lastSegment.isNotEmpty && lastSegment != '/') {
            return lastSegment;
          }
        }
      } catch (_) {
        // Bukan URI valid, lanjut fallback lain
      }
      return null;
    }

    // 1) JSON payload: {"token":"..."} atau variasi lain
    if ((value.startsWith('{') && value.endsWith('}')) ||
        (value.startsWith('[') && value.endsWith(']'))) {
      try {
        final dynamic decoded = jsonDecode(value);
        if (decoded is Map<String, dynamic>) {
          final extracted = extractTokenFromMap(decoded);
          if (extracted != null) return extracted;
        }
      } catch (_) {
        // lanjut ke parsing lain
      }
    }

    // 2) URL / deep link: https://.../scan?qr_token=ABC atau /scan/ABC
    final fromUri = extractFromUri(value);
    if (fromUri != null) return fromUri;

    // 3) QR polos
    return value;
  }
}

/// Menampilkan Dialog Sesi Berakhir dengan Animasi dan Desain Keren
void _showSessionExpiredDialog() {
  final context = navigatorKey.currentContext;
  if (context == null) return;

  showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Session Expired',
    barrierColor: Colors.black.withValues(alpha: 0.6),
    transitionDuration: const Duration(milliseconds: 600),
    pageBuilder: (context, anim1, anim2) => const SizedBox(),
    transitionBuilder: (context, anim1, anim2, child) {
      final curve = Curves.elasticOut.transform(anim1.value);
      return Transform.scale(
        scale: curve,
        child: Opacity(
          opacity: anim1.value,
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            elevation: 12,
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: Colors.white,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.security_update_warning_rounded,
                      size: 64,
                      color: Colors.red.shade600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Sesi Telah Berakhir',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A4B7F),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Waktu akses Anda telah habis demi alasan keamanan. Silakan masuk kembali ke akun Anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A4B7F), Color(0xFF2E5FA3)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1A4B7F).withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          // Pastikan dialog tertutup sebelum pindah halaman
                          Navigator.of(context, rootNavigator: true).pop();
                          // Gunakan pushNamedAndRemoveUntil ke rute login yang sudah didaftarkan
                          navigatorKey.currentState?.pushNamedAndRemoveUntil(
                            '/login',
                                (route) => false,
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: const Center(
                          child: Text(
                            'OK, Saya Mengerti',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
