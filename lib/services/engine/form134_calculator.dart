import '../../core/constants/default_bonus_rules.dart' as default_rules;
import '../../core/utils/formatters.dart';
import '../../models/bonus_rule.dart';
import '../../models/calculation_models.dart';
import 'bonus_inclusion_calculator.dart';
import 'engine_options.dart';
import 'job_degree_helper.dart';

class Form134Calculator {
  /// بناء ملخص استمارة 134 والجدول الجانبي للعلاوات بمعادلات عامة وديناميكية لأي موظف
  static Form134Summary buildSummary({
    required DateTime hireDate,
    double? initialBareBasic,
    required double finalBareBasic,
    required double finalGrossBasic,
    required Map<int, double> preBareHistory,
    required Map<int, double> preGrossHistory,
    required Map<int, String> degreeHistory,
    String finalDegreeName = 'الأولى',
    required int workNatureCategory,
    required List<BonusRule> bonusRules,
    required int lastYear,
    double? grossBasic2016,
    Map<int, double>? grantedBonuses,
    // علاوة جدول 2018 المحسوبة فعلاً في المحاكاة (مكافئ `AR36`) — تُمرَّر من
    // [ProgressionSimulator] لتطابق صف الاستمارة التراكمي بالحرف. `null` = إعادة حساب
    // (للموظفين المعينين بعد 2018/07/01 أو للاستدعاءات القديمة).
    double? tableBonus2018,
    // الحد الإضافي لطبيعة العمل = الخلية `اعداد التدرج!S4` (زر المسح يمسحها).
    // يقابل الحد الثاني في معادلة Excel حرفياً:
    // التدرج!AX21 = rate(S2)×AY19 + S4×AY19 (تقرير formulas_report_claude سطر 7799).
    // القيمة 0 تعني نفس السلوك الحالي تماماً (كل الاختبارات الحمراء ثابتة).
    double extraWorkNatureFactor = 0.0,
    // مفاتيح التوافق — افتراضياتها = السلوك المثبت بالخطوط الحمراء.
    EngineComplianceOptions options = const EngineComplianceOptions(),
  }) {
    final rules = normalizeRules(bonusRules.isNotEmpty ? bonusRules : getDefaultBonusRules());

    final bonusDetails = <BonusDetail>[];
    double nonTaxableTotal = 0;
    double bonus2016to2018Total = 0;
    double bonus2019toLatestTotal = 0;

    for (var rule in rules) {
      if (rule.year > lastYear) continue;

      // فحص استحقاق الموظف للعلاوة بناءً على تاريخ التعيين
      DateTime bonusEffectiveDate = DateTime(rule.year, 7, 1);
      if (rule.year == 2022) bonusEffectiveDate = DateTime(2022, 4, 1);
      if (rule.year == 2023) bonusEffectiveDate = DateTime(2023, 4, 1);
      if (rule.year == 2024) bonusEffectiveDate = DateTime(2024, 3, 1);

      bool isEligible = !hireDate.isAfter(bonusEffectiveDate);

      // علاوة جدول 2018 بشكل منفصل ومستقل لمنع أي تكرار.
      // القيمة تأتي من المحاكاة نفسها (بحث جدولي بمكافئ `G122` ثم `N2`) حتى يطابق
      // الصفُ المطبوع تراكميَ 2018 بالقرش. لا توجد أي قاعدة باسم الدرجة.
      if (rule.year == 2018 && (rule.bonusType == 'جدول' || rule.name.contains('جدول'))) {
        // بديل عند عدم تمرير قيمة المحاكاة: فرع `N2` (مربوط التعيين) فقط — لا اسم درجة.
        final double tableAmount =
            tableBonus2018 ?? getTableBonus2018Amount(appointmentBasic: initialBareBasic);

        bonusDetails.add(BonusDetail(
          year: 2018,
          name: 'علاوة 2018 جدول',
          percentage: 0,
          minAmount: 0,
          maxAmount: 0,
          calculatedAmount: tableAmount,
          note: '{200*190*180}',
        ));
        bonus2016to2018Total += tableAmount;
        continue;
      }

      double calculated = 0;
      if (isEligible) {
        if (grantedBonuses != null &&
            grantedBonuses.containsKey(rule.year) &&
            rule.year != 2017 &&
            !(rule.year == 2018 && (rule.bonusType == 'جدول' || rule.name.contains('جدول')))) {
          calculated = grantedBonuses[rule.year]!;
        } else {
          // تحديد الوعاء التاريخي: 1987-1992 من الأساسي المجرد، 1993+ من الأساسي الشامل
          double baseForYear = (rule.year <= 1992)
              ? (preBareHistory[rule.year] ?? finalBareBasic)
              : (preGrossHistory[rule.year] ?? finalGrossBasic);

          calculated = AppFormatters.roundCurrency(baseForYear * rule.percentage);

          if (rule.minAmount > 0 && calculated < rule.minAmount) {
            calculated = rule.minAmount;
          }
          if (rule.maxAmount != null &&
              rule.maxAmount! > 0 &&
              calculated > rule.maxAmount!) {
            calculated = rule.maxAmount!;
          }
        }
      } else {
        // للمعينين بعد سنة صدور العلاوة: تُحسب العلاوات الخاصة السابقة لتاريخ التعيين على المربوط الأولي عند التعيين
        final initBasic = initialBareBasic ?? (preBareHistory.values.isNotEmpty ? preBareHistory.values.first : finalBareBasic);
        calculated = AppFormatters.roundCurrency(initBasic * rule.percentage);
        if (rule.minAmount > 0 && calculated < rule.minAmount) {
          calculated = rule.minAmount;
        }
        if (rule.maxAmount != null &&
            rule.maxAmount! > 0 &&
            calculated > rule.maxAmount!) {
          calculated = rule.maxAmount!;
        }
      }

      String note = '';
      if (rule.minAmount > 0 && rule.maxAmount != null && rule.maxAmount! > 0) {
        note = 'بحد ادنى ${rule.minAmount.toInt()} اقصى ${rule.maxAmount!.toInt()}';
      } else if (rule.minAmount > 0) {
        note = 'بحد ادنى ${rule.minAmount.toInt()}';
      }

      final roundedCalculated = AppFormatters.roundCurrency(calculated);
      bonusDetails.add(BonusDetail(
        year: rule.year,
        name: rule.name,
        percentage: rule.percentage,
        minAmount: rule.minAmount,
        maxAmount: rule.maxAmount ?? 0,
        calculatedAmount: roundedCalculated,
        note: note,
      ));

      // حد 1988: علاوة 1987 للمعين 1987 تسقط من كل المجاميع — مثبت بالخط الأحمر
      // (حالة تعيين 1987: غير خاضعة 797.99). تقرير DIFF §8 يزعم أن الشيت يدخلها (أول 27 سنة).
      // بوابة options.include1987BonusInTotals — الافتراضي السقوط الحالي.
      bool isNonTaxable = hireDate.year < 1987
          ? (rule.year >= 1987 && rule.year <= 2013)
          : (rule.year >= (options.include1987BonusInTotals ? 1987 : 1988) &&
              rule.year <= 2015);

      if (isNonTaxable) {
        nonTaxableTotal += roundedCalculated;
      } else if (rule.year >= 2016 && rule.year <= 2018) {
        bonus2016to2018Total += roundedCalculated;
      } else if (rule.year >= 2019) {
        bonus2019toLatestTotal += roundedCalculated;
      }
    }

    double taxableTotal = bonus2016to2018Total + bonus2019toLatestTotal;
    
    // حافز الإثابة في السكة الحديد = 70% من الأساسي الشامل في 30 يونيو 2016
    double base2016;
    if (grossBasic2016 != null && grossBasic2016 > 0) {
      base2016 = grossBasic2016;
    } else if (preGrossHistory.containsKey(2016)) {
      base2016 = preGrossHistory[2016]!;
    } else {
      // للمعينين بعد 30 يونيو 2016: مكافئ fallback الشيت حرفياً:
      // AX20 = (N2×300% + 66 + N2) × 0.7 أي (4×N2 + 66) × 0.7 حيث N2 = أعلى مربوط.
      // والمحرك هنا يحقق نفس الهوية جبرياً: المربوط الأولي + علاوات 1987→2011
      // بالقواعد الافتراضية = 4×B + 66 لأي B≤150 (مثبت في سجل المراحل).
      // تُستخدم القواعد الافتراضية دائماً (نسب الشيت ثابتة لا تتأثر بتخصيص المدير).
      final initBare = initialBareBasic ?? 58.0;
      double sumIncluded2016 = initBare;
      final defaultRules = getDefaultBonusRules();
      for (var d in bonusDetails) {
        if (d.year <= 2011) {
          sumIncluded2016 += calculateGrantedBonusForYear(
              d.year, initBare, defaultRules);
        }
      }
      base2016 = sumIncluded2016;
    }
    double performanceIncentive = base2016 * 0.70;

    // الصح من Excel (مثبت بالبرهان على الحالات المرجعية + القيم المحفوظة في الملف):
    // الوعاء واحد للحوافز الثلاثة وهو AY19 = AX20/0.7، أي base2016 هنا:
    // AX21 = rate×AY19 + S4×AY19، وAX22 = rate×AY19 (تقرير كلود 7764/7799/7835/7871)،
    // واستمارة M56/M57/M58 تعرضها مباشرة (تقرير كلود 8395).
    // القيم المحفوظة في الملف نفسه تشهد: AY19=258 → إثابة 180.6 وطبيعة 180.6 ووقاية 103.2.
    // وعاء الأساس النهائي (finalBare + العلاوات) لا مقابل له في أي معادلة.
    double workNature = calcWorkNature(base2016, workNatureCategory);
    // الحد الإضافي من Excel: التدرج!AX21 = rate×AY19 + S4×AY19.
    workNature += extraWorkNatureFactor * base2016;
    double preventionIncentive = calcPrevention(base2016, workNatureCategory);

    return Form134Summary(
      bareBasic: finalBareBasic,
      grossBasic: finalGrossBasic,
      nonTaxableIncluded: AppFormatters.roundCurrency(nonTaxableTotal),
      taxableIncluded: AppFormatters.roundCurrency(taxableTotal),
      bonus2016to2018: AppFormatters.roundCurrency(bonus2016to2018Total),
      bonus2019toLatest: AppFormatters.roundCurrency(bonus2019toLatestTotal),
      performanceIncentive: AppFormatters.roundCurrency(performanceIncentive),
      workNature: AppFormatters.roundCurrency(workNature),
      preventionIncentive: AppFormatters.roundCurrency(preventionIncentive),
      bonusDetails: bonusDetails,
    );
  }

  static List<BonusRule> normalizeRules(List<BonusRule> raw) {
    final list = <BonusRule>[];
    for (var r in raw) {
      if (r.year == 2017 || r.year == 2018) continue;
      list.add(r);
    }
    final idx2016 = list.indexWhere((r) => r.year == 2016);
    final r2017Special = BonusRule(
      year: 2017,
      name: 'علاوة 2017 خاصة',
      percentage: 0.10,
      minAmount: 65,
      bonusType: 'خاصة',
    );
    final r2017Exceptional = BonusRule(
      year: 2017,
      name: 'علاوة 2017 استثنائية',
      percentage: 0.10,
      minAmount: 65,
      bonusType: 'استثنائية',
    );
    final pRule2018 = BonusRule(
      year: 2018,
      name: 'علاوة 2018',
      percentage: 0.10,
      minAmount: 65,
      bonusType: 'خاصة',
    );
    final tRule2018 = BonusRule(
      year: 2018,
      name: 'علاوة 2018 جدول',
      percentage: 0.0,
      minAmount: 0,
      bonusType: 'جدول',
    );

    if (idx2016 != -1) {
      list.insert(idx2016 + 1, r2017Special);
      list.insert(idx2016 + 2, r2017Exceptional);
      list.insert(idx2016 + 3, pRule2018);
      list.insert(idx2016 + 4, tRule2018);
    } else {
      list.add(r2017Special);
      list.add(r2017Exceptional);
      list.add(pRule2018);
      list.add(tRule2018);
    }
    return list;
  }

  /// دمج القواعد المعطاة مع القواعد الافتراضية للسنوات الناقصة وتطبيعها بالترتيب الزمني الصحيح
  static List<BonusRule> completeAndNormalizeRules(List<BonusRule> baseRules) {
    final defaultRules = getDefaultBonusRules();
    final mergedRules = <BonusRule>[...baseRules];
    for (var def in defaultRules) {
      if (!mergedRules.any((r) => r.year == def.year && r.bonusType == def.bonusType)) {
        mergedRules.add(def);
      }
    }
    mergedRules.sort((a, b) => a.year.compareTo(b.year));
    return normalizeRules(mergedRules);
  }

  static List<BonusRule> getDefaultBonusRules() {
    return default_rules.getDefaultBonusRules();
  }

  static double calcWorkNature(double base, int category) {
    switch (category) {
      case 1:
        return base * 0.90;
      case 2:
        return base * 0.75;
      case 3:
        return base * 0.70;
      case 4:
        return base * 0.90;
      case 5:
        return base * 1.10;
      default:
        return 0;
    }
  }

  static double calcPrevention(double base, int category) {
    switch (category) {
      case 1:
        return base * 0.40;
      case 2:
        return base * 0.40;
      case 3:
        return base * 0.40;
      case 4:
        return base * 0.50;
      case 5:
        return base * 0.60;
      default:
        return 0;
    }
  }
}
