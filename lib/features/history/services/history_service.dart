import 'package:dio/dio.dart';

import '../../../services/api_service.dart';
import '../../../models/app_models.dart' show PresensiStatus;
import '../models/presensi_history_model.dart';

/// DOKUMENTASI API CONTRACT
/// =====================================================================
/// 
/// Endpoint: GET /attendance/history
/// Query Parameters:
///   - page: int (default: 1)
///   - per_page: int (default: 15)
///   - date_from: string (optional, format: YYYY-MM-DD)
///   - date_to: string (optional, format: YYYY-MM-DD)
///   - tipe_sesi: string (optional, values: 'mapel')
/// 
/// Response yang DIHARAPKAN dari Laravel:
/// {
///   "data": [
///     {
///       "id": 1,
///       "tanggal": "2026-04-02",              // DATE ONLY (YYYY-MM-DD)
///       "waktu_scan": "14:38:42",            // TIME ONLY (HH:mm:ss)
///       "status": "hadir",                   // Value: hadir|terlambat|tidak_hadir|belum_presensi
///       "tipe_sesi": "mapel",                // Value: mapel
///       
///       "nama_mapel": "Matematika",
///       "mapel_id": 5,
///       "guru_nama": "Budi Santoso",
///       
///       "session_id": 77
///     },
///     {
///       "id": 2,
///       "tanggal": "2026-04-02",
///       "waktu_scan": "10:30:15",
///       "status": "hadir",
///       "tipe_sesi": "mapel",
///       
///       "nama_mapel": "Matematika",          // PENTING: nama mapel untuk tipe_sesi=mapel
///       "mapel_id": 5,                       // PENTING: id mapel untuk tipe_sesi=mapel
///       "guru_nama": "Budi Santoso",         // PENTING: nama guru untuk tipe_sesi=mapel
///       
///       "session_id": 78
///     }
///   ],
///   "meta": {
///     "current_page": 1,
///     "last_page": 5,
///     "total": 100,
///     "per_page": 20
///   },
///   "statistics": {
///     "hadir": 20,
///     "terlambat": 3,
///     "izin": 1,
///     "sakit": 0,
///     "alpa": 2
///   }
/// }
/// 
/// Field yang WAJIB ada:
/// - tanggal: DATE format (YYYY-MM-DD), bukan timestamp
/// - waktu_scan: TIME format (HH:mm:ss), bukan ISO datetime
/// - status: string dari enum
/// - tipe_sesi: "mapel"
/// 
/// Conditional fields (tergantung tipe_sesi):
/// - nama_mapel, mapel_id, guru_nama harus TERISI untuk sesi mapel
/// 
/// =====================================================================

class HistoryException implements Exception {
  HistoryException(this.message);
  final String message;
}

class HistoryService {
  HistoryService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((dynamic key, dynamic v) => MapEntry(key.toString(), v));
    }
    return <String, dynamic>{};
  }

  List<dynamic> _asList(dynamic value) {
    if (value is List) return value;
    return <dynamic>[];
  }

  Future<dynamic> _getWithFallback(
    List<String> paths, {
    Map<String, dynamic>? queryParameters,
  }) async {
    Object? lastError;

    for (final String path in paths) {
      try {
        return await _apiService.get(path, queryParameters: queryParameters);
      } catch (e) {
        lastError = e;
      }
    }

    if (lastError is Exception) throw lastError;
    throw HistoryException('Gagal mengambil riwayat presensi');
  }

  Future<PresensiHistoryResponse> fetchHistory({
    int page = 1,
    int perPage = 15,
    String? dateFrom,
    String? dateTo,
    String? tipeSesi,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'per_page': perPage,
      };

      if (dateFrom != null && dateFrom.isNotEmpty) queryParams['date_from'] = dateFrom;
      if (dateTo != null && dateTo.isNotEmpty) queryParams['date_to'] = dateTo;
      if (tipeSesi != null && tipeSesi.isNotEmpty) queryParams['tipe_sesi'] = tipeSesi;

      final dynamic response = await _apiService.get(
        '/attendance/history',
        queryParameters: queryParams,
      );

      final Map<String, dynamic> responseMap = _asMap(response);
      if (responseMap.isEmpty) {
        throw HistoryException('Format response tidak sesuai');
      }

      // ==========================================
      // EXTRACTION DATA PAGINATION (BULLETPROOF)
      // ==========================================
      final dynamic rawData = responseMap['data'];
      List<dynamic> historyList = [];

      if (rawData != null) {
        if (rawData is List) {
          historyList = rawData;
        } else if (rawData is Map) {
          final List<dynamic> nestedList = _asList(rawData['data']);
          if (nestedList.isNotEmpty) {
            historyList = nestedList;
          } else {
            final Map<String, dynamic> nestedData = _asMap(rawData['data']);
            if (nestedData.isNotEmpty) {
              historyList = nestedData.values.toList();
            }
          }
        }
      }

      // Membangun ulang Map bersih agar tidak error saat di model
      final Map<String, dynamic> safeResponse = Map<String, dynamic>.from(responseMap);
      safeResponse['data'] = historyList;
      if (responseMap['meta'] != null) {
        safeResponse['meta'] = responseMap['meta'];
      }
      if (responseMap['statistics'] != null) {
        safeResponse['statistics'] = responseMap['statistics'];
      }

      return PresensiHistoryResponse.fromJson(safeResponse);

    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw HistoryException('Tidak dapat terhubung ke server');
      }
      if (e.response?.statusCode == 401) throw HistoryException('Sesi Anda berakhir, silakan login kembali');
      if (e.response?.statusCode == 403) throw HistoryException('Anda tidak memiliki akses ke fitur ini');
      if (e.response?.statusCode == 404) throw HistoryException('Data riwayat tidak ditemukan');
      throw HistoryException('Error ${e.response?.statusCode}: ${e.response?.statusMessage ?? 'Unknown error'}');
    } catch (e) {
      throw HistoryException('Gagal mengambil riwayat presensi');
    }
  }

  Future<List<PresensiHistoryItem>> fetchHistoryInfinite({
    required int page,
    int perPage = 15,
    String? dateFrom,
    String? dateTo,
    String? tipeSesi,
  }) async {
    final response = await fetchHistory(
      page: page,
      perPage: perPage,
      dateFrom: dateFrom,
      dateTo: dateTo,
      tipeSesi: tipeSesi,
    );
    return response.data;
  }

  Future<Map<String, List<PresensiHistoryItem>>> fetchHistoryGroupedByDate({
    String? dateFrom,
    String? dateTo,
    String? tipeSesi,
  }) async {
    final response = await fetchHistory(
      page: 1,
      perPage: 100,
      dateFrom: dateFrom,
      dateTo: dateTo,
      tipeSesi: tipeSesi,
    );

    final grouped = <String, List<PresensiHistoryItem>>{};
    for (final item in response.data) {
      final date = item.tanggal;
      if (!grouped.containsKey(date)) grouped[date] = [];
      grouped[date]!.add(item);
    }

    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    final sortedMap = <String, List<PresensiHistoryItem>>{};
    for (final key in sortedKeys) {
      sortedMap[key] = grouped[key]!;
    }

    return sortedMap;
  }

  Future<Map<String, int>> getStatistik({
    String? dateFrom,
    String? dateTo,
  }) async {
    try {
      final response = await fetchHistory(
        page: 1,
        perPage: 1000,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );

      final stats = {
        'hadir': 0,
        'terlambat': 0,
        'izin': 0,
        'sakit': 0,
        'alpa': 0,
        'total': response.data.length,
      };

      for (final item in response.data) {
        switch (item.status) {
          case PresensiStatus.hadir: stats['hadir'] = (stats['hadir'] ?? 0) + 1; break;
          case PresensiStatus.terlambat: stats['terlambat'] = (stats['terlambat'] ?? 0) + 1; break;
          case PresensiStatus.tidakHadir: stats['alpa'] = (stats['alpa'] ?? 0) + 1; break;
          case PresensiStatus.belumPresensi: break;
          default: break;
        }
      }
      return stats;
    } catch (e) {
      return {};
    }
  }
}