import 'engine_events.dart';

/// مواصفة للنقاط الزمنية في السنوات ذات القوانين الاستثنائية
class SpecialYearMilestone {
  final int month;
  final int day;
  final PointType pointType;
  final bool isPeriodic;

  const SpecialYearMilestone({
    required this.month,
    required this.day,
    required this.pointType,
    required this.isPeriodic,
  });
}

/// جدول التواريخ والنقاط الاستثنائية للسنوات
/// يمكن إضافة أي سنة قانونية جديدة هنا بسطر واحد دون المساس بمنطق المحرك
const Map<int, List<SpecialYearMilestone>> kSpecialMilestones = {
  2013: [
    SpecialYearMilestone(month: 5, day: 1, pointType: PointType.bonus2008Inclusion, isPeriodic: false),
    SpecialYearMilestone(month: 7, day: 1, pointType: PointType.standardJuly, isPeriodic: true),
  ],
  2016: [
    SpecialYearMilestone(month: 4, day: 1, pointType: PointType.bonus2011Inclusion, isPeriodic: false),
    SpecialYearMilestone(month: 7, day: 1, pointType: PointType.standardJuly, isPeriodic: true),
  ],
  2022: [
    SpecialYearMilestone(month: 4, day: 1, pointType: PointType.earlyPeriodic, isPeriodic: true),
    SpecialYearMilestone(month: 7, day: 1, pointType: PointType.julyFixed, isPeriodic: false),
  ],
  2023: [
    SpecialYearMilestone(month: 4, day: 1, pointType: PointType.earlyPeriodic, isPeriodic: true),
    SpecialYearMilestone(month: 7, day: 1, pointType: PointType.julyFixed, isPeriodic: false),
  ],
  2024: [
    SpecialYearMilestone(month: 3, day: 1, pointType: PointType.earlyPeriodic, isPeriodic: true),
    SpecialYearMilestone(month: 7, day: 1, pointType: PointType.julyFixed, isPeriodic: false),
  ],
};

class TimelineBuilder {
  static int _dateKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  /// هل التعيين بعد أول يوليو (النصف الثاني من السنة)؟
  /// يطابق حد قاعدة سنة أول دورية: (قبل يوليو أو 1 يوليو → +1) مقابل (بعد 1 يوليو → +2)
  static bool _hiredAfterJuly1(DateTime hireDate) =>
      hireDate.month > 7 || (hireDate.month == 7 && hireDate.day > 1);

  /// بناء قائمة النقاط الزمنية للتدرج من تاريخ التعيين وحتى آخر سنة
  static List<TimelinePoint> buildTimeline({
    required DateTime hireDate,
    required int firstPeriodicYear,
    required int lastYear,
    required List<SpecialEvent> events,
  }) {
    // استخدام Map بمفتاح رقمي لتسريع البحث والدمج إلى O(1)
    final pointsByDateKey = <int, TimelinePoint>{};

    void addPoint(DateTime date, bool isPeriodic, PointType type) {
      final key = _dateKey(date);
      pointsByDateKey.putIfAbsent(
        key,
        () => TimelinePoint(date: date, isPeriodic: isPeriodic, pointType: type),
      );
    }

    // إضافة السنوات الدورية والتواريخ الرسمية الخاصة بالتبكير من سنة التعيين وحتى آخر سنة
    for (int y = hireDate.year; y <= lastYear; y++) {
      final milestones = kSpecialMilestones[y];

      if (milestones != null) {
        for (final m in milestones) {
          final date = DateTime(y, m.month, m.day);
          if (!date.isBefore(hireDate)) {
            // نقاط التبكير (أبريل/مارس) لا مقابل لها في معادلات Excel —
            // الـ 5987 معادلة كلها على صفوف يوليو (تقريرا formulas_report_claude
            // و formulas_report_opencode: لا يوجد أي تاريخ أبريل/مارس/مايو في أي
            // معادلة)، وهي ضغط engine لنقطة يوليو (علاوة السنة + دوريتها).
            // لذلك السنة الحدية (y == firstPeriodicYear) لا تحمل دورية في نقطة
            // التبكير إلا لمن عُين بعد أول يوليو. مثبت بالخطوط الحمراء:
            // - حالة تعيين 2021/01/04: 2022/04/01 مجرد 78 بلا دورية
            // - حالة تعيين 2021/09/30: 2022/04/01 مجرد 78، و2023/04/01 أول
            //   دورية مجرد 82
            // - حالة قديمة: 2022/04/01 دورية +5 (مجرد 119)
            // - حالة تعيين 1987/02/28: دورية يوليو 1988 قائمة
            // نقاط يوليو والمعالم الأخرى تبقى على قاعدة (y >= firstPeriodicYear).
            final bool yearEligible;
            if (m.pointType == PointType.earlyPeriodic) {
              yearEligible = (y > firstPeriodicYear) ||
                  (y == firstPeriodicYear && _hiredAfterJuly1(hireDate));
            } else {
              yearEligible = (y >= firstPeriodicYear);
            }
            addPoint(
              date,
              m.isPeriodic && yearEligible,
              m.pointType,
            );
          }
        }
      } else {
        final julyDate = DateTime(y, 7, 1);
        if (!julyDate.isBefore(hireDate) && julyDate != hireDate) {
          final isPeriodic = y >= firstPeriodicYear;
          addPoint(
            julyDate,
            isPeriodic,
            isPeriodic ? PointType.standardJuly : PointType.julyFixed,
          );
        }
      }
    }

    // دمج الأحداث الخاصة بسرعة O(1) لكل حدث
    for (var ev in events) {
      final key = _dateKey(ev.date);
      final existing = pointsByDateKey[key];

      if (existing != null) {
        existing.events.add(ev);
      } else {
        pointsByDateKey[key] = TimelinePoint(
          date: ev.date,
          isPeriodic: false,
          pointType: PointType.customEvent,
          events: [ev],
        );
      }
    }

    // ترتيب النقاط الزمنية مرة واحدة فقط
    final timelinePoints = pointsByDateKey.values.toList();
    timelinePoints.sort((a, b) => a.date.compareTo(b.date));

    return timelinePoints;
  }
}
