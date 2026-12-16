import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../models/calculation_models.dart';
import '../../../../../services/calculation_engine.dart';
import '../../cubit/salary_progression_cubit.dart';
import '../../cubit/salary_progression_state.dart';
import '../special_event_dialog.dart';

void showSpecialEventsManagerSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: context.read<SalaryProgressionCubit>(),
      child: const _SpecialEventsManagerSheetContent(),
    ),
  );
}

class _SpecialEventsManagerSheetContent extends StatelessWidget {
  const _SpecialEventsManagerSheetContent();

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 24),
            SizedBox(width: 8),
            Text(
              'مسح جميع الحركات',
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في حذف كافة الحركات الخاصة المسجلة لهذا الموظف؟ سيتم إعادة احتساب المرتب بدونها فوراً.',
          style: TextStyle(
            fontFamily: 'Segoe UI',
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<SalaryProgressionCubit>().clearSpecialEvents();
            },
            child: const Text('نعم، مسح الكل'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
      builder: (context, state) {
        final events = state.specialEvents;
        final calcResult = state.calculationResult;

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Sheet Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.primaryGradientStart,
                            AppColors.primary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.history_edu_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'سجل وإدارة الحركات الخاصة',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            events.isNotEmpty
                                ? 'يوجد ${events.length} حركات استثنائية مسجلة'
                                : 'لا توجد أي حركات خاصة مسجلة حالياً',
                            style: const TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE2E8F0)),

              // Top Actions Bar (Add new event & Clear All)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    // Add Event Button
                    Expanded(
                      flex: 3,
                      child: ElevatedButton.icon(
                        onPressed: calcResult == null
                            ? null
                            : () async {
                                final cubit = context.read<SalaryProgressionCubit>();
                                final newEvent = await showSpecialEventDialog(
                                  context: context,
                                  calcResult: calcResult,
                                  initialBasic: state.initialBasic,
                                );
                                if (newEvent != null) {
                                  cubit.addSpecialEvent(newEvent);
                                }
                              },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text(
                          'إضافة حركة جديدة',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    if (events.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      // Clear All Button
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmClearAll(context),
                          icon: const Icon(
                            Icons.delete_sweep_rounded,
                            size: 17,
                            color: AppColors.error,
                          ),
                          label: const Text(
                            'مسح الكل',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.error,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFFCA5A5)),
                            backgroundColor: const Color(0xFFFEF2F2),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Events List Body
              Expanded(
                child: events.isEmpty
                    ? _buildEmptyState(context, state, calcResult)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        itemCount: events.length,
                        separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final ev = events[index];
                          return _buildEventItemCard(
                            context: context,
                            state: state,
                            calcResult: calcResult,
                            event: ev,
                            index: index,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEventItemCard({
    required BuildContext context,
    required SalaryProgressionState state,
    required CalculationResult? calcResult,
    required SpecialEvent event,
    required int index,
  }) {
    final dateStr =
        '${event.date.day.toString().padLeft(2, '0')}/${event.date.month.toString().padLeft(2, '0')}/${event.date.year}';

    String title;
    String impactText;
    IconData icon;
    Color accentColor;
    Color bgColor;

    switch (event.type) {
      case EventType.promotion:
        title = 'ترقية (${event.degreeName})';
        impactText = event.newPeriodicAmount > 0
            ? 'دورية جديدة: ${event.newPeriodicAmount.toStringAsFixed(1)} ج'
            : 'ترقية درجة وظيفية';
        icon = Icons.trending_up_rounded;
        accentColor = const Color(0xFF0284C7);
        bgColor = const Color(0xFFF0F9FF);
        break;
      case EventType.incentive:
        title = 'علاوة تشجيعية (+)';
        impactText = '+${event.amount.abs().toStringAsFixed(1)} ج مضافة للأساسي';
        icon = Icons.star_rounded;
        accentColor = const Color(0xFF16A34A);
        bgColor = const Color(0xFFF0FDF4);
        break;
      case EventType.mediumReport:
        title = 'تقرير وسط (-25%)';
        impactText = '-${event.amount.abs().toStringAsFixed(2)} ج (خصم 25% من الدورية)';
        icon = Icons.horizontal_rule_rounded;
        accentColor = const Color(0xFFD97706);
        bgColor = const Color(0xFFFFFBEB);
        break;
      case EventType.poorReport:
        title = 'تقرير ضعيف (-50%)';
        impactText = '-${event.amount.abs().toStringAsFixed(2)} ج (خصم 50% من الدورية)';
        icon = Icons.remove_circle_outline_rounded;
        accentColor = const Color(0xFFDC2626);
        bgColor = const Color(0xFFFEF2F2);
        break;
      case EventType.deprivation:
        title = 'حرمان (-100%)';
        impactText = 'حرمان كامل من العلاوة الدورية (0.0 ج)';
        icon = Icons.block_rounded;
        accentColor = const Color(0xFFB91C1C);
        bgColor = const Color(0xFFFEF2F2);
        break;
      case EventType.settlement:
        title = event.note.isNotEmpty ? event.note : 'تسوية مالية';
        final details = <String>[];
        if (event.advanceFirstPeriodic) details.add('تقديم أول دورية');
        if (event.freezeBareBasic) details.add('تجميد المجرد');
        if (details.isNotEmpty) {
          impactText = '+${event.amount.toStringAsFixed(1)} ج (${details.join(" + ")})';
        } else {
          impactText = '+${event.amount.toStringAsFixed(1)} ج مضافة للأساسي';
        }
        icon = Icons.balance_rounded;
        accentColor = const Color(0xFF7C3AED);
        bgColor = const Color(0xFFF5F3FF);
        break;
      default:
        title = 'حركة خاصة';
        impactText = '${event.amount.toStringAsFixed(1)} ج';
        icon = Icons.event_note_rounded;
        accentColor = AppColors.primary;
        bgColor = const Color(0xFFF8FAFC);
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          // Icon Badge
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(width: 10),

          // Title & Impact & Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Impact badge
                    Text(
                      impactText,
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    // Date pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Text(
                        dateStr,
                        style: const TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Edit Button
          IconButton(
            tooltip: 'تعديل الحركة',
            icon: const Icon(Icons.edit_rounded, size: 18),
            color: AppColors.primary,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.all(6),
            ),
            onPressed: calcResult == null
                ? null
                : () async {
                    final cubit = context.read<SalaryProgressionCubit>();
                    final updated = await showSpecialEventDialog(
                      context: context,
                      calcResult: calcResult,
                      initialBasic: state.initialBasic,
                      existingEvent: event,
                    );
                    if (updated != null) {
                      cubit.updateSpecialEvent(index, updated);
                    }
                  },
          ),

          const SizedBox(width: 4),

          // Delete Button
          IconButton(
            tooltip: 'حذف الحركة',
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            color: AppColors.error,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.all(6),
            ),
            onPressed: () {
              context.read<SalaryProgressionCubit>().removeSpecialEvent(index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    SalaryProgressionState state,
    CalculationResult? calcResult,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_busy_rounded,
                size: 40,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'لا توجد حركات خاصة مسجلة',
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'يمكنك إضافة ترقيات أو علاوات تشجيعية أو تقارير أو تسويات مالية للتأثير على تدرج مرتب هذا الموظف.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: calcResult == null
                  ? null
                  : () async {
                      final cubit = context.read<SalaryProgressionCubit>();
                      final newEvent = await showSpecialEventDialog(
                        context: context,
                        calcResult: calcResult,
                        initialBasic: state.initialBasic,
                      );
                      if (newEvent != null) {
                        cubit.addSpecialEvent(newEvent);
                      }
                    },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('إضافة أول حركة خاصة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
