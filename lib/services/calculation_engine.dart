import '../models/bonus_rule.dart';
import '../models/calculation_models.dart';
import 'engine/engine_events.dart';
import 'engine/engine_options.dart';
import 'engine/form134_calculator.dart';
import 'engine/hire_state_calculator.dart';
import 'engine/progression_simulator.dart';
import 'engine/timeline_builder.dart';

// Re-export modular components for seamless backwards compatibility
export 'engine/bonus_inclusion_calculator.dart';
export 'engine/engine_events.dart';
export 'engine/engine_options.dart';
export 'engine/form134_calculator.dart';
export 'engine/hire_state_calculator.dart';
export 'engine/job_degree_helper.dart';
export 'engine/progression_simulator.dart';
export 'engine/timeline_builder.dart';

/// المحرك الحسابي الرئيسي لتدرج المرتبات واستمارة 134
/// يعمل كمنسق عام (Orchestrator) بين المكونات المعيارية للمحرك
class SalaryCalculationEngine {
  final List<BonusRule> bonusRules;

  SalaryCalculationEngine({required this.bonusRules});

  /// حساب التدرج المالي الكامل للموظف مطابقاً لقواعد السكة الحديد واستمارة 134
  CalculationResult calculate({
    required DateTime hireDate,
    required double initialBasic,
    String? initialDegreeName,
    double? initialGrossBasic,
    DateTime? birthDate,
    int workNatureCategory = 3,
    List<SpecialEvent>? specialEvents,
    int lastYear = 2026,
    // يقابل الخلية `اعداد التدرج!S4` (الحد الإضافي لطبيعة العمل في AX21).
    // افتراضي 0 = نفس السلوك الحالي تماماً.
    double extraWorkNatureFactor = 0.0,
    // خانات الإعداد اليدوية للعلاوات لكل سنة (مكافئ عمود AO/L في `اعداد التدرج`).
    // أي قيمة موجبة لسنة من 2016/2017/2018 تُجبر العلاوة على الثابت الشِيتي
    // (65 / 130 للاستثنائية / 65 للخاصة) — AR33/AR34/AR35. افتراضي فارغ = لا إجبار.
    Map<int, double> manualBonusSetup = const {},
    // مفاتيح التوافق السلوكي — افتراضياتها = السلوك المثبت بالخطوط الحمراء.
    EngineComplianceOptions options = const EngineComplianceOptions(),
  }) {
    final events = List<SpecialEvent>.from(specialEvents ?? []);

    // 1. حساب حالة ورصيد التعيين وسنة أول دورية
    final hireState = HireStateCalculator.initializeHireState(
      hireDate: hireDate,
      initialBasic: initialBasic,
      initialDegreeName: initialDegreeName,
      initialGrossBasic: initialGrossBasic,
      events: events,
      bonusRules: bonusRules,
      manualBonusSetup: manualBonusSetup,
      options: options,
    );

    // 2. بناء النقاط الزمنية الأساسية للتدرج
    final timelinePoints = TimelineBuilder.buildTimeline(
      hireDate: hireDate,
      firstPeriodicYear: hireState.firstPeriodicYear,
      lastYear: lastYear,
      events: events,
    );

    // 3. تشغيل محاكاة التدرج المالي وتطبيق الأحداث
    final simulation = ProgressionSimulator.simulate(
      hireDate: hireDate,
      hireState: hireState,
      timelinePoints: timelinePoints,
      bonusRules: bonusRules,
      manualBonusSetup: manualBonusSetup,
      options: options,
    );

    // 4. استخراج الأساسي الشامل لـ 30 يونيو 2016 لحساب حافز الإثابة
    double? gross2016 = simulation.preGrossHistory[2016];
    if (gross2016 == null) {
      final e2016 = simulation.entries.where((e) => e.date.year == 2016).toList();
      if (e2016.isNotEmpty) {
        gross2016 = e2016.first.cumulativeBasic;
      }
    }

    // 5. بناء استمارة 134 والجدول الجانبي للعلاوات
    final form134 = Form134Calculator.buildSummary(
      hireDate: hireDate,
      initialBareBasic: initialBasic,
      finalBareBasic: simulation.finalBareBasic,
      finalGrossBasic: simulation.finalGrossBasic,
      preBareHistory: simulation.preBareHistory,
      preGrossHistory: simulation.preGrossHistory,
      degreeHistory: simulation.degreeHistory,
      finalDegreeName: simulation.finalDegree,
      workNatureCategory: workNatureCategory,
      bonusRules: bonusRules,
      lastYear: lastYear,
      grossBasic2016: gross2016,
      grantedBonuses: simulation.grantedBonuses,
      // نفس قيمة الجدول المطبقة في المحاكاة — لتطابق صف «علاوة 2018 جدول» مع التراكمي.
      tableBonus2018: simulation.tableBonus2018,
      extraWorkNatureFactor: extraWorkNatureFactor,
      options: options,
    );

    return CalculationResult(
      progressionEntries: simulation.entries,
      form134: form134,
    );
  }
}
