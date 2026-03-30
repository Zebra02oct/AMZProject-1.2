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
  bool _isLoading = false;
  String? _error;

  // Getters
  UserData? get userData => _userData;
  AttendanceStatus? get todayStatus => _todayStatus;
  List<AttendanceHistory> get recentHistory => _recentHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('📊 [Dashboard] Loading user data...');
      // Fetch user data
      _userData = await _dashboardService.fetchUserData();
      debugPrint('✅ [Dashboard] User data loaded: ${_userData?.name}');

      debugPrint('📊 [Dashboard] Loading today status...');
      // Fetch today status
      _todayStatus = await _dashboardService.fetchTodayStatus();
      debugPrint('✅ [Dashboard] Today status: ${_todayStatus?.status}');

      debugPrint('📊 [Dashboard] Loading recent history...');
      // Fetch recent history
      _recentHistory = await _dashboardService.fetchRecentHistory();
      debugPrint('✅ [Dashboard] Recent history loaded: ${_recentHistory.length} items');

      _error = null;
    } on DashboardException catch (e) {
      debugPrint('❌ [Dashboard] DashboardException: ${e.message}');
      _error = e.message;
    } catch (e) {
      debugPrint('❌ [Dashboard] Unexpected error: $e');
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

