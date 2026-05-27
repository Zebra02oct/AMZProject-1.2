import 'package:flutter/material.dart';

/// Model untuk data siswa (nested di dalam AppUser)
class SiswaData {
  final int id;
  final String nis;
  final int kelasId;
  final String? phone;
  final String? address;
  final String? namaKelas;

  SiswaData({
    required this.id,
    required this.nis,
    required this.kelasId,
    this.phone,
    this.address,
    this.namaKelas,
  });

  factory SiswaData.fromJson(Map<String, dynamic> json) {
    // Handle dari endpoint /profile (Laravel)
    final String nisValue = (json['nisn'] ?? json['nis'] ?? '').toString();
    
    // Parse kelas info - bisa dari nested 'kelas' object atau direct fields
    final Map<String, dynamic> kelasMap = json['kelas'] is Map 
        ? json['kelas'] as Map<String, dynamic>
        : <String, dynamic>{};
    
    final String namaKelasValue = kelasMap['nama_kelas']?.toString() ?? 
                                  json['nama_kelas']?.toString() ?? 
                                  '-';
    
    return SiswaData(
      id: json['id'] as int? ?? 0,
      nis: nisValue,
      kelasId: (kelasMap['id'] ?? json['kelas_id'] ?? 0) as int,
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
      namaKelas: namaKelasValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nis': nis,
        'kelas_id': kelasId,
        'phone': phone,
        'address': address,
        'nama_kelas': namaKelas,
      };
}

/// Model untuk user aplikasi
class AppUser {
  final int id;
  final String name;
  final String email;
  final String role;
  final SiswaData? siswaData;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.siswaData,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    SiswaData? siswaData;
    
    // Handle dari endpoint /profile yang return nested 'siswa' object
    if (json['siswa'] is Map<String, dynamic>) {
      siswaData = SiswaData.fromJson(json['siswa'] as Map<String, dynamic>);
    } 
    // Handle dari endpoint /auth/me yang return nested 'siswa_data' object
    else if (json['siswa_data'] is Map<String, dynamic>) {
      siswaData = SiswaData.fromJson(json['siswa_data'] as Map<String, dynamic>);
    }

    return AppUser(
      id: json['id'] as int? ?? 0,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      siswaData: siswaData,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'siswa_data': siswaData?.toJson(),
      };
}

/// Enum untuk status presensi
enum PresensiStatus {
  hadir('hadir'),
  terlambat('terlambat'),
  tidakHadir('tidak_hadir'),
  belumPresensi('belum_presensi'),
  unknown('');

  final String value;
  const PresensiStatus(this.value);

  static PresensiStatus fromString(String? status) {
    final normalized = (status ?? '')
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_')
        .trim();
    switch (normalized) {
      case 'hadir':
        return PresensiStatus.hadir;
      case 'terlambat':
      case 'telat':
        return PresensiStatus.terlambat;
      case 'tidak_hadir':
      case 'tdk_hadir':
      case 'absen':
        return PresensiStatus.tidakHadir;
      case 'belum_presensi':
      case 'belum_absen':
        return PresensiStatus.belumPresensi;
      default:
        return PresensiStatus.unknown;
    }
  }

  String getLabel() {
    switch (this) {
      case PresensiStatus.hadir:
        return 'Hadir';
      case PresensiStatus.terlambat:
        return 'Terlambat';
      case PresensiStatus.tidakHadir:
        return 'Tidak Hadir';
      case PresensiStatus.belumPresensi:
        return 'Belum Presensi';
      case PresensiStatus.unknown:
        return 'Tidak Diketahui';
    }
  }

  Color getColor() {
    switch (this) {
      case PresensiStatus.hadir:
        return const Color(0xFF4CAF50); // Green
      case PresensiStatus.terlambat:
        return const Color(0xFFFFC107); // Amber
      case PresensiStatus.tidakHadir:
        return const Color(0xFFF44336); // Red
      case PresensiStatus.belumPresensi:
      case PresensiStatus.unknown:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  IconData getIcon() {
    switch (this) {
      case PresensiStatus.hadir:
        return Icons.check_circle;
      case PresensiStatus.terlambat:
        return Icons.schedule;
      case PresensiStatus.tidakHadir:
        return Icons.cancel;
      case PresensiStatus.belumPresensi:
      case PresensiStatus.unknown:
        return Icons.help;
    }
  }
}

/// Enum untuk tipe sesi presensi
enum TipeSesi {
  mapel('mapel'),
  unknown('');

  final String value;
  const TipeSesi(this.value);

  static TipeSesi fromString(String? tipe) {
    switch ((tipe ?? '').toLowerCase()) {
      case 'mapel':
        return TipeSesi.mapel;
      default:
        return TipeSesi.unknown;
    }
  }

  String getLabel() {
    switch (this) {
      case TipeSesi.mapel:
        return 'Mata Pelajaran';
      case TipeSesi.unknown:
        return 'Tidak Diketahui';
    }
  }
}

/// Model untuk hasil scan presensi
class PresensiScanResult {
  final int id;
  final int siswaId;
  final int sessionId;
  final TipeSesi tipeSesi;
  final int? mapelId;
  final String tanggal;
  final String waktuScan;
  final PresensiStatus status;
  final String? message;

  PresensiScanResult({
    required this.id,
    required this.siswaId,
    required this.sessionId,
    required this.tipeSesi,
    this.mapelId,
    required this.tanggal,
    required this.waktuScan,
    required this.status,
    this.message,
  });

  factory PresensiScanResult.fromJson(Map<String, dynamic> json) {
    return PresensiScanResult(
      id: json['id'] as int? ?? 0,
      siswaId: json['siswa_id'] as int? ?? 0,
      sessionId: json['session_id'] as int? ?? 0,
      tipeSesi: TipeSesi.fromString(json['tipe_sesi'] as String?),
      mapelId: json['mapel_id'] as int?,
      tanggal: (json['tanggal'] ?? '').toString(),
      waktuScan: (json['waktu_scan'] ?? '').toString(),
      status: PresensiStatus.fromString(json['status'] as String?),
      message: json['message']?.toString(),
    );
  }
}

/// Model untuk riwayat presensi
class PresensiRecord {
  final String tanggal;
  final PresensiStatus status;
  final TipeSesi? tipeSesi;

  PresensiRecord({
    required this.tanggal,
    required this.status,
    this.tipeSesi,
  });

  factory PresensiRecord.fromJson(Map<String, dynamic> json) {
    return PresensiRecord(
      tanggal: (json['tanggal'] ?? json['date'] ?? '').toString(),
      status: PresensiStatus.fromString(json['status'] as String?),
      tipeSesi: json['tipe_sesi'] != null
          ? TipeSesi.fromString(json['tipe_sesi'] as String?)
          : null,
    );
  }
}

