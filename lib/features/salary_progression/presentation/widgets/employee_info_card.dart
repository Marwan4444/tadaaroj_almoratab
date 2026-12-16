import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/employee.dart';
import '../cubit/salary_progression_cubit.dart';
import '../cubit/salary_progression_state.dart';
import 'edit_hire_date_dialog.dart';

class InitialBasicOption {
  final String degreeName;
  final double initialBasic;
  final double defaultPeriodic;

  const InitialBasicOption({
    required this.degreeName,
    required this.initialBasic,
    required this.defaultPeriodic,
  });

  String get label =>
      '$degreeName - مربوط ${initialBasic.toStringAsFixed(initialBasic.truncateToDouble() == initialBasic ? 0 : 1)} ج (دورية ${defaultPeriodic.toStringAsFixed(1)} ج)';
}

const List<InitialBasicOption> kInitialBasicOptions = [
  InitialBasicOption(degreeName: 'السادسة', initialBasic: 37.5, defaultPeriodic: 1.5),
  InitialBasicOption(degreeName: 'الخامسة', initialBasic: 40.0, defaultPeriodic: 2.0),
  InitialBasicOption(degreeName: 'الرابعة', initialBasic: 45.0, defaultPeriodic: 3.0),
  InitialBasicOption(degreeName: 'الثالثة', initialBasic: 58.0, defaultPeriodic: 4.0),
  InitialBasicOption(degreeName: 'الثانية', initialBasic: 80.0, defaultPeriodic: 5.0),
  InitialBasicOption(degreeName: 'الأولى', initialBasic: 95.0, defaultPeriodic: 5.0),
  InitialBasicOption(degreeName: 'مدير عام / عالية', initialBasic: 120.0, defaultPeriodic: 6.0),
  InitialBasicOption(degreeName: 'ممتازة', initialBasic: 150.0, defaultPeriodic: 6.25),
];

class EmployeeInfoCard extends StatelessWidget {
  final Employee employee;
  final TextEditingController initialBasicController;

  const EmployeeInfoCard({
    super.key,
    required this.employee,
    required this.initialBasicController,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalaryProgressionCubit, SalaryProgressionState>(
      builder: (context, state) {
        final currentBasic = state.initialBasic;
        final currentDegreeName = state.initialDegreeName;
        
        // العثور على الخيار المطابق بالدرجة أو بالمربوط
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
        matchedOption ??= kInitialBasicOptions[1]; // افتراضي الخامسة 40

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D0F172A),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==========================================
              // السطر الأول: الاسم الرئيسي مع شارة ساب والوظيفة
              // ==========================================
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // أيقونة الموظف
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x200F172A),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.person_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 16),

                  // اسم الموظف بخط بارز جداً
                  Text(
                    employee.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // شارة رقم ساب (SAP ID)
                  _buildPill(
                    icon: Icons.badge_rounded,
                    label: 'رقم ساب',
                    value: employee.sapId.toString(),
                    color: const Color(0xFF1D4ED8),
                    bgColor: const Color(0xFFEFF6FF),
                    borderColor: const Color(0xFF93C5FD),
                  ),
                  const SizedBox(width: 10),

                  // شارة الوظيفة
                  _buildPill(
                    icon: Icons.work_rounded,
                    label: 'الوظيفة',
                    value: employee.jobTitle ?? 'غير محدد',
                    color: const Color(0xFF0F766E),
                    bgColor: const Color(0xFFF0FDFA),
                    borderColor: const Color(0xFF99F6E4),
                  ),
                  const SizedBox(width: 10),

                  // شارة القطاع والمنطقة
                  _buildPill(
                    icon: Icons.location_city_rounded,
                    label: 'القطاع / المنطقة',
                    value: '${employee.sector ?? "-"} | ${employee.region ?? "-"}',
                    color: const Color(0xFF475569),
                    bgColor: const Color(0xFFF8FAFC),
                    borderColor: const Color(0xFFCBD5E1),
                  ),
                ],
              ),

              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 14),

              // ==========================================
              // السطر الثاني: المربوط والدرجة + تاريخ التعيين + تاريخ الميلاد والمعاش
              // ==========================================
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. قائمة اختيار الدرجة والمربوط والدورية
                  Expanded(
                    flex: 5,
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF0284C7), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.stars_rounded, color: Color(0xFF0284C7), size: 22),
                          const SizedBox(width: 8),
                          const Text(
                            'مربوط التعيين والدرجة:',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: matchedOption.degreeName,
                                icon: const Icon(Icons.arrow_drop_down_circle_outlined,
                                    color: Color(0xFF0284C7), size: 20),
                                dropdownColor: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                                items: kInitialBasicOptions.map((opt) {
                                  return DropdownMenuItem<String>(
                                    value: opt.degreeName,
                                    child: Text(
                                      opt.label,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (degree) {
                                  if (degree != null) {
                                    final opt = kInitialBasicOptions.firstWhere(
                                      (o) => o.degreeName == degree,
                                      orElse: () => kInitialBasicOptions[1],
                                    );
                                    initialBasicController.text = opt.initialBasic.toStringAsFixed(
                                        opt.initialBasic.truncateToDouble() == opt.initialBasic ? 0 : 1);
                                    context.read<SalaryProgressionCubit>().updateInitialBasicAndDegree(
                                      opt.initialBasic,
                                      opt.degreeName,
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // 2. بطاقة تاريخ التعيين ومدة الخدمة (قابلة للنقر والتعديل)
                  Expanded(
                    flex: 3,
                    child: InkWell(
                      onTap: () => showEditHireDateDialog(context, employee),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFA7F3D0), width: 1.2),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month_rounded, size: 24, color: Color(0xFF059669)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'تاريخ التعيين:',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFF065F46),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            AppFormatters.formatDate(employee.hireDate),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(Icons.edit_calendar_rounded, size: 14, color: Color(0xFF059669)),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppFormatters.calculateServiceYears(employee.hireDate),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF047857),
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // 3. بطاقة تاريخ الميلاد والمعاش والسن
                  Expanded(
                    flex: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.cake_rounded, size: 24, color: Color(0xFFD97706)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'الميلاد: ${AppFormatters.formatDate(employee.birthDate)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    Text(
                                      '(${AppFormatters.calculateAge(employee.birthDate)})',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFFB45309),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'المعاش: ${AppFormatters.calculateRetirementDate(employee.birthDate)}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF92400E),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.calculateRemainingToPension(employee.birthDate),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFFD97706),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPill({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color.withValues(alpha: 0.85),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
