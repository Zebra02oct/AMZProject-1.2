import 'package:flutter/foundation.dart';

import '../models/presensi_history_model.dart';
import '../services/history_service.dart';

class HistoryController extends ChangeNotifier {
  HistoryController({HistoryService? historyService})
      : _historyService = historyService ?? HistoryService();

  final HistoryService _historyService;

  // State variables
  List<PresensiHistoryItem> _items = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;
  int _totalItems = 0;
  bool _hasMoreData = true;

  // Filter state
  String? _filterTipeSesi; // 'mapel' atau null
  DateTime? _filterDateFrom;
  DateTime? _filterDateTo;

  // Statistics
  Map<String, int> _statistics = {};
  bool _isLoadingStats = false;

  // Getters
  List<PresensiHistoryItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get totalItems => _totalItems;
  bool get hasMoreData => _hasMoreData;
  String? get filterTipeSesi => _filterTipeSesi;
  DateTime? get filterDateFrom => _filterDateFrom;
  DateTime? get filterDateTo => _filterDateTo;
  Map<String, int> get statistics => Map.unmodifiable(_statistics);
  bool get isLoadingStats => _isLoadingStats;

  /// Fetch halaman pertama riwayat
  Future<void> loadHistory() async {
    _isLoading = true;
    _error = null;
    _items = [];
    _currentPage = 1;
    notifyListeners();

    try {
      final response = await _historyService.fetchHistory(
        page: 1,
        perPage: 15,
        dateFrom: _filterDateFrom != null 
            ? '${_filterDateFrom!.year}-${_filterDateFrom!.month.toString().padLeft(2, '0')}-${_filterDateFrom!.day.toString().padLeft(2, '0')}'
            : null,
        dateTo: _filterDateTo != null
            ? '${_filterDateTo!.year}-${_filterDateTo!.month.toString().padLeft(2, '0')}-${_filterDateTo!.day.toString().padLeft(2, '0')}'
            : null,
        tipeSesi: _filterTipeSesi,
      );

      _items = response.data;
      _currentPage = response.currentPage;
      _lastPage = response.lastPage;
      _totalItems = response.total;
      _hasMoreData = response.hasNextPage;
    } on HistoryException catch (_) {
      _error = 'Gagal mengambil riwayat presensi';
    } catch (_) {
      _error = 'Gagal mengambil riwayat presensi';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load halaman berikutnya (infinite scroll)
  Future<void> loadMoreHistory() async {
    if (_isLoadingMore || !_hasMoreData || _currentPage >= _lastPage) {
      return;
    }

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final response = await _historyService.fetchHistory(
        page: nextPage,
        perPage: 15,
        dateFrom: _filterDateFrom != null 
            ? '${_filterDateFrom!.year}-${_filterDateFrom!.month.toString().padLeft(2, '0')}-${_filterDateFrom!.day.toString().padLeft(2, '0')}'
            : null,
        dateTo: _filterDateTo != null
            ? '${_filterDateTo!.year}-${_filterDateTo!.month.toString().padLeft(2, '0')}-${_filterDateTo!.day.toString().padLeft(2, '0')}'
            : null,
        tipeSesi: _filterTipeSesi,
      );

      _items.addAll(response.data);
      _currentPage = response.currentPage;
      _lastPage = response.lastPage;
      _hasMoreData = response.hasNextPage;
    } on HistoryException catch (_) {
      _error = 'Gagal memuat data tambahan';
    } catch (_) {
      _error = 'Gagal memuat data tambahan';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Refresh riwayat (pull-to-refresh)
  Future<void> refreshHistory() async {
    await loadHistory();
  }

  /// Set filter tipe sesi dan reload
  Future<void> setFilterTipeSesi(String? tipeSesi) async {
    if (_filterTipeSesi == tipeSesi) return;
    
    _filterTipeSesi = tipeSesi;
    await loadHistory();
  }

  /// Set filter tanggal dan reload
  Future<void> setFilterDateRange(DateTime? from, DateTime? to) async {
    _filterDateFrom = from;
    _filterDateTo = to;
    await loadHistory();
  }

  /// Clear semua filter
  Future<void> clearFilters() async {
    _filterTipeSesi = null;
    _filterDateFrom = null;
    _filterDateTo = null;
    await loadHistory();
  }

  /// Load statistik presensi
  Future<void> loadStatistics() async {
    _isLoadingStats = true;
    notifyListeners();

    try {
      _statistics = await _historyService.getStatistik(
        dateFrom: _filterDateFrom != null 
            ? '${_filterDateFrom!.year}-${_filterDateFrom!.month.toString().padLeft(2, '0')}-${_filterDateFrom!.day.toString().padLeft(2, '0')}'
            : null,
        dateTo: _filterDateTo != null
            ? '${_filterDateTo!.year}-${_filterDateTo!.month.toString().padLeft(2, '0')}-${_filterDateTo!.day.toString().padLeft(2, '0')}'
            : null,
      );
    } on HistoryException catch (_) {
    } catch (_) {
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  /// Get grouped items by date
  Map<String, List<PresensiHistoryItem>> get groupedByDate {
    final grouped = <String, List<PresensiHistoryItem>>{};
    for (final item in _items) {
      final date = item.tanggal;
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(item);
    }

    // Sort by date descending
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    final sortedMap = <String, List<PresensiHistoryItem>>{};
    for (final key in sortedKeys) {
      sortedMap[key] = grouped[key]!;
    }

    return sortedMap;
  }

  /// Get items sorted by date (newest first)
  List<PresensiHistoryItem> get itemsSortedByDate {
    final sorted = [..._items];
    sorted.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return sorted;
  }
}

