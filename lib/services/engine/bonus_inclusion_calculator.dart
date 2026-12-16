import '../../models/bonus_rule.dart';
import 'engine_events.dart';
import 'job_degree_helper.dart';

double _roundCurrency(double val) => ((val * 100.0) + 0.00001).roundToDouble() / 100.0;

/// حساب قيمة العلاوة المقررة لسنة معينة بناءً على وعاء الحساب (المجرد أو الشامل)
/// [manualBonusSetup]: خانات الإعداد اليدوية لكل سنة (مكافئ عمود AO/L في `اعداد التدرج`).
/// وجود قيمة موجبة لسنة من سنوات الإجبار يفرض القيمة الثابتة حرفياً من Excel:
/// - 2016: `AR33 = IF(AO33>0,65,...)` → 65 (تقرير كلود سطر 6999)
/// - 2017: `AR34 = IF(AO34>0,130,...)` → 130 إجمالي (خاصة+استثنائية) (تقرير كلود سطر 7035)
/// - 2018 الخاصة: `AR35 = IF(AO35>0,65,...)` → 65 (تقرير كلود سطر 7065)
/// - `AR36` (علاوة الجدول) بلا أي حد يدوي — لا تُجبر أبداً.
/// - صفوف `AR37:AR44` (2019 فأعلى) بلا حد `AO` — الإجبار لا يشملها.
double calculateGrantedBonusForYear(int y, double base,
    [List<BonusRule>? bonusRules, Map<int, double>? manualBonusSetup]) {
  final double manual = manualBonusSetup?[y] ?? 0.0;

  // علاوة 2017 و2018 ثابتتان بالصيغة الحرفية (AR34/AR35) بغض النظر عن القواعد المُمرَّرة:
  // AR34 = IF(AO34>0,130, max(130, 20%×base))  و AR35 = IF(AO35>0,65, max(65, 10%×base)).
  // كلتاهما بلا سقف أعلى (الـ130/65 تُقارَن بالوعاء أو بالحد الأدنى، لا بالعلاوة).
  if (y == 2017) {
    if (manual > 0) return 130.0;
    final double half = (base * 0.10 < 65.0) ? 65.0 : base * 0.10;
    return _roundCurrency(half + half);
  }
  if (y == 2018) {
    if (manual > 0) return 65.0;
    double g = _roundCurrency(base * 0.10);
    if (g < 65.0) g = 65.0;
    return g;
  }

  // إذا تم تمرير قواعد العلاوات من قاعدة البيانات، نبحث عن القاعدة المخصصة لهذه السنة
  if (bonusRules != null && bonusRules.isNotEmpty) {
    final matchedRules = bonusRules.where((r) => r.year == y).toList();
    if (matchedRules.isNotEmpty) {
      // إجبار 2016 الكامل: الخلية كلها تُجبر على 65
      if (y == 2016 && manual > 0) return 65.0;
      double total = 0;
      for (var r in matchedRules) {
        double val = _roundCurrency(base * r.percentage);
        if (r.minAmount > 0 && val < r.minAmount) val = r.minAmount;
        if (r.maxAmount != null && r.maxAmount! > 0 && val > r.maxAmount!) {
          val = r.maxAmount!;
        }
        total += val;
      }
      return _roundCurrency(total);
    }
  }

  // في حال عدم وجود القاعدة، نعتمد القواعد التاريخية الافتراضية
  double pct = 0.10;
  if (y == 1987 || y == 1992 || y == 2005 || y == 2017) pct = 0.20;
  if (y == 1988 || y == 1989 || y == 1990 || y == 1991 || y == 2007 || y == 2011 || y == 2012 || y >= 2022) pct = 0.15;
  if (y == 2008) pct = 0.30;
  if (y == 2020) pct = 0.12;
  if (y == 2021) pct = 0.13;

  double val = _roundCurrency(base * pct);
  if (y == 2005 && val < 30.0) val = 30.0;
  if (y == 2006 && val < 36.0) val = 36.0;
  // إجبار 2016 الكامل من Excel: AR33 = IF(AO33>0,65,...)
  if (y == 2016 && manual > 0) return 65.0;
  if (y == 2016) {
    if (val < 65.0) val = 65.0;
    if (val > 120.0) val = 120.0;
  }
  if (y >= 2019 && y <= 2021 && val < 75.0) val = 75.0;
  if (y == 2022 && val < 100.0) val = 100.0;
  if (y == 2023 && val < 125.0) val = 125.0;
  if (y >= 2024 && val < 150.0) val = 150.0;

  return val;
}

/// تاريخ ضم العلاوة الخاصة
/// [include2014And2015]: فتح تجريبي لضم 2014 (2019/07/01) و2015 (2020/07/01)
/// بدل المنع (2099) — التركيبة الكاملة في نقطة يوليو تحتاج تحققاً شِيتياً.
DateTime getBonusInclusionDate(int y, {bool include2014And2015 = false}) {
  if (y <= 2007) return DateTime(y + 5, 7, 1);
  if (y == 2008) return DateTime(2013, 5, 1);
  if (y == 2009 || y == 2010) return DateTime(y + 5, 7, 1);
  if (y == 2011) return DateTime(2016, 4, 1);
  if (y == 2012) return DateTime(2017, 7, 1);
  if (y == 2013) return DateTime(2018, 7, 1);
  // علاوتا 2014 و 2015: المنع افتراضياً (2099) — يطابق الخطوط الحمراء.
  // الفتح التجريبي يعيدهما لنمط المهلة (+5 سنوات) دون المساس بتركيبة نقطة يوليو.
  if (y == 2014 || y == 2015) {
    if (include2014And2015) return DateTime(y + 5, 7, 1);
    return DateTime(2099, 1, 1);
  }
  if (y == 2016) return DateTime(2016, 7, 1);
  if (y == 2017) return DateTime(2017, 7, 1);
  if (y == 2022) return DateTime(2022, 4, 1);
  if (y == 2023) return DateTime(2023, 4, 1);
  if (y == 2024) return DateTime(2024, 3, 1);
  return DateTime(y, 7, 1);
}


class BonusCalcResult {
  final String name;
  final double amount;

  /// علاوة جدول 2018 المضمومة في هذه النقطة (مكافئ `AR36`) — تُملأ فقط في نقطة ضم 2018
  /// حتى تُستخدم نفس القيمة في صف استمارة 134 بلا أي إعادة حساب.
  final double? tableBonus2018;

  /// سبب نتيجة الجدول (للتشخيص: كل الحالات اللي تنزل صفر تبقى ظاهرة).
  final TableBonus2018Reason? tableBonusReason;

  const BonusCalcResult(
    this.name,
    this.amount, {
    this.tableBonus2018,
    this.tableBonusReason,
  });
}

class BonusInclusionCalculator {
  /// حساب العلاوة المضمومة لكل نقطة زمنية بدقة وديناميكية مطابقة لقوانين السكة الحديد
  static BonusCalcResult calculateIncludedBonusForPoint({
    required TimelinePoint point,
    required DateTime hireDate,
    required Map<int, double> preBareHistory,
    required Map<int, double> preGrossHistory,
    required Map<int, double> grantedBonuses,
    required String currentDegree,
    required double currentBare,
    required double currentGross,
    List<BonusRule>? bonusRules,
    // مكافئ G122/N2 في AR36 (جدول 2018):
    // [periodicAtPoint] = الدورية الفعلية بعد السقوف في نفس الصف (لا الدورية الاسمية للدرجة).
    double? periodicAtPoint,
    double? appointmentBasic,
  }) {
    // 1. حركات المعالم الخاصة (ضم 2008 في مايو 2013، وضم 2011 في أبريل 2016)
    if (point.pointType == PointType.bonus2008Inclusion ||
        point.pointType == PointType.bonus2011Inclusion) {
      return _resolveSpecialMilestoneBonus(
        point: point,
        hireDate: hireDate,
        preGrossHistory: preGrossHistory,
        grantedBonuses: grantedBonuses,
        currentGross: currentGross,
      );
    }

    // 2. حركات التبكير الرسمية (أبريل 2022، أبريل 2023، مارس 2024)
    if (point.pointType == PointType.earlyPeriodic ||
        (point.date.year == 2024 && point.date.month == 3 && point.date.day == 1) ||
        ((point.date.year == 2022 || point.date.year == 2023) && point.date.month == 4 && point.date.day == 1)) {
      return _resolveEarlyBonus(
        date: point.date,
        hireDate: hireDate,
        currentGross: currentGross,
      );
    }

    // 3. السنوات الدورية العادية في 1 يوليو
    if (point.date.month == 7 && point.date.day == 1) {
      return _resolveJulyInclusion(
        year: point.date.year,
        hireDate: hireDate,
        grantedBonuses: grantedBonuses,
        currentDegree: currentDegree,
        currentGross: currentGross,
        bonusRules: bonusRules,
        periodicAtPoint: periodicAtPoint,
        appointmentBasic: appointmentBasic,
      );
    }

    return const BonusCalcResult('', 0);
  }

  /// حركات المعالم الخاصة
  static BonusCalcResult _resolveSpecialMilestoneBonus({
    required TimelinePoint point,
    required DateTime hireDate,
    required Map<int, double> preGrossHistory,
    required Map<int, double> grantedBonuses,
    required double currentGross,
  }) {
    if (point.pointType == PointType.bonus2008Inclusion) {
      if (!hireDate.isAfter(DateTime(2013, 5, 1))) {
        final b2008 = grantedBonuses[2008] ??
            (preGrossHistory[2008] != null
                ? preGrossHistory[2008]! * 0.30
                : currentGross * 0.30);
        return BonusCalcResult('علاوة 2008', _roundCurrency(b2008));
      }
      return const BonusCalcResult('', 0);
    }

    if (point.pointType == PointType.bonus2011Inclusion) {
      if (!hireDate.isAfter(DateTime(2016, 4, 1))) {
        final b2011 = grantedBonuses[2011] ??
            (preGrossHistory[2011] != null
                ? preGrossHistory[2011]! * 0.15
                : currentGross * 0.15);
        return BonusCalcResult('علاوة 2011', _roundCurrency(b2011));
      }
      return const BonusCalcResult('', 0);
    }

    return const BonusCalcResult('', 0);
  }

  /// حركات التبكير (2022، 2023، 2024)
  static BonusCalcResult _resolveEarlyBonus({
    required DateTime date,
    required DateTime hireDate,
    required double currentGross,
  }) {
    if (date.year == 2022 && date.month == 4 && date.day == 1) {
      if (!hireDate.isAfter(DateTime(2022, 4, 1))) {
        double b2022 = _roundCurrency(currentGross * 0.15);
        if (b2022 < 100.0) b2022 = 100.0;
        return BonusCalcResult('علاوة 2022', b2022);
      }
      return const BonusCalcResult('', 0);
    }

    if (date.year == 2023 && date.month == 4 && date.day == 1) {
      if (!hireDate.isAfter(DateTime(2023, 4, 1))) {
        double b2023 = _roundCurrency(currentGross * 0.15);
        if (b2023 < 125.0) b2023 = 125.0;
        return BonusCalcResult('علاوة 2023', b2023);
      }
      return const BonusCalcResult('', 0);
    }

    if (date.year == 2024 && date.month == 3 && date.day == 1) {
      if (!hireDate.isAfter(DateTime(2024, 3, 1))) {
        double b2024 = _roundCurrency(currentGross * 0.15);
        if (b2024 < 150.0) b2024 = 150.0;
        return BonusCalcResult('علاوة 2024', b2024);
      }
      return const BonusCalcResult('', 0);
    }

    return const BonusCalcResult('', 0);
  }

  /// حركات 1 يوليو الدورية
  static BonusCalcResult _resolveJulyInclusion({
    required int year,
    required DateTime hireDate,
    required Map<int, double> grantedBonuses,
    required String currentDegree,
    required double currentGross,
    List<BonusRule>? bonusRules,
    double? periodicAtPoint,
    double? appointmentBasic,
  }) {
    // 1. ضم العلاوات السابقة بمهلة 5 سنوات (من 1987 حتى 2010 ما عدا 2008)
    int sourceYear = year - 5;
    if (sourceYear >= 1987 && year <= 2012) {
      if (grantedBonuses.containsKey(sourceYear)) {
        return BonusCalcResult('علاوة $sourceYear', grantedBonuses[sourceYear]!);
      }
    } else if (year == 2013) {
      return const BonusCalcResult('', 0); // ضمت في 2013/05/01
    } else if (year == 2014) {
      if (grantedBonuses.containsKey(2009)) {
        return BonusCalcResult('علاوة 2009', grantedBonuses[2009]!);
      }
    } else if (year == 2015) {
      if (grantedBonuses.containsKey(2010)) {
        return BonusCalcResult('علاوة 2010', grantedBonuses[2010]!);
      }
    } else if (year == 2016) {
      if (!hireDate.isAfter(DateTime(2016, 7, 1))) {
        double b2016 = _roundCurrency(currentGross * 0.10);
        if (b2016 < 65.0) b2016 = 65.0;
        if (b2016 > 120.0) b2016 = 120.0;
        return BonusCalcResult('علاوة 2016', b2016);
      }
    } else if (year == 2017) {
      if (!hireDate.isAfter(DateTime(2017, 7, 1))) {
        final b2012 = grantedBonuses.containsKey(2012) ? grantedBonuses[2012]! : 0.0;
        double b2017Special = _roundCurrency(currentGross * 0.10);
        if (b2017Special < 65.0) b2017Special = 65.0;
        double b2017Exceptional = _roundCurrency(currentGross * 0.10);
        if (b2017Exceptional < 65.0) b2017Exceptional = 65.0;
        final total = _roundCurrency(b2012 + b2017Special + b2017Exceptional);
        return BonusCalcResult('علاوة 2012 + 2017', total);
      }
    } else if (year == 2018) {
      if (!hireDate.isAfter(DateTime(2018, 7, 1))) {
        final b2013 = grantedBonuses.containsKey(2013) ? grantedBonuses[2013]! : 0.0;
        double b2018 = _roundCurrency(currentGross * 0.10);
        if (b2018 < 65.0) b2018 = 65.0;
        // علاوة الجدول: بحث بجدول `prein!X57` (نفس `AX4:AY11`/`AZ8:BB11` في 2026)
        // بمفتاح الدورية الفعلية في هذا الصف ثم مربوط التعيين. لا اعتماد على اسم الدرجة.
        final table = getTableBonus2018Result(
          periodicAtPoint: periodicAtPoint,
          appointmentBasic: appointmentBasic,
        );
        final total = _roundCurrency(b2013 + b2018 + table.amount);
        return BonusCalcResult(
          'علاوة 2013 + 2018 + جدول',
          total,
          tableBonus2018: table.amount,
          tableBonusReason: table.reason,
        );
      }
    } else if (year == 2019) {
      if (!hireDate.isAfter(DateTime(2019, 7, 1))) {
        double b2019 = _roundCurrency(currentGross * 0.10);
        if (b2019 < 75.0) b2019 = 75.0;
        return BonusCalcResult('علاوة 2019', b2019);
      }
    } else if (year == 2020) {
      if (!hireDate.isAfter(DateTime(2020, 7, 1))) {
        double b2020 = _roundCurrency(currentGross * 0.12);
        if (b2020 < 75.0) b2020 = 75.0;
        return BonusCalcResult('علاوة 2020', b2020);
      }
    } else if (year == 2021) {
      if (!hireDate.isAfter(DateTime(2021, 7, 1))) {
        double b2021 = _roundCurrency(currentGross * 0.13);
        if (b2021 < 75.0) b2021 = 75.0;
        return BonusCalcResult('علاوة 2021', b2021);
      }
    } else if (year >= 2025) {
      if (!hireDate.isAfter(DateTime(year, 7, 1))) {
        if (bonusRules != null && bonusRules.isNotEmpty) {
          final rulesForYear = bonusRules.where((r) => r.year == year).toList();
          if (rulesForYear.isNotEmpty) {
            double totalAmount = 0;
            final names = <String>[];
            for (var rule in rulesForYear) {
              double bVal = _roundCurrency(currentGross * rule.percentage);
              if (rule.minAmount > 0 && bVal < rule.minAmount) bVal = rule.minAmount;
              if (rule.maxAmount != null && rule.maxAmount! > 0 && bVal > rule.maxAmount!) {
                bVal = rule.maxAmount!;
              }
              totalAmount += bVal;
              names.add(rule.name.isNotEmpty ? rule.name : 'علاوة $year');
            }
            return BonusCalcResult(names.join(' + '), _roundCurrency(totalAmount));
          }
        }
        double bYear = _roundCurrency(currentGross * 0.15);
        if (bYear < 150.0) bYear = 150.0;
        return BonusCalcResult('علاوة $year', bYear);
      }
    }

    return const BonusCalcResult('', 0);
  }
}
