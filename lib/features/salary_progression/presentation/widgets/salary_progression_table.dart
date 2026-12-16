import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/calculation_models.dart';
import '../cubit/salary_progression_cubit.dart';
import 'special_event_dialog.dart';

class SalaryProgressionTable extends StatelessWidget {
  final CalculationResult result;

  const SalaryProgressionTable({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final entries = result.progressionEntries;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
            ),
            child: const Row(
              children: [
                _HeaderCell(text: 'م', flex: 1),
                _HeaderCell(text: 'التاريخ', flex: 2),
                _HeaderCell(text: 'دورية', flex: 2),
                _HeaderCell(text: 'الأساسي المجرد', flex: 2),
                _HeaderCell(text: 'الأساسي الشامل', flex: 2),
                _HeaderCell(text: 'تشجيعية', flex: 2),
                _HeaderCell(text: 'ترقية/تسوية', flex: 2),
                _HeaderCell(text: 'ع. المضمومة', flex: 2),
                _HeaderCell(text: 'بيان العلاوة', flex: 2),
                _HeaderCell(text: 'الدرجة', flex: 2),
                _HeaderCell(text: 'البيان', flex: 3),
                _HeaderCell(text: 'إجراء', flex: 1),
              ],
            ),
          ),

          // Table Rows
          Expanded(
            child: ListView.separated(
              itemCount: entries.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final isEven = index.isEven;
                final isMilestone = index == entries.length - 1;

                return _buildRow(context, entry, index, isEven, isMilestone);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    ProgressionEntry entry,
    int index,
    bool isEven,
    bool isMilestone,
  ) {
    final dateStr =
        '${entry.date.year}/${entry.date.month.toString().padLeft(2, '0')}/${entry.date.day.toString().padLeft(2, '0')}';

    final isHire = entry.eventType.contains('تعيين');
    final isPromo = entry.eventType.contains('ترقية');
    final isIncentive = entry.eventType.contains('تشجيعية');
    final isMedium = entry.eventType.contains('وسط');
    final isPoor = entry.eventType.contains('ضعيف');
    final isSettlement = entry.eventType.contains('تسوية');
    final isSpecial = entry.eventType.isNotEmpty;

    Color rowBg;
    Color? borderColor;
    Color badgeBg;
    Color badgeTextColor;
    Color badgeBorderColor;

    if (isMedium) {
      rowBg = const Color(0xFFFFFBEB);
      borderColor = const Color(0xFFFDE68A);
      badgeBg = const Color(0xFFFEF3C7);
      badgeTextColor = const Color(0xFFD97706);
      badgeBorderColor = const Color(0xFFF59E0B);
    } else if (isPoor) {
      rowBg = const Color(0xFFFEF2F2);
      borderColor = const Color(0xFFFECACA);
      badgeBg = const Color(0xFFFEE2E2);
      badgeTextColor = const Color(0xFFDC2626);
      badgeBorderColor = const Color(0xFFEF4444);
    } else if ((isPromo ? 1 : 0) + (isIncentive ? 1 : 0) + (isSettlement ? 1 : 0) > 1) {
      rowBg = const Color(0xFFEEF2FF);
      borderColor = const Color(0xFFA5B4FC);
      badgeBg = const Color(0xFFE0E7FF);
      badgeTextColor = const Color(0xFF4338CA);
      badgeBorderColor = const Color(0xFF818CF8);
    } else if (isPromo) {
      rowBg = const Color(0xFFEFF6FF);
      borderColor = const Color(0xFF93C5FD);
      badgeBg = const Color(0xFFDBEAFE);
      badgeTextColor = const Color(0xFF1D4ED8);
      badgeBorderColor = const Color(0xFF60A5FA);
    } else if (isIncentive) {
      rowBg = const Color(0xFFF0FDF4);
      borderColor = const Color(0xFF86EFAC);
      badgeBg = const Color(0xFFDCFCE7);
      badgeTextColor = const Color(0xFF15803D);
      badgeBorderColor = const Color(0xFF4ADE80);
    } else if (isSettlement) {
      rowBg = const Color(0xFFFAF5FF);
      borderColor = const Color(0xFFE9D5FF);
      badgeBg = const Color(0xFFF3E8FF);
      badgeTextColor = const Color(0xFF7E22CE);
      badgeBorderColor = const Color(0xFFC084FC);
    } else if (isHire) {
      rowBg = const Color(0xFFF0FDF4);
      borderColor = const Color(0xFFBBF7D0);
      badgeBg = const Color(0xFFDCFCE7);
      badgeTextColor = const Color(0xFF15803D);
      badgeBorderColor = const Color(0xFF86EFAC);
    } else if (isMilestone) {
      rowBg = const Color(0xFFF1F5F9);
      borderColor = null;
      badgeBg = Colors.transparent;
      badgeTextColor = AppColors.textPrimary;
      badgeBorderColor = Colors.transparent;
    } else {
      rowBg = isEven ? Colors.white : const Color(0xFFF8FAFC);
      borderColor = null;
      badgeBg = Colors.transparent;
      badgeTextColor = AppColors.textPrimary;
      badgeBorderColor = Colors.transparent;
    }

    return Container(
      decoration: BoxDecoration(
        color: rowBg,
        border: borderColor != null
            ? Border.all(color: borderColor, width: 1.2)
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10.5),
      child: Row(
        children: [
          // Index
          Expanded(
            flex: 1,
            child: Text(
              '${index + 1}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Date
          Expanded(
            flex: 2,
            child: Text(
              dateStr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSpecial ? FontWeight.bold : FontWeight.w600,
                color: isSpecial ? const Color(0xFF0F172A) : AppColors.textPrimary,
              ),
            ),
          ),

          // Periodic (دورية)
          Expanded(
            flex: 2,
            child: Text(
              entry.periodicAmount > 0 ? entry.periodicAmount.toStringAsFixed(1) : '-',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),

          // Bare Basic (الأساسي المجرد)
          Expanded(
            flex: 2,
            child: Text(
              entry.bareBasic.toStringAsFixed(1),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F766E),
              ),
            ),
          ),

          // Gross Cumulative Basic (الأساسي الشامل)
          Expanded(
            flex: 2,
            child: Text(
              entry.cumulativeBasic.toStringAsFixed(1),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ),

          // Incentive (تشجيعية / خصم تقرير)
          Expanded(
            flex: 2,
            child: () {
              String incText = '-';
              Color incColor = AppColors.textMuted;
              if (entry.incentiveAmount > 0) {
                incText = '+${entry.incentiveAmount.toStringAsFixed(1)}';
                incColor = const Color(0xFF16A34A);
              } else if (entry.incentiveAmount < 0) {
                incText = entry.incentiveAmount.toStringAsFixed(1);
                incColor = const Color(0xFFDC2626);
              }
              return Text(
                incText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: incColor,
                ),
              );
            }(),
          ),

          // Promotion / Settlement (ترقية / تسوية)
          Expanded(
            flex: 2,
            child: () {
              String promSettlText = '-';
              Color promSettlColor = AppColors.textMuted;
              if (entry.settlementAmount > 0) {
                promSettlText = '+${entry.settlementAmount.toStringAsFixed(1)}';
                promSettlColor = const Color(0xFF7E22CE);
              } else if (entry.promotionGrade > 0) {
                promSettlText = '+${entry.promotionGrade.toStringAsFixed(1)}';
                promSettlColor = const Color(0xFF1D4ED8);
              } else if (isPromo) {
                promSettlText = 'ترقية';
                promSettlColor = const Color(0xFF1D4ED8);
              }
              return Text(
                promSettlText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: promSettlColor,
                ),
              );
            }(),
          ),

          // Included Bonus Amount (العلاوة المضمومة)
          Expanded(
            flex: 2,
            child: Text(
              entry.includedBonusAmount > 0 ? entry.includedBonusAmount.toStringAsFixed(1) : '-',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: entry.includedBonusAmount > 0 ? const Color(0xFFDC2626) : AppColors.textMuted,
              ),
            ),
          ),

          // Included Bonus Name (بيان العلاوة)
          Expanded(
            flex: 2,
            child: Text(
              entry.includedBonusName.isNotEmpty ? entry.includedBonusName : '-',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ),

          // Degree (الدرجة)
          Expanded(
            flex: 2,
            child: Text(
              entry.degreeName ?? '-',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          // Event Type / Statement (البيان)
          Expanded(
            flex: 3,
            child: Center(
              child: isSpecial
                  ? Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: badgeBorderColor),
                      ),
                      child: Text(
                        entry.eventType,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: badgeTextColor,
                        ),
                      ),
                    )
                  : const Text(
                      '-',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),

          // Action Button
          Expanded(
            flex: 1,
            child: Center(
              child: IconButton(
                icon: Icon(
                  isSpecial ? Icons.edit_note_rounded : Icons.add_circle_outline_rounded,
                  size: 20,
                  color: isSpecial ? badgeTextColor : AppColors.primary,
                ),
                tooltip: 'إضافة / تعديل حركة في هذه السنة',
                onPressed: () async {
                  final cubit = context.read<SalaryProgressionCubit>();
                  final state = cubit.state;
                  final newEvent = await showSpecialEventDialog(
                    context: context,
                    calcResult: state.calculationResult ?? result,
                    initialBasic: state.initialBasic,
                    selectedYear: entry.date.year,
                  );
                  if (newEvent != null && context.mounted) {
                    cubit.addSpecialEvent(newEvent);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;

  const _HeaderCell({required this.text, required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
