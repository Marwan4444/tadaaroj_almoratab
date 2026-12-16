import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/calculation_models.dart';
import '../../../../services/calculation_engine.dart';

Future<SpecialEvent?> showSpecialEventDialog({
  required BuildContext context,
  required CalculationResult calcResult,
  required double initialBasic,
  int? selectedYear,
  SpecialEvent? existingEvent,
}) async {
  DateTime hireDate;
  if (calcResult.progressionEntries.isNotEmpty) {
    hireDate = calcResult.progressionEntries.first.date;
  } else {
    hireDate = DateTime(2000, 1, 1);
  }

  final startYear = hireDate.month >= 7 ? hireDate.year + 1 : hireDate.year;

  int eventDay = existingEvent?.date.day ?? 1;
  int eventMonth = existingEvent?.date.month ?? 7;
  int eventYear = existingEvent?.date.year ?? selectedYear ?? startYear;
  EventType eventType = existingEvent?.type ?? EventType.promotion;

  String getDegreeAtDate(DateTime targetDate) {
    final prevEntries = calcResult.progressionEntries
        .where((e) => !e.date.isAfter(targetDate))
        .toList();
    if (prevEntries.isNotEmpty &&
        prevEntries.last.degreeName != null &&
        prevEntries.last.degreeName!.isNotEmpty) {
      return prevEntries.last.degreeName!;
    }
    return JobDegreeInfo.findByInitial(initialBasic).name;
  }

  double getPeriodicAtDate(DateTime targetDate) {
    final degName = getDegreeAtDate(targetDate);
    return JobDegreeInfo.findByName(degName).defaultPeriodic;
  }

  String currentDegreeAtDate =
      getDegreeAtDate(DateTime(eventYear, eventMonth, eventDay));
  String selectedDegree = existingEvent?.degreeName ??
      JobDegreeInfo.getNextDegree(currentDegreeAtDate).name;

  final initialPeriodicAtDate =
      getPeriodicAtDate(DateTime(eventYear, eventMonth, eventDay));
  final defaultIncentiveText =
      existingEvent != null && existingEvent.amount > 0
          ? existingEvent.amount.toStringAsFixed(1)
          : initialPeriodicAtDate.toStringAsFixed(1);

  final amountController = TextEditingController(
    text: existingEvent != null && existingEvent.amount != 0
        ? existingEvent.amount.abs().toStringAsFixed(1)
        : (eventType == EventType.incentive ? defaultIncentiveText : ''),
  );
  final periodicController = TextEditingController(
    text: existingEvent != null && existingEvent.newPeriodicAmount > 0
        ? existingEvent.newPeriodicAmount.toStringAsFixed(1)
        : (existingEvent == null && eventType == EventType.promotion
            ? JobDegreeInfo.findByName(selectedDegree)
                .defaultPeriodic
                .toStringAsFixed(1)
            : ''),
  );

  const monthNames = [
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

  int settlementMode = 1; // 0 = ضم مدد تعيين, 1 = تعديل/تنزيل درجة, 2 = بنفس الدرجة
  int bonusCount = 1;
  final bonusCountController = TextEditingController(text: '1');
  bool advanceFirstPeriodic = false;
  bool freezeBareBasic = false;

  final periodicAtHire = JobDegreeInfo.findByInitial(initialBasic).defaultPeriodic;

  if (existingEvent != null && existingEvent.type == EventType.settlement) {
    advanceFirstPeriodic = existingEvent.advanceFirstPeriodic;
    freezeBareBasic = existingEvent.freezeBareBasic;
    if (existingEvent.date.year == hireDate.year &&
        existingEvent.date.month == hireDate.month &&
        existingEvent.date.day == hireDate.day) {
      settlementMode = 0;
      if (periodicAtHire > 0 && existingEvent.amount > 0) {
        bonusCount = (existingEvent.amount / periodicAtHire).round();
        if (bonusCount < 1) bonusCount = 1;
        bonusCountController.text = bonusCount.toString();
      }
    } else if (existingEvent.degreeName.isNotEmpty) {
      settlementMode = 1;
      selectedDegree = existingEvent.degreeName;
    } else {
      settlementMode = 2;
    }
  } else if (existingEvent == null) {
    if (eventYear == hireDate.year &&
        eventMonth == hireDate.month &&
        eventDay == hireDate.day) {
      settlementMode = 0;
      amountController.text = (bonusCount * periodicAtHire).toStringAsFixed(1);
    }
  }

  try {
    return await showDialog<SpecialEvent>(
      context: context,
      builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final dateStr =
              '${eventDay.toString().padLeft(2, '0')}/${eventMonth.toString().padLeft(2, '0')}/$eventYear';
          final currentPeriodicVal =
              getPeriodicAtDate(DateTime(eventYear, eventMonth, eventDay));

          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            titlePadding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            actionsPadding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.event_note_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    existingEvent != null
                        ? 'تعديل حركة ($dateStr)'
                        : 'إضافة حركة خاصة جديدة',
                    style: const TextStyle(
                      fontFamily: 'Segoe UI',
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section 1: Date of Event
                    if (eventType == EventType.settlement && settlementMode == 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF93C5FD)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lock_clock_rounded, size: 20, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'تاريخ سريان الحركة: مقترن تلقائياً بتاريخ التعيين (${hireDate.day.toString().padLeft(2, '0')}/${hireDate.month.toString().padLeft(2, '0')}/${hireDate.year}) لسريان الأثر المالي والأقدمية من أول يوم خدمة.',
                                style: const TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ] else ...[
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
                                      value: eventDay,
                                      items: [
                                        for (int d = _daysInMonth(eventYear, eventMonth); d >= 1; d--)
                                          DropdownMenuItem(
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
                                          ),
                                      ],
                                      onChanged: (v) {
                                        if (v != null) {
                                          setDialogState(() {
                                            eventDay = v;
                                            _updateDefaults(
                                              targetDate: DateTime(eventYear, eventMonth, eventDay),
                                              eventType: eventType,
                                              existingEvent: existingEvent,
                                              getDegreeAtDate: getDegreeAtDate,
                                              getPeriodicAtDate: getPeriodicAtDate,
                                              amountController: amountController,
                                              periodicController: periodicController,
                                              onDegreeSelected: (deg) => selectedDegree = deg,
                                            );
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
                                      value: eventMonth,
                                      items: [
                                        for (int m = 1; m <= 12; m++)
                                          DropdownMenuItem(
                                            value: m,
                                            child: Text(
                                              monthNames[m - 1],
                                              style: const TextStyle(
                                                fontFamily: 'Segoe UI',
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                      ],
                                      onChanged: (v) {
                                        if (v != null) {
                                          setDialogState(() {
                                            eventMonth = v;
                                            final maxDays = _daysInMonth(eventYear, eventMonth);
                                            if (eventDay > maxDays) eventDay = maxDays;
                                            _updateDefaults(
                                              targetDate: DateTime(eventYear, eventMonth, eventDay),
                                              eventType: eventType,
                                              existingEvent: existingEvent,
                                              getDegreeAtDate: getDegreeAtDate,
                                              getPeriodicAtDate: getPeriodicAtDate,
                                              amountController: amountController,
                                              periodicController: periodicController,
                                              onDegreeSelected: (deg) => selectedDegree = deg,
                                            );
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
                                      value: eventYear,
                                      items: [
                                        for (int y = 2035; y >= 1970; y--)
                                          DropdownMenuItem(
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
                                          ),
                                      ],
                                      onChanged: (v) {
                                        if (v != null) {
                                          setDialogState(() {
                                            eventYear = v;
                                            final maxDays = _daysInMonth(eventYear, eventMonth);
                                            if (eventDay > maxDays) eventDay = maxDays;
                                            _updateDefaults(
                                              targetDate: DateTime(eventYear, eventMonth, eventDay),
                                              eventType: eventType,
                                              existingEvent: existingEvent,
                                              getDegreeAtDate: getDegreeAtDate,
                                              getPeriodicAtDate: getPeriodicAtDate,
                                              amountController: amountController,
                                              periodicController: periodicController,
                                              onDegreeSelected: (deg) => selectedDegree = deg,
                                            );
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

                      const SizedBox(height: 10),

                      // Date Preview Banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'تاريخ سريان الحركة: $dateStr ($eventDay ${monthNames[eventMonth - 1].split(' ').first} $eventYear)',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Segoe UI',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Section 2: Movement Type
                    const Text(
                      'نوع الحركة:',
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        _buildTypeChip(
                          title: 'ترقية',
                          icon: Icons.trending_up_rounded,
                          isSelected: eventType == EventType.promotion,
                          onTap: () {
                            setDialogState(() {
                              eventType = EventType.promotion;
                              final curDeg = getDegreeAtDate(
                                  DateTime(eventYear, eventMonth, eventDay));
                              selectedDegree =
                                  JobDegreeInfo.getNextDegree(curDeg).name;
                              periodicController.text = JobDegreeInfo.findByName(
                                      selectedDegree)
                                  .defaultPeriodic
                                  .toStringAsFixed(1);
                            });
                          },
                        ),
                        _buildTypeChip(
                          title: 'تشجيعية (+)',
                          icon: Icons.star_rounded,
                          isSelected: eventType == EventType.incentive,
                          onTap: () {
                            setDialogState(() {
                              eventType = EventType.incentive;
                              amountController.text =
                                  currentPeriodicVal.toStringAsFixed(1);
                            });
                          },
                        ),
                        _buildTypeChip(
                          title: 'تقرير وسط (-25%)',
                          icon: Icons.horizontal_rule_rounded,
                          isSelected: eventType == EventType.mediumReport,
                          onTap: () {
                            setDialogState(() {
                              eventType = EventType.mediumReport;
                              amountController.text =
                                  (currentPeriodicVal * 0.25).toStringAsFixed(2);
                            });
                          },
                        ),
                        _buildTypeChip(
                          title: 'تقرير ضعيف (-50%)',
                          icon: Icons.remove_circle_outline_rounded,
                          isSelected: eventType == EventType.poorReport,
                          onTap: () {
                            setDialogState(() {
                              eventType = EventType.poorReport;
                              amountController.text =
                                  (currentPeriodicVal * 0.50).toStringAsFixed(2);
                            });
                          },
                        ),
                        _buildTypeChip(
                          title: 'حرمان (-100%)',
                          icon: Icons.block_rounded,
                          isSelected: eventType == EventType.deprivation,
                          onTap: () {
                            setDialogState(() {
                              eventType = EventType.deprivation;
                              amountController.text =
                                  (currentPeriodicVal * 1.00).toStringAsFixed(2);
                            });
                          },
                        ),
                        _buildTypeChip(
                          title: 'تسوية',
                          icon: Icons.balance_rounded,
                          isSelected: eventType == EventType.settlement,
                          onTap: () {
                            setDialogState(() {
                              eventType = EventType.settlement;
                              if (settlementMode == 0) {
                                eventDay = hireDate.day;
                                eventMonth = hireDate.month;
                                eventYear = hireDate.year;
                                amountController.text = (bonusCount * periodicAtHire).toStringAsFixed(1);
                              } else if (settlementMode == 1) {
                                selectedDegree = 'الرابعة';
                                final deg = JobDegreeInfo.findByName(selectedDegree);
                                amountController.text = deg.defaultPeriodic.toStringAsFixed(1);
                                periodicController.text = deg.defaultPeriodic.toStringAsFixed(1);
                              } else {
                                amountController.text = currentPeriodicVal.toStringAsFixed(1);
                              }
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Section 3: Event Specific Fields
                    if (eventType == EventType.promotion) ...[
                      // Degree Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: selectedDegree,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'الدرجة المرقى إليها',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        items: kJobDegrees
                            .map((d) => DropdownMenuItem(
                                value: d.name,
                                child: Text(
                                  '${d.name} (دورية ${d.defaultPeriodic.toStringAsFixed(1)} ج)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                )))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedDegree = val;
                              periodicController.text =
                                  JobDegreeInfo.findByName(val)
                                      .defaultPeriodic
                                      .toStringAsFixed(1);
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      // Periodic Field
                      TextField(
                        controller: periodicController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'قيمة الدورية الجديدة للدرجة',
                          suffixText: 'ج',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ] else if (eventType == EventType.incentive) ...[
                      TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'قيمة العلاوة التشجيعية (+)',
                          hintText:
                              'افتراضياً: فئة دورية درجته (${currentPeriodicVal.toStringAsFixed(1)} ج)',
                          suffixText: 'ج',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ] else if (eventType == EventType.mediumReport) ...[
                      TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'قيمة الخصم لتقرير وسط (خصم 25%)',
                          helperText:
                              'يخصم 25% (${(currentPeriodicVal * 0.25).toStringAsFixed(2)} ج) - ويستحق الموظف 75% (${(currentPeriodicVal * 0.75).toStringAsFixed(2)} ج)',
                          helperStyle: const TextStyle(fontSize: 10.5),
                          suffixText: 'ج',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ] else if (eventType == EventType.poorReport) ...[
                      TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'قيمة الخصم لتقرير ضعيف (خصم 50%)',
                          helperText:
                              'يخصم 50% (${(currentPeriodicVal * 0.50).toStringAsFixed(2)} ج) - ويستحق الموظف 50% (${(currentPeriodicVal * 0.50).toStringAsFixed(2)} ج)',
                          helperStyle: const TextStyle(fontSize: 10.5),
                          suffixText: 'ج',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ] else if (eventType == EventType.deprivation) ...[
                      TextField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          labelText: 'قيمة الخصم لحرمان (خصم 100%)',
                          helperText:
                              'حرمان كامل بنسبة 100% (${(currentPeriodicVal * 1.0).toStringAsFixed(2)} ج) - ويستحق الموظف 0.0 ج',
                          helperStyle: const TextStyle(fontSize: 10.5, color: Color(0xFFB91C1C), fontWeight: FontWeight.bold),
                          suffixText: 'ج',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ] else if (eventType == EventType.settlement) ...[
                      // 3 Settlement Sub-types Selector
                      const Text(
                        'اختر نوع التسوية:',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Row(
                          children: [
                            _buildSettlementTab(
                              title: 'ضم مدد (تعيين)',
                              index: 0,
                              selectedIndex: settlementMode,
                              onTap: () {
                                setDialogState(() {
                                  settlementMode = 0;
                                  eventDay = hireDate.day;
                                  eventMonth = hireDate.month;
                                  eventYear = hireDate.year;
                                  amountController.text = (bonusCount * periodicAtHire).toStringAsFixed(1);
                                });
                              },
                            ),
                            const SizedBox(width: 4),
                            _buildSettlementTab(
                              title: 'تعديل/تنزيل درجة',
                              index: 1,
                              selectedIndex: settlementMode,
                              onTap: () {
                                setDialogState(() {
                                  settlementMode = 1;
                                  selectedDegree = 'الرابعة';
                                  final deg = JobDegreeInfo.findByName(selectedDegree);
                                  amountController.text = deg.defaultPeriodic.toStringAsFixed(1);
                                  periodicController.text = deg.defaultPeriodic.toStringAsFixed(1);
                                });
                              },
                            ),
                            const SizedBox(width: 4),
                            _buildSettlementTab(
                              title: 'بنفس الدرجة',
                              index: 2,
                              selectedIndex: settlementMode,
                              onTap: () {
                                setDialogState(() {
                                  settlementMode = 2;
                                  amountController.text = currentPeriodicVal.toStringAsFixed(1);
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      if (settlementMode == 0) ...[
                        // Type 1: Hire Backdate (ضم مدد سابقة)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primary),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'تسوية من تاريخ التعيين لضم مدد/علاوات سابقة كأن الموظف كان معيناً بها.',
                                  style: TextStyle(
                                    fontFamily: 'Segoe UI',
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: bonusCountController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  labelText: 'عدد العلاوات المالية',
                                  suffixText: 'علاوة',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onChanged: (val) {
                                  final count = int.tryParse(val.trim()) ?? 1;
                                  bonusCount = count;
                                  amountController.text = (count * periodicAtHire).toStringAsFixed(1);
                                  setDialogState(() {});
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 4,
                              child: TextField(
                                controller: amountController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  labelText: 'مبلغ التسوية المضاف',
                                  suffixText: 'ج',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الحسبة: $bonusCount علاوة × ${periodicAtHire.toStringAsFixed(1)} ج (فئة الدورية) = ${(bonusCount * periodicAtHire).toStringAsFixed(1)} ج',
                          style: const TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else if (settlementMode == 1) ...[
                        // Type 2: Degree Change (تسوية مع تنزيل/تعديل الدرجة + دورية)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF5FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE9D5FF)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF7C3AED)),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'تسوية بتعديل/تنزيل الدرجة مع إضافة دورية كتشجيعية بفئة الدرجة الجديدة.',
                                  style: TextStyle(
                                    fontFamily: 'Segoe UI',
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF5B21B6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: selectedDegree,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'الدرجة المسوى إليها (الجديدة)',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          items: kJobDegrees.map((d) => DropdownMenuItem(
                            value: d.name,
                            child: Text(
                              '${d.name} (دورية ${d.defaultPeriodic.toStringAsFixed(1)} ج)',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          )).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() {
                                selectedDegree = val;
                                final degInfo = JobDegreeInfo.findByName(val);
                                amountController.text = degInfo.defaultPeriodic.toStringAsFixed(1);
                                periodicController.text = degInfo.defaultPeriodic.toStringAsFixed(1);
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: amountController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  labelText: 'علاوة التسوية (تشجيعية)',
                                  suffixText: 'ج',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: periodicController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  labelText: 'فئة الدورية الجديدة',
                                  suffixText: 'ج',
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        // Type 3: Same Degree (تسوية بنفس الدرجة + دورية)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF16A34A)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'تسوية على نفس الدرجة ($currentDegreeAtDate) مع إضافة دورية كتشجيعية (+${currentPeriodicVal.toStringAsFixed(1)} ج).',
                                  style: const TextStyle(
                                    fontFamily: 'Segoe UI',
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF14532D),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            labelText: 'علاوة التسوية المضافة للأساسي (+)',
                            hintText: 'افتراضياً: فئة دورية درجته (${currentPeriodicVal.toStringAsFixed(1)} ج)',
                            suffixText: 'ج',
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  final parsedAmount =
                      double.tryParse(amountController.text.trim()) ?? 0;
                  final parsedPeriodic =
                      double.tryParse(periodicController.text.trim()) ?? 0;

                  double finalAmount = 0;
                  double finalNewPeriodic = 0;
                  String finalEventDegree = '';
                  String finalNote = '';

                  if (eventType == EventType.incentive) {
                    finalAmount =
                        parsedAmount > 0 ? parsedAmount : currentPeriodicVal;
                    finalNote = 'تشجيعية';
                  } else if (eventType == EventType.mediumReport) {
                    finalAmount = parsedAmount > 0
                        ? -parsedAmount
                        : -(currentPeriodicVal * 0.25);
                    finalNote = 'وسط';
                  } else if (eventType == EventType.poorReport) {
                    finalAmount = parsedAmount > 0
                        ? -parsedAmount
                        : -(currentPeriodicVal * 0.50);
                    finalNote = 'ضعيف';
                  } else if (eventType == EventType.deprivation) {
                    finalAmount = parsedAmount > 0
                        ? -parsedAmount
                        : -currentPeriodicVal;
                    finalNote = 'حرمان';
                  }

                  bool finalAdvanceFirstPeriodic = false;

                  if (eventType == EventType.settlement) {
                    if (settlementMode == 0) {
                      final count = int.tryParse(bonusCountController.text.trim()) ?? 1;
                      finalAmount = parsedAmount > 0 ? parsedAmount : (count * periodicAtHire);
                      finalAdvanceFirstPeriodic = advanceFirstPeriodic;
                      finalNote = 'تسوية (ضم $count ${count == 1 ? "علاوة" : count == 2 ? "علاوتين" : "علاوات"})';
                      finalEventDegree = '';
                      finalNewPeriodic = 0;
                    } else if (settlementMode == 1) {
                      final degInfo = JobDegreeInfo.findByName(selectedDegree);
                      finalAmount = parsedAmount > 0 ? parsedAmount : degInfo.defaultPeriodic;
                      finalNote = 'تسوية إلى $selectedDegree (+دورية)';
                      finalEventDegree = selectedDegree;
                      finalNewPeriodic = parsedPeriodic > 0 ? parsedPeriodic : degInfo.defaultPeriodic;
                    } else {
                      finalAmount = parsedAmount > 0 ? parsedAmount : currentPeriodicVal;
                      finalNote = 'تسوية بنفس الدرجة (+دورية)';
                      finalEventDegree = '';
                      finalNewPeriodic = 0;
                    }
                    if (freezeBareBasic) {
                      finalNote += ' (تجميد المجرد)';
                    }
                  } else if (eventType == EventType.promotion) {
                    finalNote = 'ترقية إلى $selectedDegree';
                    finalEventDegree = selectedDegree;
                    finalNewPeriodic = parsedPeriodic > 0
                        ? parsedPeriodic
                        : JobDegreeInfo.findByName(selectedDegree).defaultPeriodic;
                  }

                  final event = SpecialEvent(
                    date: (eventType == EventType.settlement && settlementMode == 0)
                        ? hireDate
                        : DateTime(eventYear, eventMonth, eventDay),
                    type: eventType,
                    amount: finalAmount,
                    newGradeValue: 0,
                    newPeriodicAmount: finalNewPeriodic,
                    degreeName: finalEventDegree,
                    note: finalNote,
                    advanceFirstPeriodic: finalAdvanceFirstPeriodic,
                    freezeBareBasic: eventType == EventType.settlement ? freezeBareBasic : false,
                  );

                  Navigator.pop(ctx, event);
                },
                child: Text(
                  existingEvent != null ? 'حفظ التعديل' : 'إضافة الحركة',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

            ],
          );
        },
      );
    },
  );
  } finally {
    amountController.dispose();
    periodicController.dispose();
    bonusCountController.dispose();
  }
}

void _updateDefaults({
  required DateTime targetDate,
  required EventType eventType,
  required SpecialEvent? existingEvent,
  required String Function(DateTime) getDegreeAtDate,
  required double Function(DateTime) getPeriodicAtDate,
  required TextEditingController amountController,
  required TextEditingController periodicController,
  required void Function(String) onDegreeSelected,
}) {
  final curDeg = getDegreeAtDate(targetDate);
  final curPeriodic = getPeriodicAtDate(targetDate);
  if (existingEvent == null) {
    if (eventType == EventType.promotion) {
      final nextDeg = JobDegreeInfo.getNextDegree(curDeg).name;
      onDegreeSelected(nextDeg);
      periodicController.text =
          JobDegreeInfo.findByName(nextDeg).defaultPeriodic.toStringAsFixed(1);
    } else if (eventType == EventType.incentive) {
      amountController.text = curPeriodic.toStringAsFixed(1);
    } else if (eventType == EventType.mediumReport) {
      amountController.text = (curPeriodic * 0.25).toStringAsFixed(2);
    } else if (eventType == EventType.poorReport) {
      amountController.text = (curPeriodic * 0.50).toStringAsFixed(2);
    } else if (eventType == EventType.deprivation) {
      amountController.text = (curPeriodic * 1.00).toStringAsFixed(2);
    }
  }
}

Widget _buildTypeChip({
  required String title,
  required IconData icon,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    ),
  );
}

int _daysInMonth(int year, int month) {
  if (month == 2) {
    final isLeap = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
    return isLeap ? 29 : 28;
  }
  const days30 = [4, 6, 9, 11];
  return days30.contains(month) ? 30 : 31;
}

Widget _buildSettlementTab({
  required String title,
  required int index,
  required int selectedIndex,
  required VoidCallback onTap,
}) {
  final isSelected = index == selectedIndex;
  return Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7C3AED) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Segoe UI',
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    ),
  );
}

