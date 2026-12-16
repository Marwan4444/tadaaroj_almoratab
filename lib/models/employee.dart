class Employee {
  final int sapId;
  final String name;
  final String? hireDate;
  final String? birthDate;
  final String? region;
  final String? sector;
  final String? jobTitle;

  Employee({
    required this.sapId,
    required this.name,
    this.hireDate,
    this.birthDate,
    this.region,
    this.sector,
    this.jobTitle,
  });

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      sapId: (map['sap_id'] as num).toInt(),
      name: map['name'] as String? ?? '',
      hireDate: map['hire_date'] as String?,
      birthDate: map['birth_date'] as String?,
      region: map['region'] as String?,
      sector: map['sector'] as String?,
      jobTitle: map['job_title'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sap_id': sapId,
      'name': name,
      'hire_date': hireDate,
      'birth_date': birthDate,
      'region': region,
      'sector': sector,
      'job_title': jobTitle,
    };
  }

  Employee copyWith({
    int? sapId,
    String? name,
    String? hireDate,
    String? birthDate,
    String? region,
    String? sector,
    String? jobTitle,
  }) {
    return Employee(
      sapId: sapId ?? this.sapId,
      name: name ?? this.name,
      hireDate: hireDate ?? this.hireDate,
      birthDate: birthDate ?? this.birthDate,
      region: region ?? this.region,
      sector: sector ?? this.sector,
      jobTitle: jobTitle ?? this.jobTitle,
    );
  }

  /// دالة مساعدة لتحليل التواريخ بصيغها المختلفة (YYYY-MM-DD أو YYYY/MM/DD أو DD/MM/YYYY)
  static DateTime? tryParseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.trim() == '-') return null;
    final trimmed = raw.trim();
    final direct = DateTime.tryParse(trimmed);
    if (direct != null) return direct;

    final parts = trimmed.split(RegExp(r'[-/.]'));
    if (parts.length == 3) {
      final p0 = int.tryParse(parts[0]);
      final p1 = int.tryParse(parts[1]);
      final p2 = int.tryParse(parts[2]);
      if (p0 != null && p1 != null && p2 != null) {
        if (parts[0].length == 4) {
          return DateTime(p0, p1, p2);
        } else if (parts[2].length == 4) {
          return DateTime(p2, p1, p0);
        }
      }
    }
    return null;
  }

  /// تاريخ التعيين ككائن DateTime جاهز ومحلل
  DateTime? get parsedHireDate => tryParseDate(hireDate);

  /// تاريخ الميلاد ككائن DateTime جاهز ومحلل
  DateTime? get parsedBirthDate => tryParseDate(birthDate);
}
