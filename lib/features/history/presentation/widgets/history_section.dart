import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/progression_history_item.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import 'history_item_card.dart';

class HistorySection extends StatelessWidget {
  final Function(ProgressionHistoryItem item) onSelectHistoryItem;

  const HistorySection({
    super.key,
    required this.onSelectHistoryItem,
  });

  void _showClearConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.delete_sweep_rounded, color: AppColors.error, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'مسح سجل التدرجات',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في حذف جميع التدرجات المحفوظة في السجل؟',
          style: TextStyle(fontFamily: 'Segoe UI', fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'إلغاء',
              style: TextStyle(fontFamily: 'Segoe UI', color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<HistoryCubit>().clearAll();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'مسح الكل',
              style: TextStyle(fontFamily: 'Segoe UI', fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        if (state.status == HistoryStatus.loading && state.items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          );
        }

        final items = state.items;

        if (items.isEmpty) {
          return Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 36,
                  color: Color(0xFFCBD5E1),
                ),
                SizedBox(height: 8),
                Text(
                  'لا توجد تدرجات سابقة في السجل',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'عند حساب تدرج أي موظف سيتم حفظه تلقائياً هنا لسهولة الوصول إليه لاحقاً',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                const Text(
                  'آخر التدرجات التي تمت',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${items.length}/50',
                    style: const TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => _showClearConfirmation(context),
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_sweep_outlined, size: 16, color: AppColors.textMuted),
                        SizedBox(width: 4),
                        Text(
                          'مسح السجل',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // List of Cards
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                return HistoryItemCard(
                  item: item,
                  onTap: () => onSelectHistoryItem(item),
                  onDelete: () => context.read<HistoryCubit>().deleteItem(item.sapId),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
