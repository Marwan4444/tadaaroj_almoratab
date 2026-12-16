/// Represents a single step/event in the salary progression timeline matching Excel
class ProgressionEntry {
  final DateTime date;
  final String eventType; // تعيين, دورية, ترقية, تشجيعية, تسوية
  final String? degreeName; // الدرجة الوظيفية
  final double bareBasic; // الأساسي المجرد
  final double periodicAmount; // العلاوة الدورية
  final double incentiveAmount; // العلاوة التشجيعية
  final double promotionGrade; // فرق الدرجة عند الترقية
  final double settlementAmount; // مبلغ التسوية
  final double includedBonusAmount; // العلاوة الخاصة المضمومة
  final String includedBonusName; // بيان العلاوة الخاصة المضمومة (مثل: علاوة 1987)
  final double cumulativeBasic; // الأساسي الشامل المتراكم
  final String note; // ملاحظات / بيان الحركة

  ProgressionEntry({
    required this.date,
    required this.eventType,
    this.degreeName,
    this.bareBasic = 0,
    this.periodicAmount = 0,
    this.incentiveAmount = 0,
    this.promotionGrade = 0,
    this.settlementAmount = 0,
    this.includedBonusAmount = 0,
    this.includedBonusName = '',
    this.cumulativeBasic = 0,
    this.note = '',
  });
}

/// Summary result for Form 134 (استمارة 134)
class Form134Summary {
  final double bareBasic; // الأساسي المجرد (أقصى أساسي مجرد)
  final double grossBasic; // الأساسي الشامل المضموم (2026)
  final double nonTaxableIncluded; // علاوات ممضمومة غير خاضعة (1987-2015)
  final double taxableIncluded; // علاوات ممضمومة خاضعة
  final double bonus2016to2018; // علاوة 2016 + 2017 + 2018
  final double bonus2019toLatest; // علاوة 2019 حتى آخر سنة
  final double performanceIncentive; // حافز الإثابة
  final double workNature; // طبيعة العمل
  final double preventionIncentive; // حافز الوقاية
  final List<BonusDetail> bonusDetails; // تفاصيل العلاوات

  Form134Summary({
    required this.bareBasic,
    this.grossBasic = 0,
    required this.nonTaxableIncluded,
    required this.taxableIncluded,
    required this.bonus2016to2018,
    required this.bonus2019toLatest,
    required this.performanceIncentive,
    required this.workNature,
    required this.preventionIncentive,
    required this.bonusDetails,
  });
}

/// Detail of each bonus year for the side table in Form 134
class BonusDetail {
  final int year;
  final String name;
  final double percentage;
  final double minAmount;
  final double maxAmount;
  final double calculatedAmount;
  final String note; // بحد ادنى xxx

  BonusDetail({
    required this.year,
    required this.name,
    required this.percentage,
    required this.minAmount,
    this.maxAmount = 0,
    required this.calculatedAmount,
    required this.note,
  });
}

/// Full calculation result
class CalculationResult {
  final List<ProgressionEntry> progressionEntries;
  final Form134Summary form134;

  CalculationResult({
    required this.progressionEntries,
    required this.form134,
  });
}
