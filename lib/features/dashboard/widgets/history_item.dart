import 'package:flutter/material.dart';
import '../../../../core/app_colors.dart';
import '../../history/utils/datetime_formatter.dart';

class HistoryItem extends StatelessWidget {
  const HistoryItem({Key? key, required this.item, this.animationDelay = Duration.zero}) : super(key: key);

  final dynamic item;
  final Duration animationDelay;

  @override
  Widget build(BuildContext context) {
    try {
      final statusColor = item.getStatusColor() ?? AppColors.textSecondary;
      final statusLabel = item.getStatusLabel() ?? 'Unknown';
      final statusIcon = item.getStatusIcon() ?? Icons.help_outline_rounded;

      String formattedDate = '-';
      String formattedTime = '-';
      if (item.tanggal != null && item.tanggal.toString().isNotEmpty) {
        try {
          formattedDate = DateTimeFormatter.formatDateShort(item.tanggal);
        } catch (_) {
          formattedDate = item.tanggal.toString();
        }
      }
      if (item.waktuScan != null && item.waktuScan.toString().isNotEmpty) {
        try {
          formattedTime = DateTimeFormatter.formatTime(item.waktuScan);
        } catch (_) {
          formattedTime = item.waktuScan.toString();
        }
      }

      final displayTitle = item.displayTitle?.toString() ?? '';
      final displaySubtitle = item.displaySubtitle?.toString() ?? '';

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.cardShadow,
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          children: [
            // Status Icon with Soft Background
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(statusIcon, color: statusColor, size: 24),
            ),
            const SizedBox(width: 16),
            // Info Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayTitle.isNotEmpty ? displayTitle : 'Mata Pelajaran',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (displaySubtitle.isNotEmpty) ...[
                    Text(
                      displaySubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 12, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(
                        '$formattedTime • $formattedDate',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
}
