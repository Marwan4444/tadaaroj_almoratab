import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../services/calculation_engine.dart';
import '../cubit/salary_progression_cubit.dart';
import '../cubit/salary_progression_state.dart';
import 'special_event_dialog.dart';

class SpecialEventsSection extends StatelessWidget {
  const SpecialEventsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
      builder: (context, state) {
        if (state.employee == null || state.calculationResult == null) {
          return const SizedBox.shrink();
        }

        final events = state.specialEvents;

        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.stars_rounded,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'الأحداث والحركات الخاصة (ترقيات / تشجيعية / تسويات)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${events.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (events.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => context
                            .read<SalaryProgressionCubit>()
                            .clearSpecialEvents(),
                        icon: const Icon(Icons.clear_all,
                            size: 16, color: AppColors.error),
                        label: const Text(
                          'مسح جميع الحركات',
                          style: TextStyle(
                              color: AppColors.error,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final cubit = context.read<SalaryProgressionCubit>();
                        final newEvent = await showSpecialEventDialog(
                          context: context,
                          calcResult: state.calculationResult!,
                          initialBasic: state.initialBasic,
                        );
                        if (newEvent != null) {
                          cubit.addSpecialEvent(newEvent);
                        }
                      },
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('إضافة حركة جديدة'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        textStyle: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                if (events.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(events.length, (index) {
                      return _buildEventChip(context, events[index], index, state);
                    }),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEventChip(
    BuildContext context,
    SpecialEvent event,
    int index,
    SalaryProgressionState state,
  ) {
    final dateStr =
        '${event.date.year}/${event.date.month.toString().padLeft(2, '0')}/${event.date.day.toString().padLeft(2, '0')}';
    String title;
    IconData icon;
    Color color;

    switch (event.type) {
      case EventType.promotion:
        title = 'ترقية (${event.degreeName})';
        icon = Icons.trending_up_rounded;
        color = const Color(0xFF0284C7);
        break;
      case EventType.incentive:
        title = 'تشجيعية (+${event.amount.abs().toStringAsFixed(1)}ج)';
        icon = Icons.star_rounded;
        color = const Color(0xFF16A34A);
        break;
      case EventType.mediumReport:
        title = 'تقرير وسط (-25%)';
        icon = Icons.horizontal_rule_rounded;
        color = const Color(0xFFD97706);
        break;
      case EventType.poorReport:
        title = 'تقرير ضعيف (-50%)';
        icon = Icons.remove_circle_outline_rounded;
        color = const Color(0xFFDC2626);
        break;
      case EventType.deprivation:
        title = 'حرمان (-100%)';
        icon = Icons.block_rounded;
        color = const Color(0xFFB91C1C);
        break;
      case EventType.settlement:
        String freezeTag = event.freezeBareBasic ? ' (تجميد المجرد)' : '';
        title = event.note.isNotEmpty
            ? '${event.note} (+${event.amount.toStringAsFixed(1)}ج)'
            : 'تسوية (+${event.amount.toStringAsFixed(1)}ج)$freezeTag';
        icon = Icons.balance_rounded;
        color = const Color(0xFF7C3AED);
        break;
      default:
        title = 'حركة خاصة';
        icon = Icons.event;
        color = AppColors.primary;
    }

    return InkWell(
      onTap: () async {
        final cubit = context.read<SalaryProgressionCubit>();
        final updated = await showSpecialEventDialog(
          context: context,
          calcResult: state.calculationResult!,
          initialBasic: state.initialBasic,
          existingEvent: event,
        );
        if (updated != null) {
          cubit.updateSpecialEvent(index, updated);
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              '$title - $dateStr',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(Icons.close, size: 14, color: color),
              tooltip: 'حذف الحركة',
              onPressed: () => context
                  .read<SalaryProgressionCubit>()
                  .removeSpecialEvent(index),
            ),
          ],
        ),
      ),
    );
  }
}
