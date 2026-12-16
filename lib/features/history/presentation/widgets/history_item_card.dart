import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/progression_history_item.dart';

class HistoryItemCard extends StatelessWidget {
  final ProgressionHistoryItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const HistoryItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  String _formatTimeAgo(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    final hourNum = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final period = dt.hour >= 12 ? 'م' : 'ص';
    final minuteStr = dt.minute.toString().padLeft(2, '0');
    final timeFormatted = '$hourNum:$minuteStr $period';

    if (difference.inSeconds < 60) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} د';
    } else if (difference.inHours < 24 && dt.day == now.day && dt.month == now.month && dt.year == now.year) {
      return 'اليوم $timeFormatted';
    } else if (difference.inDays == 1 || (difference.inHours < 48 && dt.day == now.day - 1)) {
      return 'أمس $timeFormatted';
    } else {
      return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}';
    }
  }

  String _getCategoryLabel(int category) {
    switch (category) {
      case 1:
        return 'فئة 1 (مهندسين)';
      case 2:
        return 'فئة 2 (إداريين)';
      case 3:
        return 'فئة 3 (عمال)';
      case 4:
        return 'فئة 4 (تشغيل)';
      case 5:
        return 'فئة 5 (سائقين)';
      default:
        return 'فئة $category';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSpecialEvents = item.specialEvents.isNotEmpty;

    return Dismissible(
      key: Key('history_${item.sapId}_${item.timestamp.millisecondsSinceEpoch}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
            SizedBox(width: 6),
            Text(
              'حذف',
              style: TextStyle(
                fontFamily: 'Segoe UI',
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // SAP Avatar Badge
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${item.sapId}',
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Name & Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.employeeName,
                        style: const TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          if (item.jobTitle != null && item.jobTitle!.isNotEmpty) ...[
                            Text(
                              item.jobTitle!,
                              style: const TextStyle(
                                fontFamily: 'Segoe UI',
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Text('•', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
                          ],
                          Text(
                            _getCategoryLabel(item.workNatureCategory),
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary.withValues(alpha: 0.8),
                            ),
                          ),
                          if (hasSpecialEvents) ...[
                            const Text('•', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFFDE68A)),
                              ),
                              child: Text(
                                '${item.specialEvents.length} حركات خاصة',
                                style: const TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Time and Quick Action Arrow
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatTimeAgo(item.timestamp),
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
