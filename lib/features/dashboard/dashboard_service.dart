import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class DashboardException implements Exception {
  DashboardException(this.message);
  final String message;
}

class UserData {
  UserData({
    required this.id,
    required this.name,
    required this.kelas,
    required this.nis,
  });

  final int id;
  final String name;
  final String kelas;
  final String nis;

  factory UserData.fromJson(Map<String, dynamic> json) {
    // Ambil nested object siswa_data yang dikirim Laravel
    final siswaData = json['siswa_data'] as Map<String, dynamic>? ?? {};
    final kelasField = json['kelas'] ?? siswaData['kelas'];
    String kelasValue;

    if (kelasField is Map<String, dynamic>) {
      kelasValue = kelasField['nama']?.toString() ?? kelasField['name']?.toString() ?? '-';
    } else if (kelasField != null) {
      kelasValue = kelasField.toString();
    } else {
      // Fallback ke kelas_id jika backend hanya kirim id
      kelasValue = siswaData['kelas_id']?.toString() ?? '-';
    }

    return UserData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Siswa',
      kelas: kelasValue,
      nis: siswaData['nis'] as String? ?? '-',
    );
  }
}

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
    switch (status.toLowerCase()) {
      case 'hadir':
        return const Color(0xFF4CAF50); // Green
      case 'terlambat':
        return const Color(0xFFFFC107); // Amber
      case 'tidak_hadir':
        return const Color(0xFFF44336); // Red
      default:
        return const Color(0xFF9E9E9E); // Grey - Belum Presensi
    }
  }

  String getStatusLabel() {
    switch (status.toLowerCase()) {
      case 'hadir':
        return 'Hadir';
      case 'terlambat':
        return 'Terlambat';
      case 'tidak_hadir':
        return 'Tidak Hadir';
      default:
        return 'Belum Presensi';
    }
  }

  IconData getStatusIcon() {
    switch (status.toLowerCase()) {
      case 'hadir':
        return Icons.check_circle;
      case 'terlambat':
        return Icons.schedule;
      case 'tidak_hadir':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }
}

class AttendanceHistory {
  AttendanceHistory({
    required this.date,
    required this.status,
  });

  final String date;
  final String status;

  factory AttendanceHistory.fromJson(Map<String, dynamic> json) {
    return AttendanceHistory(
      date: json['tanggal'] as String? ?? json['date'] as String? ?? '',
      status: json['status'] as String? ?? '',
    );
  }

  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'hadir':
        return const Color(0xFF4CAF50);
      case 'terlambat':
        return const Color(0xFFFFC107);
      case 'tidak_hadir':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  String getStatusLabel() {
    switch (status.toLowerCase()) {
      case 'hadir':
        return 'Hadir';
      case 'terlambat':
        return 'Terlambat';
      case 'tidak_hadir':
        return 'Tidak Hadir';
      default:
        return 'Belum Presensi';
    }
  }

  IconData getStatusIcon() {
    switch (status.toLowerCase()) {
      case 'hadir':
        return Icons.check_circle;
      case 'terlambat':
        return Icons.schedule;
      case 'tidak_hadir':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }
}

class DashboardService {
  DashboardService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<UserData> fetchUserData() async {
    try {
      final dynamic response = await _apiService.get('/me');
      if (response is! Map<String, dynamic>) throw DashboardException('Format response tidak valid');

      // Ambil key 'user', bukan 'data'
      final Map<String, dynamic> userData = response['user'] as Map<String, dynamic>? ?? {};
      return UserData.fromJson(userData);
    } catch (e) {
      throw DashboardException('Gagal mengambil data user');
    }
  }

  Future<AttendanceStatus> fetchTodayStatus() async {
    try {
      final dynamic response = await _apiService.get('/siswa/presensi/today');
      if (response is! Map<String, dynamic>) throw DashboardException('Format response tidak valid');

      final dynamic data = response['data'];

      // Jika null (belum absen) atau array kosong
      if (data == null || (data is List && data.isEmpty)) {
        return AttendanceStatus(status: 'belum_presensi', date: DateTime.now().toIso8601String().split('T')[0]);
      }

      // Jika data berupa List (jaga-jaga backend masih pakai ->get())
      if (data is List && data.isNotEmpty) {
        return AttendanceStatus.fromJson(data[0] as Map<String, dynamic>);
      }

      // Jika data sudah benar berupa Map (backend pakai ->first())
      return AttendanceStatus.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      throw DashboardException('Gagal mengambil status presensi: $e');
    }
  }

  Future<List<AttendanceHistory>> fetchRecentHistory() async {
    try {
      final dynamic response = await _apiService.get('/siswa/presensi/history', queryParameters: <String, dynamic>{'limit': 5});
      if (response is! Map<String, dynamic>) throw DashboardException('Format response tidak valid');

      final dynamic data = response['data'];

      // Jika tidak ada history
      if (data == null) return [];

      // Konversi dengan aman
      List<dynamic> historyList = [];
      if (data is List) {
        historyList = data;
      } else if (data is Map) {
        // Jika backend mengirim data pagination (punya key 'data' di dalamnya)
        historyList = data['data'] as List<dynamic>? ?? [];
      }

      return historyList
          .whereType<Map<String, dynamic>>()
          .map((dynamic item) => AttendanceHistory.fromJson(item))
          .toList();
    } catch (e) {
      throw DashboardException('Gagal mengambil riwayat presensi');
    }
  }
}