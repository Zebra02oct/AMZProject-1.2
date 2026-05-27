import 'package:flutter/foundation.dart';
import 'dashboard_service.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({required DashboardService dashboardService})
      : _dashboardService = dashboardService;

  final DashboardService _dashboardService;

  // State
  UserData? _userData;
  AttendanceStatus? _todayStatus;
  List<AttendanceHistory> _recentHistory = <AttendanceHistory>[];
  AttendanceScore? _attendanceScore; // STATE BARU
  bool _isLoading = false;
  String? _error;

  // Getters
  UserData? get userData => _userData;
  AttendanceStatus? get todayStatus => _todayStatus;
  List<AttendanceHistory> get recentHistory => _recentHistory;
  List<AttendanceHistory> get todayHistory {
    final DateTime referenceDay = _resolveReferenceDay();
    return _recentHistory.where((AttendanceHistory item) {
      final DateTime? itemDate = _tryParseDate(item.tanggal.isNotEmpty ? item.tanggal : item.waktuScan);
      if (itemDate == null) return false;
      return _isSameDay(itemDate, referenceDay);
    }).toList();
  }

  AttendanceScore? get attendanceScore => _attendanceScore; // GETTER BARU
  bool get isLoading => _isLoading;
  String? get error => _error;

  DateTime _resolveReferenceDay() {
    final DateTime? fromTodayStatus = _tryParseDate(_todayStatus?.date ?? '');
    return fromTodayStatus ?? DateTime.now();
  }

  DateTime? _tryParseDate(String raw) {
    final String value = raw.trim();
    if (value.isEmpty) return null;

    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      try {
        _userData = await _dashboardService.fetchUserData();
      } on DashboardException catch (e) {
        _error = e.message;
      }
      notifyListeners();

      try {
        _todayStatus = await _dashboardService.fetchTodayStatus();
      } catch (e) {
        // Silent failure for today status
      }
      notifyListeners();

      try {
        _recentHistory = await _dashboardService.fetchRecentHistory();
      } catch (e) {
        _recentHistory = <AttendanceHistory>[];
      }
      notifyListeners();

      try {
        _attendanceScore = await _dashboardService.fetchAttendanceScore();
      } catch (e) {
        // Silent failure for score
      }
    } catch (e) {
      _error = 'Terjadi kesalahan yang tidak terduga';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}