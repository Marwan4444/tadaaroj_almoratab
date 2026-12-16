final RegExp _arabicAlefRegex = RegExp(r'[أإآ]');
final RegExp _whitespaceRegex = RegExp(r'[\s\u00A0\u200B\uFEFF]+');

/// دالة توحيد وتطبيع النصوص العربية للبحث والمقارنة بدون حساسية للهمزات والتاء المربوطة
String normalizeArabic(String text) {
  if (text.isEmpty) return text;
  return text
      .replaceAll(_arabicAlefRegex, 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(_whitespaceRegex, '')
      .trim();
}

/// جدول علاوة 2018 المقطوعة — مستخرج من ثلاثة مصادر متطابقة:
/// 1) ملف 2026: `AR36 = IFERROR(IF(G122=0,VLOOKUP(N2,AZ8:BB11,3),VLOOKUP(G122,AX4:AY11,2)),0)`
///    مع الجدولين `AX4:AY11` و `AZ8:BB11`.
/// 2) ملف 2024 (`prein!X57` ← `اعداد التدرج!B215`): نفس الخريطة نصاً:
///    1.5→6، 2→5، 3→4، 4→3، 5→2، 6→كبير، 10→كبير، وبديل بالمربوط 40→5، 37.5→6، 45→4، 58→3.
/// 3) حالتان مرجعيتان (إحداهما تعيين 1986 بتراكمي 2018 = 1418.19 أي جدول = 0).
///
/// المفتاح = الدورية الفعلية بعد السقوف (مكافئ `G122`) بالسنتيم لتفادي فروق الفاصلة العائمة.
/// مطابقة تامة فقط؛ أي قيمة غائبة ← 0. `6.25` (ممتازة) غائبة عن الجدول قصداً ← 0.
final Map<int, double> kTableBonusByPeriodicCents = {
  1000: 180.0, // 10 — دورية السقف فوق 222.5
  600: 180.0, // 6 — مدير عام / عالية
  500: 190.0, // 5 — الأولى / الثانية
  400: 190.0, // 4 — الثالثة
  300: 200.0, // 3 — الرابعة
  200: 200.0, // 2 — الخامسة
  150: 200.0, // 1.5 — السادسة
};

/// جدول `N2` (مربوط التعيين) — يُستخدم فقط عند انعدام الدورية في صف 2018 (`G122=0`).
final Map<int, double> kTableBonusByAppointmentBasicCents = {
  5800: 190.0, // 58 — الثالثة
  4500: 200.0, // 45 — الرابعة
  4000: 200.0, // 40 — الخامسة
  3750: 200.0, // 37.5 — السادسة
};

/// سبب نتيجة علاوة الجدول — لتشخيص حالات الصفر بدل الإخفاء الصامت (`IFERROR`).
enum TableBonus2018Reason {
  matchedPeriodic,
  matchedAppointmentBasic,
  noMatchPeriodic,
  noMatchAppointmentBasic,
  noInput,
}

class TableBonus2018Result {
  final double amount;
  final TableBonus2018Reason reason;
  final double? periodicAtPoint;

  const TableBonus2018Result(this.amount, this.reason,
      {this.periodicAtPoint});
}

int _toCents(double value) => (value * 100.0).round();

/// علاوة جدول 2018 — بحث جدولي صرف بدون أي اعتماد على اسم الدرجة.
///
/// القاعدة: الدورية الفعلية في صف 2018 (`G122`) أولاً؛ فإن كانت صفراً نبحث بمربوط
/// التعيين (`N2`). المطابقة تامة في الحالتين، وأي فشل يعطي صفراً (مكافئ `IFERROR`).
TableBonus2018Result getTableBonus2018Result({
  double? periodicAtPoint,
  double? appointmentBasic,
}) {
  final periodic = periodicAtPoint;
  if (periodic != null && periodic > 0) {
    final amount = kTableBonusByPeriodicCents[_toCents(periodic)];
    if (amount != null) {
      return TableBonus2018Result(amount, TableBonus2018Reason.matchedPeriodic,
          periodicAtPoint: periodic);
    }
    return TableBonus2018Result(
        0.0, TableBonus2018Reason.noMatchPeriodic,
        periodicAtPoint: periodic);
  }

  final basic = appointmentBasic;
  if (basic != null && basic > 0) {
    final amount = kTableBonusByAppointmentBasicCents[_toCents(basic)];
    if (amount != null) {
      return TableBonus2018Result(
          amount, TableBonus2018Reason.matchedAppointmentBasic,
          periodicAtPoint: periodic);
    }
    return TableBonus2018Result(
        0.0, TableBonus2018Reason.noMatchAppointmentBasic,
        periodicAtPoint: periodic);
  }

  return TableBonus2018Result(0.0, TableBonus2018Reason.noInput,
      periodicAtPoint: periodic);
}

/// القيمة فقط (مكافئ `AR36`) — انظر [getTableBonus2018Result] للسبب.
double getTableBonus2018Amount({
  double? periodicAtPoint,
  double? appointmentBasic,
}) =>
    getTableBonus2018Result(
      periodicAtPoint: periodicAtPoint,
      appointmentBasic: appointmentBasic,
    ).amount;

/// نتيجة تسوية العلاوة الدورية طبقاً لسقف الدرجة الوظيفية
class PeriodicCapResult {
  final double periodicAmount;
  final double grossPeriodicAmount;

  const PeriodicCapResult({
    required this.periodicAmount,
    required this.grossPeriodicAmount,
  });
}

/// درجات الوظيفية وقيمها وربط المربوط بالدورية والتشجيعية طبقاً للائحة وملف الإكسل
class JobDegreeInfo {
  final int code; // كود الدرجة بالأرقام
  final String name;
  final double defaultPeriodic; // العلاوة الدورية / فئة العلاوة التشجيعية
  final double defaultInitial; // المربوط

  const JobDegreeInfo({
    required this.code,
    required this.name,
    required this.defaultPeriodic,
    required this.defaultInitial,
  });

  /// خريطة كاش للدرجات بالاسم المطبّع مسبقاً لتفادي التكرار وتسريع البحث O(1)
  static final Map<String, JobDegreeInfo> _normalizedDegreesCache = {
    for (var deg in kJobDegrees) normalizeArabic(deg.name): deg,
  };

  /// البحث عن الدرجة المناسبة بناءً على قيمة المربوط المدخل
  static JobDegreeInfo findByInitial(double initial) {
    if (initial < 39) {
      return kJobDegrees[0]; // السادسة (37.5)
    } else if (initial < 43) {
      return kJobDegrees[1]; // الخامسة (40.0)
    } else if (initial < 55) {
      return kJobDegrees[2]; // الرابعة (45.0)
    } else if (initial < 75) {
      return kJobDegrees[3]; // الثالثة (58.0)
    } else if (initial < 88) {
      return kJobDegrees[4]; // الثانية (80.0)
    } else if (initial < 110) {
      return kJobDegrees[5]; // الأولى (95.0)
    } else if (initial < 135) {
      return kJobDegrees[6]; // مدير عام (120.0)
    } else {
      return kJobDegrees[7]; // ممتازة (150.0)
    }
  }

  /// البحث عن الدرجة بالاسم مع التطبيع العربي وكاش O(1)
  static JobDegreeInfo findByName(String name) {
    final norm = normalizeArabic(name);
    final exact = _normalizedDegreesCache[norm];
    if (exact != null) return exact;

    // بحث جزئي إن لم يتطابق الاسم بالكامل
    for (final entry in _normalizedDegreesCache.entries) {
      if (entry.key.contains(norm) || norm.contains(entry.key)) {
        return entry.value;
      }
    }
    return kJobDegrees[1]; // افتراضي الخامسة
  }

  /// الحصول على الدرجة الأعلى التالية مباشرة للترقية
  static JobDegreeInfo getNextDegree(String currentDegreeName) {
    final current = findByName(currentDegreeName);
    final currentIndex = kJobDegrees.indexWhere((d) => d.code == current.code);
    if (currentIndex != -1 && currentIndex + 1 < kJobDegrees.length) {
      return kJobDegrees[currentIndex + 1];
    }
    return current;
  }

  /// حساب سقف العلاوة الدورية للدرجة الأولى ومدير عام طبقاً للائحة
  static PeriodicCapResult adjustPeriodicForCaps({
    required String degreeName,
    required double runningBareBasic,
    required double periodicAmt,
    required double otherIncrements, // promGrade + incAmt + settlAmt
    required bool isPeriodic,
  }) {
    final normDeg = normalizeArabic(degreeName);
    double adjustedPeriodic = periodicAmt;
    double adjustedGrossPeriodic = periodicAmt;

    // سقف الدرجة الأولى: 218.0
    if (normDeg.contains('اول')) {
      final totalProjected = runningBareBasic + periodicAmt + otherIncrements;
      if (totalProjected > 218.0) {
        double maxAllowed = 218.0 - (runningBareBasic + otherIncrements);
        if (maxAllowed < 0) maxAllowed = 0;
        adjustedPeriodic = maxAllowed;
        adjustedGrossPeriodic = maxAllowed;
      }
    } else if (normDeg.contains('مدير') ||
        normDeg.contains('عليا') ||
        normDeg.contains('عاليه')) {
      // سقف مدير عام / عالية: 222.5 ثم 10 ج.م سنوياً حتى 272.5
      if (runningBareBasic >= 222.5 && isPeriodic) {
        if (runningBareBasic < 272.5) {
          adjustedPeriodic = 10.0;
          adjustedGrossPeriodic = 10.0;
        } else {
          adjustedPeriodic = 0.0;
          adjustedGrossPeriodic = 0.0;
        }
      } else {
        const double directorCap = 222.5;
        final totalProjected = runningBareBasic + periodicAmt + otherIncrements;
        if (totalProjected > directorCap) {
          double maxAllowed = directorCap - (runningBareBasic + otherIncrements);
          if (maxAllowed < 0) maxAllowed = 0;
          adjustedPeriodic = maxAllowed;
          adjustedGrossPeriodic = maxAllowed;
        }
      }
    }

    return PeriodicCapResult(
      periodicAmount: adjustedPeriodic,
      grossPeriodicAmount: adjustedGrossPeriodic,
    );
  }

  /// تطبيق سقف الأمان النهائي للمجرد
  /// [firstDegreeCapBonusApplied] يحدد ما إذا كان قد تم تطبيق علاوة 4.5 للدرجة الأولى بعد 4 سنوات من الوصول لسقف 218
  static double applyBareBasicCap(String degreeName, double bareBasic,
      {bool firstDegreeCapBonusApplied = false}) {
    final normDeg = normalizeArabic(degreeName);
    if (normDeg.contains('اول')) {
      final cap = firstDegreeCapBonusApplied ? 222.5 : 218.0;
      if (bareBasic > cap) return cap;
    }
    if ((normDeg.contains('مدير') ||
            normDeg.contains('عليا') ||
            normDeg.contains('عاليه')) &&
        bareBasic > 272.5) {
      return 272.5;
    }
    return bareBasic;
  }
}

const List<JobDegreeInfo> kJobDegrees = [
  JobDegreeInfo(
      code: 6,
      name: 'السادسة',
      defaultPeriodic: 1.5,
      defaultInitial: 37.5),
  JobDegreeInfo(
      code: 5,
      name: 'الخامسة',
      defaultPeriodic: 2.0,
      defaultInitial: 40),
  JobDegreeInfo(
      code: 4,
      name: 'الرابعة',
      defaultPeriodic: 3.0,
      defaultInitial: 45),
  JobDegreeInfo(
      code: 3,
      name: 'الثالثة',
      defaultPeriodic: 4.0,
      defaultInitial: 58),
  JobDegreeInfo(
      code: 2,
      name: 'الثانية',
      defaultPeriodic: 5.0,
      defaultInitial: 80),
  JobDegreeInfo(
      code: 1,
      name: 'الأولى',
      defaultPeriodic: 5.0,
      defaultInitial: 95),
  JobDegreeInfo(
      code: 0,
      name: 'مدير عام / عالية / عليا',
      defaultPeriodic: 6.0,
      defaultInitial: 120),
  JobDegreeInfo(
      code: -1,
      name: 'ممتازة',
      defaultPeriodic: 6.25,
      defaultInitial: 150),
];
