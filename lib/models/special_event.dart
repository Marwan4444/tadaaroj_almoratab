/// أنواع الأحداث الخاصة
enum EventType {
  hire, // تعيين
  promotion, // ترقية
  incentive, // علاوة تشجيعية (موجب)
  mediumReport, // تقرير وسط (75%)
  poorReport, // تقرير ضعيف (50%)
  deprivation, // حرمان (0%)
  settlement, // تسوية
}

/// حدث خاص (ترقية / تشجيعية / تسوية)
class SpecialEvent {
  final DateTime date;
  final EventType type;
  final double amount; // المبلغ (للتشجيعية أو فرق التسوية)
  final double newGradeValue; // قيمة الدرجة الجديدة (للترقية)
  final double newPeriodicAmount; // المربوط / الدورية الجديدة
  final String degreeName; // اسم الدرجة
  final String note; // ملاحظات
  final bool advanceFirstPeriodic; // تقديم ميعاد أول دورية إلى يوليو التالي للتعيين
  final bool freezeBareBasic; // تجميد الأساسي المجرد حتى أول ترقية أو تشجيعية

  SpecialEvent({
    required this.date,
    required this.type,
    this.amount = 0,
    this.newGradeValue = 0,
    this.newPeriodicAmount = 0,
    this.degreeName = '',
    this.note = '',
    this.advanceFirstPeriodic = false,
    this.freezeBareBasic = false,
  });

  SpecialEvent copyWith({
    DateTime? date,
    EventType? type,
    double? amount,
    double? newGradeValue,
    double? newPeriodicAmount,
    String? degreeName,
    String? note,
    bool? advanceFirstPeriodic,
    bool? freezeBareBasic,
  }) {
    return SpecialEvent(
      date: date ?? this.date,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      newGradeValue: newGradeValue ?? this.newGradeValue,
      newPeriodicAmount: newPeriodicAmount ?? this.newPeriodicAmount,
      degreeName: degreeName ?? this.degreeName,
      note: note ?? this.note,
      advanceFirstPeriodic: advanceFirstPeriodic ?? this.advanceFirstPeriodic,
      freezeBareBasic: freezeBareBasic ?? this.freezeBareBasic,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'type': type.name,
      'amount': amount,
      'newGradeValue': newGradeValue,
      'newPeriodicAmount': newPeriodicAmount,
      'degreeName': degreeName,
      'note': note,
      'advanceFirstPeriodic': advanceFirstPeriodic,
      'freezeBareBasic': freezeBareBasic,
    };
  }

  factory SpecialEvent.fromMap(Map<String, dynamic> map) {
    return SpecialEvent(
      date: map['date'] != null
          ? DateTime.tryParse(map['date'] as String) ?? DateTime.now()
          : DateTime.now(),
      type: EventType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => EventType.promotion,
      ),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      newGradeValue: (map['newGradeValue'] as num?)?.toDouble() ?? 0,
      newPeriodicAmount: (map['newPeriodicAmount'] as num?)?.toDouble() ?? 0,
      degreeName: map['degreeName'] as String? ?? '',
      note: map['note'] as String? ?? '',
      advanceFirstPeriodic: map['advanceFirstPeriodic'] != null
          ? (map['advanceFirstPeriodic'] as bool? ?? false)
          : false,
      freezeBareBasic: map['freezeBareBasic'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpecialEvent &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          type == other.type &&
          amount == other.amount &&
          newGradeValue == other.newGradeValue &&
          newPeriodicAmount == other.newPeriodicAmount &&
          degreeName == other.degreeName &&
          note == other.note &&
          advanceFirstPeriodic == other.advanceFirstPeriodic &&
          freezeBareBasic == other.freezeBareBasic;

  @override
  int get hashCode =>
      date.hashCode ^
      type.hashCode ^
      amount.hashCode ^
      newGradeValue.hashCode ^
      newPeriodicAmount.hashCode ^
      degreeName.hashCode ^
      note.hashCode ^
      advanceFirstPeriodic.hashCode ^
      freezeBareBasic.hashCode;
}
