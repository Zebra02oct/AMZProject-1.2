import '../../../models/app_models.dart' show PresensiStatus, TipeSesi;

/// Model detail untuk riwayat presensi dengan informasi lengkap
class PresensiHistoryItem {
  final int id;
  final String tanggal;
  final String waktuScan;
  final PresensiStatus status;
  final TipeSesi tipeSesi;
  final String? namaMapel;
  final int? mapelId;
  final String? guruNama;
  final String? kelasNama;

  PresensiHistoryItem({
    required this.id,
    required this.tanggal,
    required this.waktuScan,
    required this.status,
    required this.tipeSesi,
    this.namaMapel,
    this.mapelId,
    this.guruNama,
    this.kelasNama,
  });

  factory PresensiHistoryItem.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? asMap(dynamic value) {
      if (value is Map<String, dynamic>) return value;
      if (value is Map) {
        return value.map((key, value) => MapEntry(key.toString(), value));
      }
      return null;
    }

    final sessionObj = asMap(json['session']);
    final kelasObj = asMap(json['kelas']) ?? asMap(sessionObj?['kelas']);

    // 1. CARI DATA MAPEL (Bisa di luar atau di dalam session)
    final mapelObj = asMap(json['mapel']) ?? asMap(sessionObj?['mapel']);
    final directMapel = json['mapel'] is String ? json['mapel'].toString() : null;
    final directKelas = json['kelas'] is String ? json['kelas'].toString() : null;
    final directGuru = json['guru']?.toString();

    // Cek semua kemungkinan nama kolom di databasemu (Name, name, nama)
    final extractedNamaMapel = mapelObj?['Name']?.toString() ??
        mapelObj?['name']?.toString() ??
        mapelObj?['nama_mapel']?.toString() ??
        json['nama_mapel']?.toString();

    final extractedKelasNama = kelasObj?['nama_kelas']?.toString() ??
        kelasObj?['name']?.toString() ??
        kelasObj?['nama']?.toString() ??
        json['kelas_nama']?.toString() ??
        json['nama_kelas']?.toString() ??
        directKelas;

    // 2. CARI DATA GURU
    final guruObj = asMap(sessionObj?['guru']);
    final extractedGuruNama = guruObj?['name']?.toString() ??
        guruObj?['Name']?.toString() ??
        json['guru_nama']?.toString() ??
        directGuru;

    final inferredTipeSesi = () {
      final explicit = TipeSesi.fromString(json['tipe_sesi'] as String?);
      if (explicit != TipeSesi.unknown) return explicit;
      if ((directMapel ?? '').trim().isNotEmpty || (extractedNamaMapel ?? '').trim().isNotEmpty) {
        return TipeSesi.mapel;
      }
      return TipeSesi.mapel;
    }();

    return PresensiHistoryItem(
      id: json['id'] as int? ?? 0,
      tanggal: (json['tanggal'] ?? json['date'] ?? '').toString(),
      waktuScan: (json['waktu_scan'] ?? json['waktu'] ?? json['time'] ?? '').toString(),
      status: PresensiStatus.fromString(json['status'] as String?),
      tipeSesi: inferredTipeSesi,

      // Hasil ekstraksi dimasukkan ke sini
      namaMapel: extractedNamaMapel ?? directMapel,
      mapelId: json['mapel_id'] as int? ?? sessionObj?['mapel_id'] as int?,
      guruNama: extractedGuruNama,
      kelasNama: extractedKelasNama,
    );
  }

  /// Format tanggal untuk UI dalam format Indonesia: "2 April 2026"
  String get formattedDate {
    try {
      final date = DateTime.parse(tanggal);
      final months = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return tanggal.split('T').first; // Fallback: YYYY-MM-DD
    }
  }

  /// Format tanggal pendek: "2 Apr 2026"
  String get formattedDateShort {
    try {
      final date = DateTime.parse(tanggal);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return tanggal.split('T').first;
    }
  }

  /// Format waktu untuk UI (HH:mm)
  String get formattedTime {
    try {
      // Ambil time dari waktuScan (bisa berupa "14:38:42" atau "2026-04-02T14:38:42.000000Z")
      final timeStr = waktuScan.contains('T') ? waktuScan.split('T')[1].split('.')[0] : waktuScan;
      return timeStr.substring(0, 5); // HH:mm
    } catch (e) {
      return waktuScan.length >= 5 ? waktuScan.substring(0, 5) : '00:00';
    }
  }

  /// Format lengkap: "Senin, 1 April 2026 jam 14:38"
  String get formattedFullDateTime {
    return '$dayOfWeek, $formattedDate jam $formattedTime';
  }

  /// Get label untuk tipe sesi
  String get tipeSesiLabel => tipeSesi.getLabel();

  /// Judul yang paling sesuai untuk ditampilkan di UI
  String get displayTitle {
    if (tipeSesi == TipeSesi.mapel) {
      return (namaMapel != null && namaMapel!.isNotEmpty) ? namaMapel! : 'Mata Pelajaran';
    }
    return 'Mata Pelajaran';
  }

  /// Subtitle yang menampilkan kelas/guru/konteks sesi
  String get displaySubtitle {
    if (tipeSesi == TipeSesi.mapel) {
      if (guruNama != null && guruNama!.isNotEmpty) return 'oleh $guruNama';
      if (kelasNama != null && kelasNama!.isNotEmpty) return kelasNama!;
      return formattedDate;
    }

    return formattedDate;
  }

  bool get hasClassInfo => kelasNama != null && kelasNama!.isNotEmpty;

  /// Get hari dalam seminggu
  String get dayOfWeek {
    try {
      final date = DateTime.parse(tanggal);
      final days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
      return days[date.weekday - 1];
    } catch (e) {
      return '';
    }
  }
}

/// Model untuk response pagination dari backend
class PresensiHistoryResponse {
  final List<PresensiHistoryItem> data;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  final Map<String, int> statistics;

  PresensiHistoryResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
    required this.statistics,
  });

  factory PresensiHistoryResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final dataList = rawData is List
        ? rawData.whereType<Map>().map((item) => item.map((key, value) => MapEntry(key.toString(), value))).toList()
        : rawData is Map && rawData['data'] is List
            ? (rawData['data'] as List)
                .whereType<Map>()
                .map((item) => item.map((key, value) => MapEntry(key.toString(), value)))
                .toList()
            : <Map<String, dynamic>>[];

    final meta = (json['meta'] as Map?)?.map((key, value) => MapEntry(key.toString(), value))
        ?? <String, dynamic>{};
    final statisticsRaw = json['statistics'];
    final statistics = <String, int>{
      'hadir': 0,
      'terlambat': 0,
      'izin': 0,
      'sakit': 0,
      'alpa': 0,
    };

    if (statisticsRaw is Map) {
      for (final entry in statisticsRaw.entries) {
        final rawValue = entry.value;
        statistics[entry.key.toString()] = rawValue is num
            ? rawValue.toInt()
            : int.tryParse(rawValue.toString()) ?? 0;
      }
    }

    int asInt(dynamic value, int fallback) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? fallback;
    }

    return PresensiHistoryResponse(
      data: dataList.map((item) => PresensiHistoryItem.fromJson(item)).toList(),
      currentPage: asInt(meta['current_page'] ?? json['current_page'], 1),
      lastPage: asInt(meta['last_page'] ?? json['last_page'], 1),
      total: asInt(meta['total'] ?? json['total'], 0),
      perPage: asInt(meta['per_page'] ?? json['per_page'], 10),
      statistics: statistics,
    );
  }

  bool get hasNextPage => currentPage < lastPage;
}