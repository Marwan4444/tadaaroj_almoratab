import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/employee.dart';
import '../cubit/salary_progression_cubit.dart';

void showEditHireDateDialog(BuildContext context, Employee employee) {
  final cubit = context.read<SalaryProgressionCubit>();
  showDialog(
    context: context,
    builder: (ctx) => BlocProvider.value(
      value: cubit,
      child: EditHireDateDialog(
        employee: employee,
        cubit: cubit,
      ),
    ),
  );
}

class EditHireDateDialog extends StatefulWidget {
  final Employee employee;
  final SalaryProgressionCubit? cubit;

  const EditHireDateDialog({
    super.key,
    required this.employee,
    this.cubit,
  });

  @override
  State<EditHireDateDialog> createState() => _EditHireDateDialogState();
}

class _EditHireDateDialogState extends State<EditHireDateDialog> {
  late int _selectedYear;
  late int _selectedMonth;
  late int _selectedDay;
  bool _persistInDatabase = true;

  static const List<String> _arabicMonths = [
    'يناير (01)',
    'فبراير (02)',
    'مارس (03)',
    'أبريل (04)',
    'مايو (05)',
    'يونيو (06)',
    'يوليو (07)',
    'أغسطس (08)',
    'سبتمبر (09)',
    'أكتوبر (10)',
    'نوفمبر (11)',
    'ديسمبر (12)',
  ];

  @override
  void initState() {
    super.initState();
    DateTime dt;
    try {
      dt = DateTime.parse(widget.employee.hireDate ?? '2000-01-01');
    } catch (_) {
      dt = DateTime(2000, 1, 1);
    }
    _selectedYear = dt.year.clamp(1960, 2030);
    _selectedMonth = dt.month.clamp(1, 12);
    _selectedDay = dt.day.clamp(1, _daysInMonth(_selectedYear, _selectedMonth));
  }

  int _daysInMonth(int year, int month) {
    if (month == 2) {
      final isLeap = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
      return isLeap ? 29 : 28;
    }
    const days30 = [4, 6, 9, 11];
    return days30.contains(month) ? 30 : 31;
  }

  String get _formattedDateString {
    final y = _selectedYear.toString().padLeft(4, '0');
    final m = _selectedMonth.toString().padLeft(2, '0');
    final d = _selectedDay.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String get _formattedArabicDate {
    final monthName = _arabicMonths[_selectedMonth - 1].split(' ').first;
    return '$_selectedDay $monthName $_selectedYear';
  }

  void _onSubmitted() {
    final formatted = _formattedDateString;
    final cubit = widget.cubit ?? context.read<SalaryProgressionCubit>();

    Navigator.pop(context);

    cubit.updateHireDate(
      formatted,
      persistInDatabase: _persistInDatabase,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _persistInDatabase
              ? 'تم تحديث تاريخ التعيين إلى $formatted وحفظه في قاعدة البيانات'
              : 'تم تحديث تاريخ التعيين إلى $formatted وإعادة حساب التدرج',
          style: const TextStyle(fontFamily: 'Segoe UI'),
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxDays = _daysInMonth(_selectedYear, _selectedMonth);
    if (_selectedDay > maxDays) {
      _selectedDay = maxDays;
    }

    final yearsList = List.generate(71, (i) => 2030 - i); // 2030 down to 1960
    final monthsList = List.generate(12, (i) => i + 1);
    final daysList = List.generate(maxDays, (i) => maxDays - i); // e.g. 31 down to 1

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.edit_calendar_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'تعديل تاريخ التعيين',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${widget.employee.name} (ساب: ${widget.employee.sapId})',
                        style: const TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Current Date Notice
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.textMuted),
                  const SizedBox(width: 8),
                  const Text(
                    'التاريخ المسجل حالياً:',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.employee.hireDate ?? 'غير مسجل',
                    style: const TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Dropdowns (اليوم - الشهر - السنة)
            Row(
              children: [
                // 1. اليوم (Day)
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'اليوم',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            isExpanded: true,
                            value: _selectedDay,
                            items: daysList.map((d) {
                              return DropdownMenuItem<int>(
                                value: d,
                                child: Text(
                                  d.toString(),
                                  style: const TextStyle(
                                    fontFamily: 'Segoe UI',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedDay = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // 2. الشهر (Month)
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الشهر',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            isExpanded: true,
                            value: _selectedMonth,
                            items: monthsList.map((m) {
                              return DropdownMenuItem<int>(
                                value: m,
                                child: Text(
                                  _arabicMonths[m - 1],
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
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedMonth = val;
                                  final newMax = _daysInMonth(_selectedYear, _selectedMonth);
                                  if (_selectedDay > newMax) _selectedDay = newMax;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // 3. السنة (Year)
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'السنة',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            isExpanded: true,
                            value: _selectedYear,
                            items: yearsList.map((y) {
                              return DropdownMenuItem<int>(
                                value: y,
                                child: Text(
                                  y.toString(),
                                  style: const TextStyle(
                                    fontFamily: 'Segoe UI',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedYear = val;
                                  final newMax = _daysInMonth(_selectedYear, _selectedMonth);
                                  if (_selectedDay > newMax) _selectedDay = newMax;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Date Preview Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'تاريخ التعيين المختار: $_formattedDateString ($_formattedArabicDate)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Checkbox: Persist in DB
            InkWell(
              onTap: () {
                setState(() => _persistInDatabase = !_persistInDatabase);
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: _persistInDatabase,
                      activeColor: AppColors.primary,
                      onChanged: (val) {
                        if (val != null) setState(() => _persistInDatabase = val);
                      },
                    ),
                    const Expanded(
                      child: Text(
                        'حفظ التعديل نهائياً في قاعدة بيانات الموظف',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 12,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _onSubmitted,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text(
                    'حفظ وإعادة الحساب',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
