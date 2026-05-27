import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';

/// Bottom sheet untuk filter riwayat dengan opsi sesi mata pelajaran dan tanggal
class HistoryFilterBottomSheet extends StatefulWidget {
  const HistoryFilterBottomSheet({
    super.key,
    required this.selectedTipeSesi,
    required this.selectedDateFrom,
    required this.selectedDateTo,
    required this.onApply,
    required this.onClear,
  });

  final String? selectedTipeSesi;
  final DateTime? selectedDateFrom;
  final DateTime? selectedDateTo;
  final void Function(String?, DateTime?, DateTime?) onApply;
  final VoidCallback onClear;

  @override
  State<HistoryFilterBottomSheet> createState() => _HistoryFilterBottomSheetState();
}

class _HistoryFilterBottomSheetState extends State<HistoryFilterBottomSheet> {
  late String? _tipeSesi;
  late DateTime? _dateFrom;
  late DateTime? _dateTo;

  @override
  void initState() {
    super.initState();
    _tipeSesi = widget.selectedTipeSesi;
    _dateFrom = widget.selectedDateFrom;
    _dateTo = widget.selectedDateTo;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filter Riwayat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filter Tipe Sesi
              Text(
                'Tipe Sesi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Semua'),
                    selected: _tipeSesi == null,
                    onSelected: (selected) {
                      setState(() {
                        _tipeSesi = selected ? null : _tipeSesi;
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('Mata Pelajaran'),
                    selected: _tipeSesi == 'mapel',
                    onSelected: (selected) {
                      setState(() {
                        _tipeSesi = selected ? 'mapel' : null;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Filter Tanggal
              Text(
                'Rentang Tanggal',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),

              // Dari tanggal & Sampai tanggal
              Row(
                children: [
                  Expanded(
                    child: _DatePickerField(
                      label: 'Dari',
                      selectedDate: _dateFrom,
                      onDateSelected: (date) {
                        setState(() => _dateFrom = date);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DatePickerField(
                      label: 'Sampai',
                      selectedDate: _dateTo,
                      onDateSelected: (date) {
                        setState(() => _dateTo = date);
                      },
                      firstDate: _dateFrom,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.onClear();
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryBlue,
                        side: const BorderSide(color: AppColors.primaryBlue),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Hapus Filter'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onApply(_tipeSesi, _dateFrom, _dateTo);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlueLight,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Terapkan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Date picker field widget
class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.selectedDate,
    required this.onDateSelected,
    this.firstDate,
  });

  final String label;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final DateTime? firstDate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: firstDate ?? DateTime(2020),
              lastDate: DateTime.now(),
            );
            if (picked != null) {
              onDateSelected(picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate != null
                      ? _formatDate(selectedDate!)
                      : 'Pilih tanggal',
                  style: TextStyle(
                    color: selectedDate != null
                        ? Colors.black
                        : Colors.grey[500],
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Colors.grey[500],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

/// Card untuk menampilkan statistik presensi dengan gradient design
class PresensiStatisticsCard extends StatelessWidget {
  const PresensiStatisticsCard({
    super.key,
    required this.statistics,
    this.isLoading = false,
  });

  final Map<String, int> statistics;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading || statistics.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE6EEF8)),
        ),
        child: const SizedBox(
          height: 80,
          child: Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final hadir = statistics['hadir'] ?? 0;
    final terlambat = statistics['terlambat'] ?? 0;
    final tidakHadir = statistics['tidak_hadir'] ?? 0;
    final belumPresensi = statistics['belum_presensi'] ?? 0;
    final total = statistics['total'] ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.primaryBlueLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Statistik Presensi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Total: $total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final ratio = constraints.maxWidth < 340 ? 2.2 : 1.9;

              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: ratio,
                children: [
                  _StatisticItem(
                    label: 'Hadir',
                    value: hadir,
                    color: const Color(0xFFB9F6CA),
                    icon: Icons.check_circle,
                  ),
                  _StatisticItem(
                    label: 'Terlambat',
                    value: terlambat,
                    color: const Color(0xFFFFE082),
                    icon: Icons.schedule,
                  ),
                  _StatisticItem(
                    label: 'Tidak Hadir',
                    value: tidakHadir,
                    color: const Color(0xFFFFAB91),
                    icon: Icons.cancel,
                  ),
                  _StatisticItem(
                    label: 'Belum Presensi',
                    value: belumPresensi,
                    color: const Color(0xFFE0E0E0),
                    icon: Icons.help,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Item statistik individual
class _StatisticItem extends StatelessWidget {
  const _StatisticItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      // FIX: Padding vertikal dikurangi sedikit dari 8 ke 6 agar lebih lega
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Filter chip bar dengan active filters display
class ActiveFiltersBar extends StatelessWidget {
  const ActiveFiltersBar({
    super.key,
    required this.tipeSesi,
    required this.dateFrom,
    required this.dateTo,
    required this.onClearTipeSesi,
    required this.onClearDate,
    required this.onClearAll,
  });

  final String? tipeSesi;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final VoidCallback onClearTipeSesi;
  final VoidCallback onClearDate;
  final VoidCallback onClearAll;

  static String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final hasFilters = tipeSesi != null || dateFrom != null || dateTo != null;

    if (!hasFilters) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter Aktif',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (tipeSesi != null)
                InputChip(
                    label: const Text('Mata Pelajaran'),
                  onDeleted: onClearTipeSesi,
                  backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                  labelStyle: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 11,
                  ),
                  deleteIcon: const Icon(Icons.close, size: 14),
                  visualDensity: VisualDensity.compact,
                ),
              if (dateFrom != null || dateTo != null)
                InputChip(
                  label: Text(
                    dateFrom != null && dateTo != null
                        ? '${_formatDate(dateFrom!)} - ${_formatDate(dateTo!)}'
                        : dateFrom != null
                        ? 'Dari ${_formatDate(dateFrom!)}'
                        : 'Sampai ${_formatDate(dateTo!)}',
                  ),
                  onDeleted: onClearDate,
                  backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                  labelStyle: const TextStyle(
                    color: AppColors.primaryBlue,
                    fontSize: 11,
                  ),
                  deleteIcon: const Icon(Icons.close, size: 14),
                  visualDensity: VisualDensity.compact,
                ),
              ActionChip(
                onPressed: onClearAll,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.clear, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Hapus Semua',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                backgroundColor: Colors.transparent,
                side: BorderSide(color: Colors.grey[300]!),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}