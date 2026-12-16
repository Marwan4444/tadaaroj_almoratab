class BonusRule {
  final int year;
  final String name;
  final double percentage;
  final double minAmount;
  final double? maxAmount;
  final String bonusType;

  BonusRule({
    required this.year,
    required this.name,
    required this.percentage,
    required this.minAmount,
    this.maxAmount,
    required this.bonusType,
  });

  factory BonusRule.fromMap(Map<String, dynamic> map) {
    return BonusRule(
      year: (map['year'] as num).toInt(),
      name: map['name'] as String,
      percentage: (map['percentage'] as num).toDouble(),
      minAmount: (map['min_amount'] as num).toDouble(),
      maxAmount: map['max_amount'] != null ? (map['max_amount'] as num).toDouble() : null,
      bonusType: map['bonus_type'] as String? ?? 'خاصة',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'year': year,
      'name': name,
      'percentage': percentage,
      'min_amount': minAmount,
      'max_amount': maxAmount,
      'bonus_type': bonusType,
    };
  }
}
