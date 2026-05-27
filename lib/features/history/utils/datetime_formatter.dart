/// Format helper untuk date-time di Flutter
///
/// Dokumentasi API Laravel yang diharapkan untuk presensi mata pelajaran:
///
/// Response /attendance/history:
/// {
///   "data": [
///     {
///       "id": 1,
///       "tanggal": "2026-04-02",           // DATE only, no time
///       "waktu_scan": "14:38:42",          // TIME only
///       "status": "hadir|terlambat|tidak_hadir|belum_presensi",
///       "tipe_sesi": "mapel",
///       "nama_mapel": "Matematika",
///       "mapel_id": 5,
///       "guru_nama": "Budi Santoso",
///       "session_id": 77
///     }
///   ],
///   "current_page": 1,
///   "last_page": 1,
///   "total": 20
/// }
///
/// Format tanggal yang digunakan:
/// - Input: ISO 8601 string atau terpisah (date + time)
/// - Output: Formatted string readable untuk user (Indonesia)
library;

class DateTimeFormatter {
  /// Format date ke "2 April 2026" (Full month name)
  static String formatDateFull(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return _formatDateToString(date, fullMonthName: true);
    } catch (e) {
      return dateStr;
    }
  }

  /// Format date ke "2 Apr 2026" (Short month name)
  static String formatDateShort(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return _formatDateToString(date, fullMonthName: false);
    } catch (e) {
      return dateStr;
    }
  }

  /// Format time ke "14:38"
  static String formatTime(String timeStr) {
    try {
      // Handle berbagai format: "14:38:42", "14:38", "2026-04-02T14:38:42"
      String cleanTime = timeStr.contains('T') 
          ? timeStr.split('T')[1].split('.')[0]  // Extract time from ISO
          : timeStr.split('.')[0];                // Remove milliseconds
      
      return cleanTime.substring(0, 5); // HH:mm
    } catch (e) {
      return timeStr.length >= 5 ? timeStr.substring(0, 5) : '00:00';
    }
  }

  /// Format datetime lengkap ke "Senin, 2 April 2026 jam 14:38"
  static String formatFullDateTime(String dateStr, String timeStr) {
    try {
      final date = DateTime.parse(dateStr);
      final dayName = _getDayName(date.weekday);
      final dateFormatted = _formatDateToString(date, fullMonthName: true);
      final timeFormatted = formatTime(timeStr);
      
      return '$dayName, $dateFormatted jam $timeFormatted';
    } catch (e) {
      return '$dateStr $timeStr';
    }
  }

  /// Get hari dalam Indonesia
  static String getDayName(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return _getDayName(date.weekday);
    } catch (e) {
      return '';
    }
  }

  // ========== PRIVATE HELPERS ==========

  static String _formatDateToString(DateTime date, {required bool fullMonthName}) {
    final months = fullMonthName
        ? ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember']
        : ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String _getDayName(int weekday) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return days[weekday - 1];
  }
}

