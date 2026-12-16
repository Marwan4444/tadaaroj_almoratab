import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../models/calculation_models.dart';
import '../../cubit/salary_progression_cubit.dart';
import '../special_event_dialog.dart';

class SalaryProgressionMobileList extends StatefulWidget {
  final CalculationResult result;

  const SalaryProgressionMobileList({super.key, required this.result});

  @override
  State<SalaryProgressionMobileList> createState() =>
      _SalaryProgressionMobileListState();
}

class _SalaryProgressionMobileListState
    extends State<SalaryProgressionMobileList> {
  bool _isTableView = false; // Toggle between cards & full table

  @override
  Widget build(BuildContext context) {
    final entries = widget.result.progressionEntries;

    return Column(
      children: [
        // View Mode Switcher Header (100% Responsive)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Row(
            children: [
              // Title & Entries Count with Ellipsis protection
              Expanded(
                child: Text(
                  'تدرج المرتب (${entries.length} سنة)',
                  style: const TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),

              // Toggle Buttons (Cards vs Table)
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildToggleButton(
                      label: 'بطاقات',
                      icon: Icons.view_agenda_rounded,
                      isActive: !_isTableView,
                      onTap: () => setState(() => _isTableView = false),
                    ),
                    _buildToggleButton(
                      label: 'جدول',
                      icon: Icons.table_chart_rounded,
                      isActive: _isTableView,
                      onTap: () => setState(() => _isTableView = true),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Main List or Table
        Expanded(
          child: _isTableView
              ? _buildHorizontalScrollView(entries)
              : _buildCardsListView(entries),
        ),
      ],
    );
  }

  Widget _buildToggleButton({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CARDS VIEW ---
  Widget _buildCardsListView(List<ProgressionEntry> entries) {
    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final isMilestone = index == entries.length - 1;
        return _buildEntryCard(context, entry, index, isMilestone);
      },
    );
  }

  Widget _buildEntryCard(
    BuildContext context,
    ProgressionEntry entry,
    int index,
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

    Color badgeBg = const Color(0xFFF1F5F9);
    Color badgeColor = AppColors.textPrimary;
    Color borderColor = const Color(0xFFE2E8F0);

    if (isMedium) {
      badgeBg = const Color(0xFFFEF3C7);
      badgeColor = const Color(0xFFD97706);
      borderColor = const Color(0xFFFDE68A);
    } else if (isPoor) {
      badgeBg = const Color(0xFFFEE2E2);
      badgeColor = const Color(0xFFDC2626);
      borderColor = const Color(0xFFFECACA);
    } else if (isPromo) {
      badgeBg = const Color(0xFFDBEAFE);
      badgeColor = const Color(0xFF1D4ED8);
      borderColor = const Color(0xFF93C5FD);
    } else if (isIncentive || isHire) {
      badgeBg = const Color(0xFFDCFCE7);
      badgeColor = const Color(0xFF15803D);
      borderColor = const Color(0xFF86EFAC);
    } else if (isSettlement) {
      badgeBg = const Color(0xFFF3E8FF);
      badgeColor = const Color(0xFF7E22CE);
      borderColor = const Color(0xFFE9D5FF);
    }

    return Container(
      decoration: BoxDecoration(
        color: isMilestone ? const Color(0xFFF8FAFC) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSpecial ? borderColor : const Color(0xFFE2E8F0),
          width: isSpecial ? 1.4 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card Top Row: Index + Date + Degree + Event Badge + Action
          Row(
            children: [
              // Index
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Date
              Text(
                dateStr,
                style: const TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),

              const SizedBox(width: 6),

              // Degree (Flexible)
              if (entry.degreeName != null && entry.degreeName!.isNotEmpty)
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      entry.degreeName!,
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),

              const Spacer(),

              // Event Badge
              if (isSpecial)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    entry.eventType,
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),

              const SizedBox(width: 4),

              // Add/Edit button
              IconButton(
                icon: Icon(
                  isSpecial
                      ? Icons.edit_note_rounded
                      : Icons.add_circle_outline_rounded,
                  size: 19,
                  color: isSpecial ? badgeColor : AppColors.primary,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'إضافة / تعديل حركة',
                onPressed: () async {
                  final cubit = context.read<SalaryProgressionCubit>();
                  final state = cubit.state;
                  final newEvent = await showSpecialEventDialog(
                    context: context,
                    calcResult: state.calculationResult ?? widget.result,
                    initialBasic: state.initialBasic,
                    selectedYear: entry.date.year,
                  );
                  if (newEvent != null && context.mounted) {
                    cubit.addSpecialEvent(newEvent);
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 8),

          // Card Financial Breakdown Grid (2 rows x 3 columns)
          Row(
            children: [
              // الشامل
              Expanded(
                child: _buildMetricCell(
                  label: 'الأساسي الشامل',
                  value: '${entry.cumulativeBasic.toStringAsFixed(1)} ج',
                  valueColor: const Color(0xFF0F172A),
                  isBold: true,
                ),
              ),
              // المجرد
              Expanded(
                child: _buildMetricCell(
                  label: 'الأساسي المجرد',
                  value: '${entry.bareBasic.toStringAsFixed(1)} ج',
                  valueColor: const Color(0xFF0F766E),
                  isBold: true,
                ),
              ),
              // دورية
              Expanded(
                child: _buildMetricCell(
                  label: 'دورية',
                  value: entry.periodicAmount > 0
                      ? '${entry.periodicAmount.toStringAsFixed(1)} ج'
                      : '-',
                  valueColor: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Row(
            children: [
              // تشجيعية / خصم
              Expanded(
                child: _buildMetricCell(
                  label: 'تشجيعية / خصم',
                  value: entry.incentiveAmount > 0
                      ? '+${entry.incentiveAmount.toStringAsFixed(1)} ج'
                      : (entry.incentiveAmount < 0
                          ? '${entry.incentiveAmount.toStringAsFixed(1)} ج'
                          : '-'),
                  valueColor: entry.incentiveAmount > 0
                      ? const Color(0xFF16A34A)
                      : (entry.incentiveAmount < 0
                          ? const Color(0xFFDC2626)
                          : AppColors.textMuted),
                ),
              ),
              // ترقية / تسوية
              Expanded(
                child: _buildMetricCell(
                  label: 'ترقية / تسوية',
                  value: entry.settlementAmount > 0
                      ? '+${entry.settlementAmount.toStringAsFixed(1)} ج'
                      : (entry.promotionGrade > 0
                          ? '+${entry.promotionGrade.toStringAsFixed(1)} ج'
                          : (isPromo ? 'ترقية' : '-')),
                  valueColor: const Color(0xFF7E22CE),
                ),
              ),
              // علاوة مضمومة
              Expanded(
                child: _buildMetricCell(
                  label: entry.includedBonusName.isNotEmpty
                      ? entry.includedBonusName
                      : 'ع. المضمومة',
                  value: entry.includedBonusAmount > 0
                      ? '+${entry.includedBonusAmount.toStringAsFixed(1)} ج'
                      : '-',
                  valueColor: entry.includedBonusAmount > 0
                      ? const Color(0xFFDC2626)
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCell({
    required String label,
    required String value,
    required Color valueColor,
    bool isBold = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Segoe UI',
            fontSize: 9.5,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Segoe UI',
            fontSize: isBold ? 12 : 11,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.bold,
            color: valueColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // --- HORIZONTAL SCROLL TABLE VIEW ---
  Widget _buildHorizontalScrollView(List<ProgressionEntry> entries) {
    return Card(
      elevation: 0.5,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 850, // Fixed width for 12 columns
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  ),
                ),
                child: const Row(
                  children: [
                    _TableHead('م', 1),
                    _TableHead('التاريخ', 2),
                    _TableHead('دورية', 2),
                    _TableHead('الأساسي المجرد', 2),
                    _TableHead('الأساسي الشامل', 2),
                    _TableHead('تشجيعية', 2),
                    _TableHead('ترقية/تسوية', 2),
                    _TableHead('ع. المضمومة', 2),
                    _TableHead('بيان العلاوة', 2),
                    _TableHead('الدرجة', 2),
                    _TableHead('البيان', 3),
                    _TableHead('إجراء', 1),
                  ],
                ),
              ),

              // Rows
              Expanded(
                child: ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (ctx, idx) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final dateStr =
                        '${entry.date.year}/${entry.date.month.toString().padLeft(2, '0')}/${entry.date.day.toString().padLeft(2, '0')}';
                    final isSpecial = entry.eventType.isNotEmpty;

                    return Container(
                      color: index.isEven ? Colors.white : const Color(0xFFF8FAFC),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                      child: Row(
                        children: [
                          _TableCell('${index + 1}', 1,
                              color: AppColors.textSecondary),
                          _TableCell(dateStr, 2,
                              isBold: isSpecial,
                              color: isSpecial
                                  ? const Color(0xFF0F172A)
                                  : AppColors.textPrimary),
                          _TableCell(
                              entry.periodicAmount > 0
                                  ? entry.periodicAmount.toStringAsFixed(1)
                                  : '-',
                              2),
                          _TableCell(
                              entry.bareBasic.toStringAsFixed(1), 2,
                              color: const Color(0xFF0F766E), isBold: true),
                          _TableCell(
                              entry.cumulativeBasic.toStringAsFixed(1), 2,
                              color: const Color(0xFF0F172A), isBold: true),
                          _TableCell(
                              entry.incentiveAmount > 0
                                  ? '+${entry.incentiveAmount.toStringAsFixed(1)}'
                                  : (entry.incentiveAmount < 0
                                      ? entry.incentiveAmount.toStringAsFixed(1)
                                      : '-'),
                              2,
                              color: entry.incentiveAmount > 0
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFDC2626)),
                          _TableCell(
                              entry.settlementAmount > 0
                                  ? '+${entry.settlementAmount.toStringAsFixed(1)}'
                                  : (entry.promotionGrade > 0
                                      ? '+${entry.promotionGrade.toStringAsFixed(1)}'
                                      : '-'),
                              2,
                              color: const Color(0xFF7E22CE)),
                          _TableCell(
                              entry.includedBonusAmount > 0
                                  ? entry.includedBonusAmount.toStringAsFixed(1)
                                  : '-',
                              2,
                              color: const Color(0xFFDC2626)),
                          _TableCell(
                              entry.includedBonusName.isNotEmpty
                                  ? entry.includedBonusName
                                  : '-',
                              2),
                          _TableCell(entry.degreeName ?? '-', 2),
                          _TableCell(
                              entry.eventType.isNotEmpty
                                  ? entry.eventType
                                  : '-',
                              3,
                              isBold: true),
                          Expanded(
                            flex: 1,
                            child: IconButton(
                              icon: const Icon(
                                Icons.edit_note_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () async {
                                final cubit = context.read<SalaryProgressionCubit>();
                                final state = cubit.state;
                                final newEvent = await showSpecialEventDialog(
                                  context: context,
                                  calcResult: state.calculationResult ?? widget.result,
                                  initialBasic: state.initialBasic,
                                  selectedYear: entry.date.year,
                                );
                                if (newEvent != null && context.mounted) {
                                  cubit.addSpecialEvent(newEvent);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TableHead extends StatelessWidget {
  final String text;
  final int flex;
  const _TableHead(this.text, this.flex);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Segoe UI',
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final int flex;
  final Color? color;
  final bool isBold;

  const _TableCell(this.text, this.flex, {this.color, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Segoe UI',
          fontSize: 11,
          fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
          color: color ?? AppColors.textPrimary,
        ),
      ),
    );
  }
}
