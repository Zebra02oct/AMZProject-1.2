import 'package:dio/dio.dart';
import 'api_service.dart';

class DebugInfo {
  final String apiBaseUrl;
  final bool apiReachable;
  final String? apiError;
  final Duration? apiResponseTime;
  final String? databaseStatus;
  final String? databaseError;
  final Map<String, dynamic>? apiResponse;
  final DateTime checkTime;

  DebugInfo({
    required this.apiBaseUrl,
    required this.apiReachable,
    this.apiError,
    this.apiResponseTime,
    this.databaseStatus,
    this.databaseError,
    this.apiResponse,
    required this.checkTime,
  });

  String get summary {
    return '''
API Configuration:
  Base URL: $apiBaseUrl
  Reachable: ${apiReachable ? 'YES ✓' : 'NO ✗'}
  ${apiResponseTime != null ? 'Response Time: ${apiResponseTime!.inMilliseconds}ms' : ''}
  ${apiError != null ? 'Error: $apiError' : ''}

Database Status:
  Status: ${databaseStatus ?? 'Unknown'}
  ${databaseError != null ? 'Error: $databaseError' : ''}

Last Check: $checkTime
''';
  }
}

class DebugService {
  final ApiService apiService;

  DebugService({required this.apiService});

  Future<DebugInfo> checkConnectivity() async {
    final Stopwatch stopwatch = Stopwatch()..start();
    final DateTime checkTime = DateTime.now();

    // 1. Check API base URL dan reachability
    String apiBaseUrl = apiService.resolvedBaseUrl;
    bool apiReachable = false;
    String? apiError;
    Duration? apiResponseTime;
    Map<String, dynamic>? apiResponse;
    String? databaseStatus;
    String? databaseError;

    try {
      // Cek endpoint /me (endpoint yang perlu auth untuk validasi API)
      final dynamic response = await apiService.get('/me').timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw DioException(
            requestOptions: RequestOptions(path: '/me'),
            type: DioExceptionType.connectionTimeout,
            error: 'Request timeout (10s)',
          );
        },
      );

      stopwatch.stop();
      apiResponseTime = stopwatch.elapsed;
      apiReachable = true;
      apiResponse = response as Map<String, dynamic>?;

      // 2. Check database status dari response
      if (response is Map<String, dynamic> && response.containsKey('data')) {
        databaseStatus = 'Connected ✓';
      } else {
        databaseStatus = 'Unknown (empty response)';
      }
    } on DioException catch (e) {
      stopwatch.stop();
      apiResponseTime = stopwatch.elapsed;

      // Special handling untuk 401 - berarti server reachable tapi perlu auth
      if (e.response?.statusCode == 401) {
        apiReachable = true;
        apiError =
            'Unauthorized (401) - Login required to check database status';
        databaseError = 'Requires authentication - Please login first';
      } else {
        apiReachable = false;

        switch (e.type) {
          case DioExceptionType.connectionTimeout:
            apiError = 'Connection timeout - Server unreachable or too slow';
            databaseError = 'Could not verify (API unreachable)';
          case DioExceptionType.receiveTimeout:
            apiError = 'Receive timeout - Server responded slowly';
            databaseError = 'Could not verify (API slow)';
          case DioExceptionType.badResponse:
            apiError =
                'Bad response (${e.response?.statusCode}): ${e.response?.statusMessage}';
            databaseError = 'API error - Check server logs';
          case DioExceptionType.connectionError:
            apiError =
                'Connection error - Check network/firewall: ${e.error.toString()}';
            databaseError = 'Could not verify (no network)';
          case DioExceptionType.sendTimeout:
            apiError = 'Send timeout - Request too large or network slow';
            databaseError = 'Could not verify (send timeout)';
          case DioExceptionType.unknown:
            apiError = 'Unknown error: ${e.error.toString()}';
            databaseError = 'Could not verify (unknown error)';
          case DioExceptionType.badCertificate:
            apiError = 'Bad certificate - SSL/TLS issue';
            databaseError = 'Could not verify (cert error)';
          case DioExceptionType.cancel:
            apiError = 'Request cancelled';
            databaseError = 'Could not verify (cancelled)';
        }
      }
    } catch (e) {
      stopwatch.stop();
      apiResponseTime = stopwatch.elapsed;
      apiReachable = false;
      apiError = 'Unexpected error: ${e.toString()}';
      databaseError = 'Could not verify (unexpected error)';
    }

    return DebugInfo(
      apiBaseUrl: apiBaseUrl,
      apiReachable: apiReachable,
      apiError: apiError,
      apiResponseTime: apiResponseTime,
      databaseStatus: databaseStatus,
      databaseError: databaseError,
      apiResponse: apiResponse,
      checkTime: checkTime,
    );
  }
}


