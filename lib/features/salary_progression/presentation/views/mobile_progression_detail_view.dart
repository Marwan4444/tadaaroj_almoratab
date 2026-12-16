import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../cubit/salary_progression_cubit.dart';
import '../cubit/salary_progression_state.dart';
import '../widgets/edit_hire_date_dialog.dart';
import '../widgets/employee_info_card.dart';
import '../widgets/mobile/employee_drawer.dart';
import '../widgets/mobile/salary_mobile_bottom_bar.dart';
import '../widgets/mobile/salary_progression_card_list.dart';
import '../widgets/mobile/special_events_manager_sheet.dart';
import '../widgets/salary_progression_skeleton.dart';

class MobileProgressionDetailView extends StatefulWidget {
  const MobileProgressionDetailView({super.key});

  @override
  State<MobileProgressionDetailView> createState() =>
      _MobileProgressionDetailViewState();
}

class _MobileProgressionDetailViewState
    extends State<MobileProgressionDetailView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SalaryProgressionCubit, SalaryProgressionState>(
      listenWhen: (prev, current) =>
          prev.calculationResult != current.calculationResult ||
          prev.specialEvents != current.specialEvents ||
          prev.workNatureCategory != current.workNatureCategory ||
          prev.initialBasic != current.initialBasic ||
          prev.initialGrossBasic != current.initialGrossBasic,
      listener: (context, state) {
        if (state.employee != null && state.calculationResult != null) {
          context.read<HistoryCubit>().recordProgression(
                employee: state.employee!,
                workNatureCategory: state.workNatureCategory,
                initialBasic: state.initialBasic,
                initialGrossBasic: state.initialGrossBasic,
                specialEvents: state.specialEvents,
              );
        }
      },
      child: BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
        builder: (context, state) {
          final employee = state.employee;
          final calcResult = state.calculationResult;

          if (employee == null) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'لم يتم تحديد موظف',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }

          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: const Color(0xFFF1F5F9),
            endDrawer: EmployeeDrawer(
              employee: employee,
              calcResult: calcResult,
            ),
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0.5,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee.name,
                    style: const TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'ساب: ${employee.sapId} • ${employee.jobTitle ?? ""}',
                    style: const TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              actions: [
                // Open Employee Info Drawer Button
                IconButton(
                  tooltip: 'بيانات الموظف والخدمة',
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.badge_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ),
                  onPressed: () {
                    _scaffoldKey.currentState?.openEndDrawer();
                  },
                ),
                const SizedBox(width: 6),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  // 1. السطر الأول: الدرجة والمربوط بالكامل في سطر لوحده
                  _buildDegreeSelectorBar(context, state),

                  // 2. السطر الثاني: تاريخ التعيين + الحركات الخاصة مع عددها (قابلة للضغط)
                  _buildSecondaryControlsBar(context, state),

                  // 3. كروت التدرج المالي
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                      child: state.status == SalaryProgressionStatus.loading
                          // ── Skeleton: يحاكي شكل الكروت أثناء الحساب ──
                          ? const SalaryProgressionCardsSkeleton()
                          : (calcResult != null
                              ? SalaryProgressionMobileList(
                                  result: calcResult,
                                )
                              : const SizedBox.shrink()),
                    ),
                  ),

                  // Bottom Sticky Action Bar (Bare Basic, Gross Basic, Metrics, Print)
                  if (calcResult != null)
                    SalaryMobileBottomBar(
                      employee: employee,
                      result: calcResult,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// السطر الأول: الدرجة والمربوط بالكامل
  Widget _buildDegreeSelectorBar(
      BuildContext context, SalaryProgressionState state) {
    final currentBasic = state.initialBasic;

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF0284C7), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Degree Star Icon & Label
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.stars_rounded,
              color: Color(0xFF0284C7),
              size: 17,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'الدرجة / المربوط:',
            style: TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 8),

          // Interactive Degree Dropdown Selector (Full width)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Builder(
                builder: (context) {
                  final currentDegreeName = state.initialDegreeName;
                  InitialBasicOption? matchedOption;
                  if (currentDegreeName != null && currentDegreeName.isNotEmpty) {
                    for (var opt in kInitialBasicOptions) {
                      if (opt.degreeName == currentDegreeName) {
                        matchedOption = opt;
                        break;
                      }
                    }
                  }
                  if (matchedOption == null) {
                    for (var opt in kInitialBasicOptions) {
                      if (opt.initialBasic == currentBasic) {
                        matchedOption = opt;
                        break;
                      }
                    }
                  }
                  matchedOption ??= kInitialBasicOptions[1];

                  return DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: matchedOption.degreeName,
                      icon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Color(0xFF0284C7),
                        size: 22,
                      ),
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      items: kInitialBasicOptions.map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt.degreeName,
                          child: Text(
                            '${opt.degreeName} (${opt.initialBasic.toStringAsFixed(opt.initialBasic.truncateToDouble() == opt.initialBasic ? 0 : 1)} ج)',
                            style: const TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (degree) {
                        if (degree != null) {
                          final opt = kInitialBasicOptions.firstWhere(
                            (o) => o.degreeName == degree,
                            orElse: () => kInitialBasicOptions[1],
                          );
                          context
                              .read<SalaryProgressionCubit>()
                              .updateInitialBasicAndDegree(opt.initialBasic, opt.degreeName);
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// السطر الثاني: تاريخ التعيين + الحركات الخاصة
  Widget _buildSecondaryControlsBar(
      BuildContext context, SalaryProgressionState state) {
    final eventsCount = state.specialEvents.length;
    final hireDateFormatted = AppFormatters.formatDate(state.employee?.hireDate);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Row(
        children: [
          // 1. تاريخ التعيين (زر تفاعلي يفتح نافذة التعديل)
          Expanded(
            child: InkWell(
              onTap: state.employee != null
                  ? () => showEditHireDateDialog(context, state.employee!)
                  : null,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0), width: 1.1),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x040F172A),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: Color(0xFF059669),
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'تاريخ التعيين:',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 10,
                              color: Color(0xFF065F46),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            hireDateFormatted,
                            style: const TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.edit_calendar_rounded,
                      size: 13,
                      color: Color(0xFF059669),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // 2. الحركات الخاصة (زر تفاعلي يفتح قائمة الحركات للتعديل والإضافة)
          Expanded(
            child: InkWell(
              onTap: () => showSpecialEventsManagerSheet(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: eventsCount > 0
                        ? const Color(0xFFBAE6FD)
                        : const Color(0xFFE2E8F0),
                    width: 1.1,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x040F172A),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: eventsCount > 0
                            ? const Color(0xFFE0F2FE)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(
                        Icons.history_edu_rounded,
                        color: eventsCount > 0
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'الحركات الخاصة:',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 10,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: eventsCount > 0
                                      ? AppColors.primary
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  eventsCount > 0
                                      ? '$eventsCount حركات'
                                      : '0 حركات',
                                  style: TextStyle(
                                    fontFamily: 'Segoe UI',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: eventsCount > 0
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_left_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
