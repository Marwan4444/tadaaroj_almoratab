import '../engine/bonus_inclusion_calculator.dart';
import '../engine/engine_events.dart';
import '../engine/engine_options.dart';
import '../engine/job_degree_helper.dart';
import '../../models/bonus_rule.dart';

/// حالة الموظف ورصيده عند التعيين
class HireState {
  final int firstPeriodicYear;
  final String currentDegree;
  final double currentPeriodic;

  /// قيمة الأساس الأصلية عند التعيين، قبل تسويات أو حركات يوم التعيين.
  final double initialAppointmentBasic;
  final double startingBare;
  final double startingGross;
  final String hireEventType;
  final String hireNote;
  final Map<int, double> grantedBonuses;
  final bool isBareBasicFrozen;

  const HireState({
    required this.firstPeriodicYear,
    required this.currentDegree,
    required this.currentPeriodic,
    required this.initialAppointmentBasic,
    required this.startingBare,
    required this.startingGross,
    required this.hireEventType,
    required this.hireNote,
    required this.grantedBonuses,
    required this.isBareBasicFrozen,
  });
}

class HireStateCalculator {
  /// تحديد سنة استحقاق أول علاوة دورية طبقاً لقواعد ولائحة السكة الحديد
  static int determineFirstPeriodicYear({
    required DateTime hireDate,
    required List<SpecialEvent> events,
    required List<SpecialEvent> hireEvents,
  }) {
    // تقديم ميعاد أول دورية عبر advanceFirstPeriodic → year+1 دائماً
    final shouldAdvancePeriodic =
        hireEvents.any((e) => e.advanceFirstPeriodic) ||
        events.any(
          (e) =>
              e.advanceFirstPeriodic &&
              (e.date == hireDate || e.note.contains('ضم')),
        );

    if (shouldAdvancePeriodic) {
      return hireDate.year + 1;
    }

    // بدون تسوية مدة أو مع تسوية عادية: قبل يوليو → year+1، بعد يوليو → year+2
    if (hireDate.month == 1 && hireDate.day == 1) {
      return hireDate.year;
    } else if (hireDate.month < 7 ||
        (hireDate.month == 7 && hireDate.day == 1)) {
      return hireDate.year + 1;
    } else {
      return hireDate.year + 2;
    }
  }

  /// تهيئة حالة ورصيد الموظف عند التعيين بما في ذلك علاوات ما قبل التعيين
  static HireState initializeHireState({
    required DateTime hireDate,
    required double initialBasic,
    String? initialDegreeName,
    double? initialGrossBasic,
    required List<SpecialEvent> events,
    required List<BonusRule> bonusRules,
    // خانات الإعداد اليدوية لكل سنة (مكافئ عمود AO/L) — للإجبار 2016/2017/2018. افتراضي فارغ.
    Map<int, double> manualBonusSetup = const {},
    // مفاتيح التوافق — افتراضياتها = السلوك المثبت بالخطوط الحمراء.
    EngineComplianceOptions options = const EngineComplianceOptions(),
  }) {
    // 1. تحديد الدرجة الأولية والدورية
    final initialDegreeInfo =
        (initialDegreeName != null && initialDegreeName.trim().isNotEmpty)
        ? JobDegreeInfo.findByName(initialDegreeName)
        : JobDegreeInfo.findByInitial(initialBasic);
    String currentDegree = initialDegreeInfo.name;
    double currentPeriodic = initialDegreeInfo.defaultPeriodic;

    // الأحداث المسجلة في نفس تاريخ التعيين
    final hireEvents = events
        .where(
          (e) =>
              e.date.year == hireDate.year &&
              e.date.month == hireDate.month &&
              e.date.day == hireDate.day,
        )
        .toList();

    // 2. سنة أول دورية
    final firstPeriodicYear = determineFirstPeriodicYear(
      hireDate: hireDate,
      events: events,
      hireEvents: hireEvents,
    );

    // 3. معالجة أحداث التعيين (تسوية أو ترقية عند التعيين)
    double startingBare = initialBasic;
    String hireEventType = 'تعيين';
    String hireNote = 'تعيين أول مربوط';

    if (hireEvents.isNotEmpty) {
      final evLabels = <String>['تعيين'];
      final noteLabels = <String>[];

      for (var ev in hireEvents) {
        if (ev.type == EventType.promotion) {
          evLabels.add('ترقية');
          currentDegree = ev.degreeName.isNotEmpty
              ? ev.degreeName
              : JobDegreeInfo.getNextDegree(currentDegree).name;
          final degInfo = JobDegreeInfo.findByName(currentDegree);
          double gradeInc = ev.amount > 0
              ? ev.amount
              : (ev.newGradeValue > 0
                    ? ev.newGradeValue
                    : degInfo.defaultPeriodic);
          startingBare += gradeInc;
          currentPeriodic = ev.newPeriodicAmount > 0
              ? ev.newPeriodicAmount
              : degInfo.defaultPeriodic;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'ترقية');
        } else if (ev.type == EventType.incentive) {
          evLabels.add('تشجيعية');
          final degInfo = JobDegreeInfo.findByName(currentDegree);
          final val = ev.amount > 0 ? ev.amount : degInfo.defaultPeriodic;
          startingBare += val;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'تشجيعية');
        } else if (ev.type == EventType.settlement) {
          evLabels.add('تسوية');
          if (ev.degreeName.isNotEmpty) {
            currentDegree = ev.degreeName;
            final degInfo = JobDegreeInfo.findByName(currentDegree);
            currentPeriodic = ev.newPeriodicAmount > 0
                ? ev.newPeriodicAmount
                : degInfo.defaultPeriodic;
          }
          final val = ev.amount > 0
              ? ev.amount
              : (ev.degreeName.isNotEmpty && ev.degreeName != initialDegreeName
                    ? currentPeriodic
                    : 0.0);
          startingBare += val;
          noteLabels.add(ev.note.isNotEmpty ? ev.note : 'تسوية');
        }
      }
      hireEventType = evLabels.join(' + ');
      if (noteLabels.isNotEmpty) {
        hireNote = noteLabels.join(' + ');
      }
    }

    startingBare = ((startingBare * 100.0) + 0.00001).roundToDouble() / 100.0;

    // 4. حساب علاوات ما قبل التعيين المقررة من 1987 فصاعداً
    final grantedBonuses = <int, double>{};
    double startingGross = startingBare;

    if (hireDate.year >= 1987) {
      int maxPreYear = hireDate.year;
      if (hireDate.month < 7 || (hireDate.month == 7 && hireDate.day == 1)) {
        maxPreYear = hireDate.year - 1;
      }
      for (int y = 1987; y <= maxPreYear; y++) {
        final incDate = getBonusInclusionDate(y,
            include2014And2015: options.includeBonuses2014And2015);
        double val = calculateGrantedBonusForYear(
            y, initialBasic, bonusRules, manualBonusSetup);

        grantedBonuses[y] = val;

        // إذا كان ميعاد ضم العلاوة يسبق أو يوافق تاريخ التعيين، تُضاف للفئة الأساسية عند التعيين
        if (!incDate.isAfter(hireDate)) {
          startingGross += val;
        }
      }
      // علاوة سنة التعيين نفسها للمعين في أول يوليو بالضبط:
      // نقطة يوليو توافق التعيين فتُستبعد من الـ timeline ولا تُحسب علاوتها أبداً،
      // بينما الشيت يحسب علاوة كل سنة-صف بلا استثناء (صفوف M لكل سنة).
      // الوعاء هنا هو المربوط الأولي (مثل سنوات ما قبل التعيين — حالة تعيين 1996/07/01:
      // علاوة 1996 = 10% × 45 = 4.5 المضمومة في 2001/07).
      // لا تُضاف للشامل هنا (ضمها بعد 5 سنوات لاحقاً دائماً).
      // ملاحظة: المعين قبل يوليو له نقطة يوليو تحسبها المحاكاة بالجاري —
      // توحيد الوعاء بين الحالتين يحتاج شيتاً معبأً لحالة تعيين قبل يوليو.
      if (hireDate.month == 7 &&
          hireDate.day == 1 &&
          hireDate.year >= 1987 &&
          !grantedBonuses.containsKey(hireDate.year)) {
        grantedBonuses[hireDate.year] = calculateGrantedBonusForYear(
            hireDate.year, initialBasic, bonusRules, manualBonusSetup);
      }
    }

    // علاوة 2008 وعاؤها فترة 2007/07/01–2008/04/30. من عُيّن بعد نهاية
    // الفترة لا يملك أجراً مجرداً فيها، فتُحسب على أساس التعيين (AO25).
    // نثبتها هنا لتغطية التعيين في 2008/05/01–2008/07/01 أيضاً؛ فحركة
    // 1 يوليو قد تُتخطى لأنها توافق تاريخ التعيين.
    if (hireDate.year == 2008 &&
        hireDate.isAfter(DateTime(2008, 4, 30)) &&
        !grantedBonuses.containsKey(2008)) {
      grantedBonuses[2008] = calculateGrantedBonusForYear(
        2008,
        initialBasic,
        bonusRules,
        manualBonusSetup,
      );
    }

    // فترة وعاء علاوة 2013 تنتهي في 2013/05/01. ثبّت وعاء التعيين لمن
    // عُيّن بعدها في سنة 2013، بما في ذلك 1 يوليو الذي يتخطى حدثه عند التعيين.
    if (hireDate.year == 2013 &&
        hireDate.isAfter(DateTime(2013, 5, 1)) &&
        !grantedBonuses.containsKey(2013)) {
      grantedBonuses[2013] = calculateGrantedBonusForYear(
        2013,
        initialBasic,
        bonusRules,
        manualBonusSetup,
      );
    }

    // علاوة جدول 2018 المقطوعة للمعينين بعد 2018/07/01 — بحث جدولي بمكافئ G122/N2.
    // عند التعيين بعد 2018 لا يوجد صف 2018 بدورية مطبقة، فالأقرب للشيت هو كود الدرجة
    // المكافئ لدوريتها الاسمية ثم مربوط التعيين (نفس ترتيب `prein!X57`).
    if (hireDate.isAfter(DateTime(2018, 7, 1))) {
      startingGross += getTableBonus2018Amount(
        periodicAtPoint: currentPeriodic,
        appointmentBasic: initialBasic,
      );
    }

    if (initialGrossBasic != null && initialGrossBasic > 0) {
      startingGross = initialGrossBasic;
    }

    startingGross = ((startingGross * 100.0) + 0.00001).roundToDouble() / 100.0;

    // تتبع حالة تجميد الأساسي المجرد إن نصت عليها التسوية
    final hireSettlements = hireEvents
        .where((e) => e.type == EventType.settlement)
        .toList();
    final isBareBasicFrozen = hireSettlements.any((e) => e.freezeBareBasic);

    return HireState(
      firstPeriodicYear: firstPeriodicYear,
      currentDegree: currentDegree,
      currentPeriodic: currentPeriodic,
      initialAppointmentBasic: initialBasic,
      startingBare: startingBare,
      startingGross: startingGross,
      hireEventType: hireEventType,
      hireNote: hireNote,
      grantedBonuses: grantedBonuses,
      isBareBasicFrozen: isBareBasicFrozen,
    );
  }
}
