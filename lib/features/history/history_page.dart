import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import './controllers/history_controller.dart';
import './models/presensi_history_model.dart';
import './services/history_service.dart';
import './widgets/filter_widgets.dart';
import './widgets/history_widgets.dart';

/// Main page untuk riwayat presensi
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<HistoryService>(
          create: (_) => HistoryService(apiService: ApiService()),
        ),
        ChangeNotifierProvider<HistoryController>(
          create: (context) => HistoryController(
            historyService: context.read<HistoryService>(),
          )
            ..loadHistory()
            ..loadStatistics(),
        ),
      ],
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500) {
      context.read<HistoryController>().loadMoreHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBFF),
      appBar: AppBar(
        title: const Text('Riwayat Presensi'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        actions: [
          Consumer<HistoryController>(
            builder: (context, controller, _) {
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.bug_report_outlined),
                    tooltip: 'Debug Riwayat',
                    onPressed: () => _showDebugDialog(context, controller),
                  ),
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    tooltip: 'Filter',
                    onPressed: () => _showFilterBottomSheet(context, controller),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<HistoryController>(
        builder: (context, controller, _) {
          return RefreshIndicator(
            onRefresh: controller.refreshHistory,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: _buildHeroHeader(controller),
                  ),
                ),
                SliverToBoxAdapter(
                  child: PresensiStatisticsCard(
                    statistics: controller.statistics,
                    isLoading: controller.isLoadingStats,
                  ),
                ),
                SliverToBoxAdapter(
                  child: ActiveFiltersBar(
                    tipeSesi: controller.filterTipeSesi,
                    dateFrom: controller.filterDateFrom,
                    dateTo: controller.filterDateTo,
                    onClearTipeSesi: () => controller.setFilterTipeSesi(null),
                    onClearDate: () => controller.setFilterDateRange(null, null),
                    onClearAll: controller.clearFilters,
                  ),
                ),
                ..._buildContentSlivers(controller),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroHeader(HistoryController controller) {
    final activeFilterText = controller.filterTipeSesi == null
        ? 'Semua sesi'
        : 'Sesi mata pelajaran';

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.primaryBlueLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppColors.elevatedShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            top: -18,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.history_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Riwayat Presensi',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Lihat rekam jejak presensi dengan tampilan yang lebih rapi, cerah, dan mudah dipantau.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildHeroChip(icon: Icons.list_alt_rounded, label: '${controller.totalItems} data'),
                    _buildHeroChip(icon: Icons.filter_alt_rounded, label: activeFilterText),
                    _buildHeroChip(
                      icon: Icons.pageview_rounded,
                      label: 'Halaman ${controller.currentPage}/${controller.lastPage}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContentSlivers(HistoryController controller) {
    if (controller.isLoading) {
      return const [
        SliverToBoxAdapter(
          child: PresensiHistoryLoadingState(),
        ),
      ];
    }

    if (controller.error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: PresensiHistoryErrorState(
            error: controller.error ?? 'Terjadi kesalahan',
            onRetry: () => controller.loadHistory(),
          ),
        ),
      ];
    }

    if (controller.items.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: PresensiHistoryEmptyState(),
        ),
      ];
    }

    final entries = controller.groupedByDate.entries.toList();
    final slivers = <Widget>[
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final entry = entries[index];
            final itemsForDate = entry.value;
            final firstItem = itemsForDate.first;

            return PresensiHistoryDateGroup(
              date: entry.key,
              dayOfWeek: firstItem.dayOfWeek,
              items: itemsForDate,
              onItemTap: (item) => _showDetailDialog(context, item),
            );
          },
          childCount: entries.length,
        ),
      ),
    ];

    if (controller.isLoadingMore) {
      slivers.add(
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    }

    slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 32)));
    return slivers;
  }

  void _showFilterBottomSheet(BuildContext context, HistoryController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => HistoryFilterBottomSheet(
        selectedTipeSesi: controller.filterTipeSesi,
        selectedDateFrom: controller.filterDateFrom,
        selectedDateTo: controller.filterDateTo,
        onApply: (tipeSesi, dateFrom, dateTo) {
          controller.setFilterDateRange(dateFrom, dateTo);
          if (tipeSesi != null) {
            controller.setFilterTipeSesi(tipeSesi);
          }
          controller.loadStatistics();
        },
        onClear: () => controller.clearFilters(),
      ),
    );
  }

  void _showDetailDialog(BuildContext context, PresensiHistoryItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Presensi'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow(label: 'Status', value: item.status.getLabel(), color: item.status.getColor()),
              const SizedBox(height: 16),
              _DetailRow(label: 'Tanggal', value: item.formattedDate),
              const SizedBox(height: 16),
              _DetailRow(label: 'Waktu', value: item.formattedTime),
              const SizedBox(height: 16),
              _DetailRow(label: 'Tipe Sesi', value: item.tipeSesiLabel),
              const SizedBox(height: 16),
              if (item.namaMapel != null && item.namaMapel!.isNotEmpty) ...[
                _DetailRow(label: 'Mata Pelajaran', value: item.namaMapel!),
                const SizedBox(height: 16),
              ],
              if (item.kelasNama != null && item.kelasNama!.isNotEmpty) ...[
                _DetailRow(label: 'Kelas', value: item.kelasNama!),
                const SizedBox(height: 16),
              ],
              if (item.guruNama != null && item.guruNama!.isNotEmpty) ...[
                _DetailRow(label: 'Guru', value: item.guruNama!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showDebugDialog(BuildContext context, HistoryController controller) {
    final filterFrom = _formatDate(controller.filterDateFrom);
    final filterTo = _formatDate(controller.filterDateTo);
    final filterRange = filterFrom == null && filterTo == null ? '-' : '${filterFrom ?? '-'} s/d ${filterTo ?? '-'}';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug Info'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow(label: 'Total Items', value: controller.totalItems.toString()),
              const SizedBox(height: 8),
              _DetailRow(label: 'Current Page', value: controller.currentPage.toString()),
              const SizedBox(height: 8),
              _DetailRow(label: 'Has More', value: controller.hasMoreData ? 'Ya' : 'Tidak'),
              const SizedBox(height: 8),
              _DetailRow(label: 'Filter', value: controller.filterTipeSesi ?? 'None'),
              const SizedBox(height: 8),
              _DetailRow(label: 'Range', value: filterRange),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color ?? AppColors.primaryBlue,
            ),
          ),
        ),
      ],
    );
  }
}
