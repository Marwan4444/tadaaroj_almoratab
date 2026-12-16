import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../models/calculation_models.dart';
import '../../../../../models/employee.dart';
import '../../../../form134_print/presentation/views/form134_view.dart';
import '../../cubit/salary_progression_cubit.dart';
import '../../cubit/salary_progression_state.dart';
import '../about_developer_dialog.dart';
import '../edit_hire_date_dialog.dart';
import '../employee_info_card.dart';

class EmployeeDrawer extends StatelessWidget {
  final Employee employee;
  final CalculationResult? calcResult;

  const EmployeeDrawer({
    super.key,
    required this.employee,
    this.calcResult,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
      builder: (context, state) {
        final currentBasic = state.initialBasic;
        final currentWorkNature = state.workNatureCategory;

        return Drawer(
          width: MediaQuery.of(context).size.width * 0.85,
          backgroundColor: const Color(0xFFF8FAFC),
          child: SafeArea(
            child: Column(
              children: [
                // Top Header with Employee Card
                _buildDrawerHeader(context),

                // Scrollable Body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Section 1: Financial Settings (المربوط وطبيعة العمل)
                        _buildSectionCard(
                          title: 'الإعدادات المالية والمربوط',
                          icon: Icons.tune_rounded,
                          accentColor: AppColors.primary,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Initial Basic Dropdown
                              const Text(
                                'مربوط التعيين والدرجة المالية:',
                                style: TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: const Color(0xFFCBD5E1)),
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
                                        items: kInitialBasicOptions.map((opt) {
                                          return DropdownMenuItem<String>(
                                            value: opt.degreeName,
                                            child: Text(
                                              opt.label,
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

                              const SizedBox(height: 12),

                              // Work Nature Dropdown
                              const Text(
                                'فئة طبيعة العمل:',
                                style: TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: const Color(0xFFCBD5E1)),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    isExpanded: true,
                                    value: currentWorkNature,
                                    items: const [
                                      DropdownMenuItem(
                                          value: 1,
                                          child: Text('فئة 1: مهندسين (120%)')),
                                      DropdownMenuItem(
                                          value: 2,
                                          child: Text(
                                              'فئة 2: إداريين وحاسب (100%)')),
                                      DropdownMenuItem(
                                          value: 3,
                                          child:
                                              Text('فئة 3: تشغيل وحركة (80%)')),
                                      DropdownMenuItem(
                                          value: 4,
                                          child: Text('فئة 4: عمال وورش (60%)')),
                                      DropdownMenuItem(
                                          value: 5,
                                          child: Text(
                                              'فئة 5: سائقين وحرفيين (50%)')),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        context
                                            .read<SalaryProgressionCubit>()
                                            .updateWorkNatureCategory(val);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Section 2: Career & Service Info (الخدمة والتعيين)
                        _buildSectionCard(
                          title: 'بيانات الخدمة والوظيفة',
                          icon: Icons.badge_rounded,
                          accentColor: const Color(0xFF0F766E),
                          child: Column(
                            children: [
                              _buildInfoRow(
                                icon: Icons.work_rounded,
                                label: 'المسمى الوظيفي',
                                value: employee.jobTitle ?? 'غير محدد',
                              ),
                              _buildInfoRow(
                                icon: Icons.location_city_rounded,
                                label: 'القطاع والمنطقة',
                                value:
                                    '${employee.sector ?? ""}${employee.region != null ? " - ${employee.region!}" : ""}',
                              ),
                              // Row تاريخ التعيين مع زر التعديل
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textSecondary),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'تاريخ التعيين: ',
                                      style: TextStyle(
                                        fontFamily: 'Segoe UI',
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        AppFormatters.formatDate(employee.hireDate),
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(
                                          fontFamily: 'Segoe UI',
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () => showEditHireDateDialog(context, employee),
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: const Color(0xFFBFDBFE)),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.edit_calendar_rounded, size: 12, color: AppColors.primary),
                                            SizedBox(width: 3),
                                            Text(
                                              'تعديل',
                                              style: TextStyle(
                                                fontFamily: 'Segoe UI',
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _buildInfoRow(
                                icon: Icons.history_rounded,
                                label: 'مدة الخدمة',
                                value: AppFormatters.calculateServiceYears(
                                    employee.hireDate),
                                isHighlight: true,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Section 3: Pension & Retirement (المعاش والتقاعد)
                        _buildSectionCard(
                          title: 'بيانات التقاعد وسن المعاش',
                          icon: Icons.cake_rounded,
                          accentColor: const Color(0xFFD97706),
                          child: Column(
                            children: [
                              _buildInfoRow(
                                icon: Icons.cake_rounded,
                                label: 'تاريخ الميلاد',
                                value: AppFormatters.formatDate(
                                    employee.birthDate),
                              ),
                              _buildInfoRow(
                                icon: Icons.event_available_rounded,
                                label: 'تاريخ بلوغ المعاش',
                                value: AppFormatters.calculateRetirementDate(
                                    employee.birthDate),
                              ),
                              _buildInfoRow(
                                icon: Icons.hourglass_bottom_rounded,
                                label: 'المدة المتبقية للتقاعد',
                                value: AppFormatters.calculateRemainingToPension(
                                    employee.birthDate),
                                isHighlight: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Actions
                _buildDrawerFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Avatar
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            employee.name,
            style: const TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 16.5,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  'رقم الساب: ${employee.sapId}',
                  style: const TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBAE6FD),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color accentColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: accentColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 11.5,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
                color: isHighlight
                    ? AppColors.primaryDark
                    : AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (calcResult != null)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // Close drawer
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Form134View(
                            employee: employee,
                            result: calcResult!,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.print_rounded, size: 18),
                    label: const Text(
                      'استمارة 134',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              if (calcResult != null) const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('إغلاق'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () {
              Navigator.pop(context);
              showAboutDeveloperDialog(context);
            },
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 2, horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.code_rounded, size: 12, color: AppColors.textSecondary),
                    SizedBox(width: 4),
                    Text(
                      'Designed & Developed by ',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 10,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Eng. Marwan Elhebishy',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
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
