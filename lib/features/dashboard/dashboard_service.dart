import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../services/api_service.dart';

class DashboardException implements Exception {
  DashboardException(this.message);
  final String message;
}

typedef UserData = AppUser;

class AttendanceStatus {
  AttendanceStatus({
    required this.status,
    required this.date,
  });

  final String status;
  final String date;

  factory AttendanceStatus.fromJson(Map<String, dynamic> json) {
    return AttendanceStatus(
      status: json['status'] as String? ?? 'belum_presensi',
      date: json['tanggal'] as String? ?? json['date'] as String? ?? '',
    );
  }

  Color getStatusColor() {
    final presensiStatus = PresensiStatus.fromString(status);
    return presensiStatus.getColor();
  }

  String getStatusLabel() {
    final presensiStatus = PresensiStatus.fromString(status);
    return presensiStatus.getLabel();
  }

  IconData getStatusIcon() {
    final presensiStatus = PresensiStatus.fromString(status);
    return presensiStatus.getIcon();
  }
}

class AttendanceHistory {
  AttendanceHistory({
    required this.tanggal,
    required this.waktuScan,
    required this.status,
    required this.tipeSesi,
    this.namaMapel,
    this.kelasNama,
    this.guruNama,
  });

  final String tanggal;
  final String waktuScan;
  final String status;
  final TipeSesi tipeSesi;
  final String? namaMapel;
  final String? kelasNama;
  final String? guruNama;

  String get date => tanggal;

  String get displayTitle {
    if (tipeSesi == TipeSesi.mapel) {
      return (namaMapel != null && namaMapel!.isNotEmpty) ? namaMapel! : 'Mata Pelajaran';
    }
    return 'Mata Pelajaran';
  }

  String get displaySubtitle {
    if (tipeSesi == TipeSesi.mapel && guruNama != null && guruNama!.isNotEmpty) {
      return 'oleh $guruNama';
    }

    if (kelasNama != null && kelasNama!.isNotEmpty) {
      return kelasNama!;
    }

    return tanggal;
  }

  factory AttendanceHistory.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? asMap(dynamic value) {
      if (value is Map<String, dynamic>) return value;
      if (value is Map) {
        return value.map((dynamic key, dynamic v) => MapEntry(key.toString(), v));
      }
      return null;
    }

    // Tangani 'mapel' yang dikirim sebagai String dari Laravel
    String? parsedMapel;
    if (json['mapel'] is String) {
      parsedMapel = json['mapel'] as String;
    } else if (json['mapel'] is Map) {
      final mapelMap = json['mapel'] as Map;
      parsedMapel = mapelMap['nama_mapel']?.toString() ?? mapelMap['name']?.toString();
    }

    final kelasMap = asMap(json['kelas']);
    final guruMap = asMap(json['guru']);
    final String? parsedKelas = kelasMap?['nama_kelas']?.toString() ??
        kelasMap?['name']?.toString() ??
        kelasMap?['nama']?.toString() ??
        json['kelas_nama']?.toString() ??
        json['nama_kelas']?.toString();
    final String? parsedGuru = guruMap?['name']?.toString() ??
        guruMap?['nama']?.toString() ??
        json['guru_nama']?.toString() ??
        json['guru']?.toString();

    final TipeSesi parsedTipe = TipeSesi.fromString(json['tipe_sesi'] as String?);

    return AttendanceHistory(
      tanggal: (json['tanggal'] ?? json['date'] ?? '').toString(),
      waktuScan: (json['waktu_scan'] ?? json['waktu'] ?? json['time'] ?? '').toString(),
      status: json['status'] as String? ?? '',
      tipeSesi: parsedTipe != TipeSesi.unknown ? parsedTipe : TipeSesi.mapel,
      namaMapel: parsedMapel ?? json['nama_mapel']?.toString(),
      kelasNama: parsedKelas,
      guruNama: parsedGuru,
    );
  }

  Color getStatusColor() {
    final presensiStatus = PresensiStatus.fromString(status);
    return presensiStatus.getColor();
  }

  String getStatusLabel() {
    final presensiStatus = PresensiStatus.fromString(status);
    return presensiStatus.getLabel();
  }

  IconData getStatusIcon() {
    final presensiStatus = PresensiStatus.fromString(status);
    return presensiStatus.getIcon();
  }
}

class DashboardService {
  DashboardService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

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

  Map<String, dynamic> _extractMapPayload(dynamic response, List<String> keys) {
    final Map<String, dynamic> responseMap = _asMap(response);
    for (final String key in keys) {
      final Map<String, dynamic> payload = _asMap(responseMap[key]);
      if (payload.isNotEmpty) return payload;
    }
    return <String, dynamic>{};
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

    if (lastError != null) {
      if (lastError is Exception) {
        throw lastError;
      }
      throw DashboardException('Gagal memuat data dashboard');
    }

    throw DashboardException('Gagal memuat data dashboard');
  }

  Future<UserData> fetchUserData() async {
    try {
      // Prefer '/profile' (Laravel - has complete siswa_data)
      // Fallback to '/auth/me' then '/me'
      final dynamic response = await _getWithFallback(<String>['/profile', '/auth/me', '/me']);
      if (response is! Map<String, dynamic>) throw DashboardException('Format response tidak valid');

      // Laravel /profile returns { profile: { ... } }
      // Laravel /auth/me returns { user: { ... } }
      // Other APIs may return { data: { ... } }
      Map<String, dynamic> userData = _extractMapPayload(response, <String>['profile', 'user', 'data']);
      if (userData.isEmpty) throw DashboardException('Data user kosong');

      return UserData.fromJson(userData);
    } catch (e) {
      String message = 'Gagal mengambil data user';
      try {
        // Use dynamic access to support both Dio v4 (DioError) and v5 (DioException)
        final dynamic resp = (e as dynamic).response?.data;
        if (resp is Map && resp.containsKey('message')) {
          message = resp['message'].toString();
        }
      } catch (_) {
        // ignore: no-op — if e doesn't have response, keep default message
      }
      throw DashboardException(message);
    }
  }

  Future<AttendanceStatus> fetchTodayStatus() async {
    try {
      final dynamic response = await _apiService.get('/attendance/active');
      if (response is! Map<String, dynamic>) throw DashboardException('Format response tidak valid');

      final Map<String, dynamic> todayPayload = _extractMapPayload(response, <String>['data']);
      final Map<String, dynamic> activeSession = _asMap(response['active_session']);

      if (todayPayload.isNotEmpty) {
        return AttendanceStatus(
          status: todayPayload['status']?.toString() ?? 'belum_presensi',
          date: todayPayload['date']?.toString() ?? todayPayload['tanggal']?.toString() ?? DateTime.now().toIso8601String().split('T')[0],
        );
      }

      if (activeSession.isEmpty) {
        return AttendanceStatus(status: 'belum_presensi', date: DateTime.now().toIso8601String().split('T')[0]);
      }

      final String sessionStatus = activeSession['status']?.toString() ?? '';
      return AttendanceStatus(
        // Endpoint /attendance/active hanya info sesi, bukan bukti user sudah scan.
        status: sessionStatus == 'berjalan' ? 'belum_presensi' : (sessionStatus.isEmpty ? 'belum_presensi' : sessionStatus),
        date: activeSession['tanggal']?.toString() ?? DateTime.now().toIso8601String().split('T')[0],
      );
    } catch (e) {
      // Return belum_presensi jika error, jangan throw
      return AttendanceStatus(status: 'belum_presensi', date: DateTime.now().toIso8601String().split('T')[0]);
    }
  }

  Future<List<AttendanceHistory>> _fetchHistory({required int limit}) async {
    final dynamic response = await _apiService.get(
      '/attendance/history',
      queryParameters: <String, dynamic>{
        'page': 1,
        'per_page': limit,
      },
    );

    if (response is! Map<String, dynamic>) throw DashboardException('Format response tidak valid');

    final List<dynamic> historyList = _asList(response['data']);
    if (historyList.isEmpty) return <AttendanceHistory>[];

    return historyList
        .whereType<Map>()
        .map((dynamic item) => AttendanceHistory.fromJson(_asMap(item)))
        .toList();
  }

  Future<List<AttendanceHistory>> fetchRecentHistory() async {
    try {
      return await _fetchHistory(limit: 5);
    } on Exception catch (e) {
      // Return empty list instead of throwing (graceful degradation)
      return [];
    }
  }

  Future<AttendanceScore> fetchAttendanceScore() async {
    try {
      final dynamic response = await _apiService.get('/attendance/score');

      if (response is Map<String, dynamic>) {
        final Map<String, dynamic> payload = _extractMapPayload(response, <String>['data', 'score', 'result']);
        final Map<String, dynamic> source = payload.isNotEmpty ? payload : response;

        double parsedScore;
        final dynamic rawScore = source['score'];
        if (rawScore is num) {
          parsedScore = rawScore.toDouble();
        } else {
          parsedScore = double.tryParse(rawScore?.toString() ?? '') ?? 100.0;
        }

        Color parsedColor = _parseHexColor(source['color']?.toString()) ?? const Color(0xFFFFD700);
        final String parsedTier = source['tier']?.toString().isNotEmpty == true ? source['tier'].toString() : 'Emas';

        return AttendanceScore(
          score: parsedScore,
          tier: parsedTier,
          color: parsedColor,
        );
      }

      throw DashboardException('Format response score tidak valid');
    } catch (e) {
      return AttendanceScore(score: 100, tier: 'Emas', color: const Color(0xFFFFD700));
    }
  }

  // Fungsi Helper untuk merubah kode warna '#FFD700' dari Laravel menjadi Color() di Flutter
  Color? _parseHexColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) return null;
    String hex = hexColor.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return null;
    }
  }
}
class AttendanceScore {
  final double score;
  final String tier;
  final Color color;

  AttendanceScore({required this.score, required this.tier, required this.color});
}