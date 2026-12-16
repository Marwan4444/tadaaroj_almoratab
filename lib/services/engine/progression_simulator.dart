import '../../models/bonus_rule.dart';
import '../../models/calculation_models.dart';
import 'bonus_inclusion_calculator.dart';
import 'engine_events.dart';
import 'engine_options.dart';
import 'hire_state_calculator.dart';
import 'job_degree_helper.dart';

/// مخرجات محاكاة التدرج المالي
class ProgressionSimulationResult {
  final List<ProgressionEntry> entries;
  final double finalBareBasic;
  final double finalGrossBasic;
  final String finalDegree;
  final Map<int, double> preBareHistory;
  final Map<int, double> preGrossHistory;
  final Map<int, String> degreeHistory;
  final Map<int, double> grantedBonuses;

  /// علاوة جدول 2018 المطبقة فعلاً في المحاكاة (مكافئ `AR36`) — `null` لو لم تُضرب
  /// نقطة 2018 في المحاكاة. استمارة 134 تستخدم هذه القيمة نفسها بلا إعادة حساب.
  final double? tableBonus2018;

  /// سبب نتيجة الجدول (للتشخيص).
  final TableBonus2018Reason? tableBonus2018Reason;

  const ProgressionSimulationResult({
    required this.entries,
    required this.finalBareBasic,
    required this.finalGrossBasic,
    required this.finalDegree,
    required this.preBareHistory,
    required this.preGrossHistory,
    required this.degreeHistory,
    required this.grantedBonuses,
    this.tableBonus2018,
    this.tableBonus2018Reason,
  });
}

class ProgressionSimulator {
  /// محاكاة التدرج الزمني المالي للموظف عبر كافة النقاط الزمنية
  static ProgressionSimulationResult simulate({
    required DateTime hireDate,
    required HireState hireState,
    required List<TimelinePoint> timelinePoints,
    required List<BonusRule> bonusRules,
    // خانات الإعداد اليدوية لكل سنة (مكافئ عمود AO/L) — للإجبار 2016/2017/2018. افتراضي فارغ.
    Map<int, double> manualBonusSetup = const {},
    // مفاتيح التوافق — افتراضياتها = السلوك المثبت بالخطوط الحمراء.
    EngineComplianceOptions options = const EngineComplianceOptions(),
  }) {
    String currentDegree = hireState.currentDegree;
    double currentPeriodic = hireState.currentPeriodic;
    double runningBareBasic = hireState.startingBare;
    double runningGrossBasic = hireState.startingGross;
    bool isBareBasicFrozen = hireState.isBareBasicFrozen;

    final grantedBonuses = Map<int, double>.from(hireState.grantedBonuses);
    final prePeriodicBareHistory = <int, double>{};
    final prePeriodicGrossHistory = <int, double>{};
    final degreeHistory = <int, String>{};
    final milestoneBonusBases = <int, double>{};

    // تتبع سقف الدرجة الأولى: بعد 4 سنوات من الوصول لـ 218 يحصل على +4.5 مرة واحدة
    int?
    firstDegreeCapYear; // أول سنة وصل فيها الموظف لسقف 218 وهو في الدرجة الأولى
    bool firstDegreeCapBonusGiven = false; // هل تم تطبيق علاوة الـ 4.5

    prePeriodicBareHistory[hireDate.year] = runningBareBasic;
    prePeriodicGrossHistory[hireDate.year] = runningGrossBasic;
    degreeHistory[hireDate.year] = currentDegree;

    final entries = <ProgressionEntry>[];
    double? tableBonus2018;
    TableBonus2018Reason? tableBonus2018Reason;

    // إضافة أول حركة: التعيين
    entries.add(
      ProgressionEntry(
        date: hireDate,
        eventType: hireState.hireEventType,
        degreeName: currentDegree,
        bareBasic: runningBareBasic,
        periodicAmount: 0,
        incentiveAmount: 0,
        promotionGrade: 0,
        settlementAmount: 0,
        includedBonusAmount: 0,
        includedBonusName: '',
        cumulativeBasic: runningGrossBasic,
        note: hireState.hireNote,
      ),
    );

    for (var pt in timelinePoints) {
      if (!pt.date.isAfter(hireDate)) {
        continue;
      }

      double periodicAmt = 0;
      double incAmt = 0;
      double promGrade = 0;
      double settlAmt = 0;
      double includedBonus = 0;
      String includedBonusName = '';
      String eventType = '';
      String note = '';

      // تسجيل أوعية العلاوات الاستثنائية القانونية (1991/05/31 و 2008/04/30 و 2011/03/31)
      if (pt.date.year == 1991 &&
          pt.date.isAfter(DateTime(1991, 5, 31)) &&
          !milestoneBonusBases.containsKey(1991)) {
        milestoneBonusBases[1991] = runningBareBasic;
      }
      if (pt.date.year == 2008 &&
          pt.date.isAfter(DateTime(2008, 4, 30)) &&
          !milestoneBonusBases.containsKey(2008)) {
        // عند عدم وجود خدمة في فترة المرجع، يكون وعاء 2008 هو أساس التعيين.
        milestoneBonusBases[2008] = hireDate.isAfter(DateTime(2008, 4, 30))
            ? hireState.initialAppointmentBasic
            : runningGrossBasic;
      }
      if (pt.date.year == 2011 &&
          pt.date.isAfter(DateTime(2011, 3, 31)) &&
          !milestoneBonusBases.containsKey(2011)) {
        // Excel formula: when there is no service in the 2011 reference window,
        // calculate this bonus from the appointment base (AO28), not gross basic.
        milestoneBonusBases[2011] = hireDate.isAfter(DateTime(2011, 3, 31))
            ? hireState.initialAppointmentBasic
            : runningGrossBasic;
      }

      // حفظ الأساسي والدرجة قبل حركات السنة الحالية لحساب العلاوة الخاصة
      if (!prePeriodicGrossHistory.containsKey(pt.date.year) ||
          pt.pointType == PointType.standardJuly ||
          pt.pointType == PointType.earlyPeriodic) {
        prePeriodicBareHistory[pt.date.year] = runningBareBasic;
        prePeriodicGrossHistory[pt.date.year] = runningGrossBasic;
        degreeHistory[pt.date.year] = currentDegree;
      }

      // حساب قيمة العلاوة المقررة للسنة الحالية إن لم تكن محسوبة
      if ((pt.isPeriodic ||
              (pt.date.month == 7 && pt.date.day == 1) ||
              pt.pointType == PointType.earlyPeriodic) &&
          pt.date.year >= 1987) {
        int y = pt.date.year;
        if (!grantedBonuses.containsKey(y)) {
          double base;
          if (y == 1987 && pt.isPeriodic) {
            base = runningBareBasic + currentPeriodic;
            prePeriodicBareHistory[1987] = base;
          } else if (y == 1991 && milestoneBonusBases.containsKey(1991)) {
            base = milestoneBonusBases[1991]!;
          } else if (y == 2008 && milestoneBonusBases.containsKey(2008)) {
            base = milestoneBonusBases[2008]!;
          } else if (y == 2011 && milestoneBonusBases.containsKey(2011)) {
            base = milestoneBonusBases[2011]!;
          } else if (y == 2013) {
            // وعاء 2013 هو الأكبر بين أساس التعيين وأعلى أساسي بالفترة
            // المنتهية في 2013/05/01؛ الموظف المعين بعدها يرجع لأساس التعيين.
            base = hireDate.isAfter(DateTime(2013, 5, 1))
                ? hireState.initialAppointmentBasic
                : (runningGrossBasic > hireState.initialAppointmentBasic
                      ? runningGrossBasic
                      : hireState.initialAppointmentBasic);
          } else {
            base = (y <= 1992) ? runningBareBasic : runningGrossBasic;
          }
          grantedBonuses[y] =
              calculateGrantedBonusForYear(y, base, bonusRules, manualBonusSetup);
        }
      }

      // معالجة الأحداث الخاصة
      final eventLabels = <String>[];
      final noteLabels = <String>[];
      for (var ev in pt.events) {
        if (ev.type == EventType.promotion) {
          eventLabels.add('ترقية');
          isBareBasicFrozen = false;
          currentDegree = ev.degreeName.isNotEmpty
              ? ev.degreeName
              : JobDegreeInfo.getNextDegree(currentDegree).name;
          final degInfo = JobDegreeInfo.findByName(currentDegree);
          double gradeInc = ev.amount > 0
              ? ev.amount
              : (ev.newGradeValue > 0
                    ? ev.newGradeValue
                    : degInfo.defaultPeriodic);

          promGrade += gradeInc;

          currentPeriodic = ev.newPeriodicAmount > 0
              ? ev.newPeriodicAmount
              : degInfo.defaultPeriodic;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'ترقية');
        } else if (ev.type == EventType.incentive) {
          eventLabels.add('تشجيعية');
          isBareBasicFrozen = false;
          final degInfo = JobDegreeInfo.findByName(currentDegree);
          final val = ev.amount > 0 ? ev.amount : degInfo.defaultPeriodic;
          incAmt += val;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'تشجيعية');
        } else if (ev.type == EventType.mediumReport) {
          eventLabels.add('وسط');
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'وسط');
        } else if (ev.type == EventType.poorReport) {
          eventLabels.add('ضعيف');
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'ضعيف');
        } else if (ev.type == EventType.deprivation) {
          eventLabels.add('حرمان');
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'حرمان');
        } else if (ev.type == EventType.settlement) {
          eventLabels.add('تسوية');
          if (ev.freezeBareBasic) {
            isBareBasicFrozen = true;
          }
          if (ev.degreeName.isNotEmpty) {
            currentDegree = ev.degreeName;
            final degInfo = JobDegreeInfo.findByName(currentDegree);
            currentPeriodic = ev.newPeriodicAmount > 0
                ? ev.newPeriodicAmount
                : degInfo.defaultPeriodic;
          }
          final val = ev.amount > 0 ? ev.amount : currentPeriodic;
          settlAmt += val;
          noteLabels.add(
            ev.note.isNotEmpty
                ? ev.note
                : (ev.degreeName.isNotEmpty
                      ? 'تسوية إلى $currentDegree'
                      : 'تسوية'),
          );
        }
      }

      degreeHistory[pt.date.year] = currentDegree;

      // تحديد العلاوة الدورية
      if (pt.isPeriodic) {
        bool isDeprived = pt.events.any((e) => e.type == EventType.deprivation);
        bool isPoor = pt.events.any((e) => e.type == EventType.poorReport);
        bool isMedium = pt.events.any((e) => e.type == EventType.mediumReport);

        if (isDeprived || isBareBasicFrozen) {
          periodicAmt = 0.0;
        } else if (isPoor) {
          periodicAmt = currentPeriodic * 0.50;
        } else if (isMedium) {
          periodicAmt = currentPeriodic * 0.75;
        } else {
          periodicAmt = currentPeriodic;
        }
      }

      eventType = eventLabels.join(' + ');
      note = noteLabels.join(' + ');

      // حساب سقف الدرجة الأولى (218.0) ومدير عام (222.5) عبر JobDegreeInfo.
      // السقوف لا مقابل لها في معادلات Excel — بوابة options.enableBareCaps
      // (الافتراضي مفعّل = السلوك المثبت بالخطوط الحمراء).
      PeriodicCapResult capResult;
      double grossPeriodicAmt;
      if (options.enableBareCaps) {
        capResult = JobDegreeInfo.adjustPeriodicForCaps(
          degreeName: currentDegree,
          runningBareBasic: runningBareBasic,
          periodicAmt: periodicAmt,
          otherIncrements: promGrade + incAmt + settlAmt,
          isPeriodic: pt.isPeriodic,
        );
        periodicAmt = capResult.periodicAmount;
        grossPeriodicAmt = capResult.grossPeriodicAmount;
      } else {
        grossPeriodicAmt = periodicAmt;
      }

      // حساب العلاوة المضمومة في هذا التاريخ
      final calcBonus = BonusInclusionCalculator.calculateIncludedBonusForPoint(
        point: pt,
        hireDate: hireDate,
        preBareHistory: prePeriodicBareHistory,
        preGrossHistory: prePeriodicGrossHistory,
        grantedBonuses: grantedBonuses,
        currentDegree: currentDegree,
        currentBare: runningBareBasic,
        currentGross: runningGrossBasic,
        bonusRules: bonusRules,
        // الدورية الفعلية المطبقة في هذا الصف بعد السقوف = مكافئ `G122`
        // (لا الدورية الاسمية للدرجة). هي مفتاح جدول علاوة 2018.
        periodicAtPoint: periodicAmt,
        appointmentBasic: hireState.initialAppointmentBasic,
      );

      includedBonus = calcBonus.amount;
      includedBonusName = calcBonus.name;
      if (calcBonus.tableBonus2018 != null) {
        tableBonus2018 = calcBonus.tableBonus2018;
        tableBonus2018Reason = calcBonus.tableBonusReason;
      }

      // تطبيق التغييرات على المجرد والشامل
      runningBareBasic += periodicAmt + promGrade + incAmt + settlAmt;

      // سقف أمان إضافي للدرجة الأولى (218.0 أو 222.5 بعد علاوة 4 سنوات) ومدير عام (272.5).
      // بوابة options.enableBareCaps — الافتراضي مفعّل (الخطوط الحمراء).
      if (options.enableBareCaps) {
        runningBareBasic = JobDegreeInfo.applyBareBasicCap(
          currentDegree,
          runningBareBasic,
          firstDegreeCapBonusApplied: firstDegreeCapBonusGiven,
        );
      }

      // قاعدة الدرجة الأولى: بعد 4 سنوات من الوصول لسقف 218 يحصل على +4.5 مرة واحدة (يصبح 222.5).
      // جزء من حزمة السقوف — بوابة options.enableBareCaps.
      if (options.enableBareCaps) {
        final normDegCap = normalizeArabic(currentDegree);
        if (normDegCap.contains('اول') &&
            runningBareBasic >= 218.0 &&
            !firstDegreeCapBonusGiven) {
          // تسجيل أول سنة وصل فيها للسقف
          firstDegreeCapYear ??= pt.date.year;

          // بعد 4 سنوات من الوصول للسقف، يحصل على +4.5 في أول دورية
          if (pt.isPeriodic && pt.date.year - firstDegreeCapYear >= 4) {
            runningBareBasic = 222.5;
            periodicAmt = 4.5;
            grossPeriodicAmt = 4.5;
            firstDegreeCapBonusGiven = true;
          }
        }
      }

      runningGrossBasic +=
          grossPeriodicAmt + promGrade + incAmt + settlAmt + includedBonus;

      // تدوير للأقرب قرش بدقة مالية لمنع فروق الفاصلة العائمة
      runningBareBasic =
          ((runningBareBasic * 100.0) + 0.00001).roundToDouble() / 100.0;
      runningGrossBasic =
          ((runningGrossBasic * 100.0) + 0.00001).roundToDouble() / 100.0;

      entries.add(
        ProgressionEntry(
          date: pt.date,
          eventType: eventType,
          degreeName: currentDegree,
          bareBasic: runningBareBasic,
          periodicAmount: periodicAmt,
          incentiveAmount: incAmt,
          promotionGrade: promGrade,
          settlementAmount: settlAmt,
          includedBonusAmount: includedBonus,
          includedBonusName: includedBonusName,
          cumulativeBasic: runningGrossBasic,
          note: note,
        ),
      );
    }

    return ProgressionSimulationResult(
      entries: entries,
      finalBareBasic: runningBareBasic,
      finalGrossBasic: runningGrossBasic,
      finalDegree: currentDegree,
      preBareHistory: prePeriodicBareHistory,
      preGrossHistory: prePeriodicGrossHistory,
      degreeHistory: degreeHistory,
      grantedBonuses: grantedBonuses,
      tableBonus2018: tableBonus2018,
      tableBonus2018Reason: tableBonus2018Reason,
    );
  }
}
