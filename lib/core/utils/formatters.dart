import 'package:intl/intl.dart';

abstract class AppFormatters {
  static final _numberFormat = NumberFormat('#,##0', 'ar');

  /// تحويل الأرقام الإنجليزية في النص أو الرقم إلى أرقام عربية مشرقية (٠-٩) مع تحويل العلامة العشرية إلى فاصلة (,)
  static String toArabicDigits(dynamic input, {bool convertDecimalPoint = true}) {
    if (input == null) return '';
    String str = input.toString();
    if (convertDecimalPoint) {
      str = str.replaceAllMapped(
        RegExp(r'([0-9٠-٩])\.([0-9٠-٩])'),
        (m) => '${m[1]},${m[2]}',
      );
    }
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    for (int i = 0; i < english.length; i++) {
      str = str.replaceAll(english[i], arabic[i]);
    }
    return str;
  }

  /// التقريب المالي الثنائي بدقة محاسبية لمنع فروق الفاصلة العائمة
  static double roundCurrency(double val) =>
      ((val * 100.0) + 0.00001).roundToDouble() / 100.0;

  static String formatCurrency(double? amount, {String unit = 'ج'}) {
    if (amount == null) return '-';
    return '${amount.toStringAsFixed(2)} $unit';
  }

  static String formatDecimal(double? amount, [int decimals = 2]) {
    if (amount == null) return '-';
    return amount.toStringAsFixed(decimals);
  }

  static String formatInteger(num? number) {
    if (number == null) return '-';
    return _numberFormat.format(number);
  }

  static String formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.trim() == '-') return '-';
    final trimmed = raw.trim();
    try {
      final dt = DateTime.tryParse(trimmed);
      if (dt != null) {
        return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}';
      }
      final parts = trimmed.split(RegExp(r'[-/.]'));
      if (parts.length == 3) {
        if (parts[0].length == 4) {
          return '${parts[0]}/${parts[1].padLeft(2, '0')}/${parts[2].padLeft(2, '0')}';
        } else if (parts[2].length == 4) {
          return '${parts[2]}/${parts[1].padLeft(2, '0')}/${parts[0].padLeft(2, '0')}';
        }
      }
    } catch (_) {}
    return trimmed;
  }

  static String calculateServiceYears(String? hireDateStr) {
    if (hireDateStr == null || hireDateStr.trim().isEmpty) return '-';
    try {
      final hire = DateTime.parse(hireDateStr);
      final now = DateTime.now();
      int years = now.year - hire.year;
      int months = now.month - hire.month;
      if (now.day < hire.day) months--;
      if (months < 0) {
        years--;
        months += 12;
      }
      if (years > 0) {
        return months > 0 ? 'مدة الخدمة: $years سنة و $months شهر' : 'مدة الخدمة: $years سنة';
      }
      return months > 0 ? 'مدة الخدمة: $months شهر' : 'مدة الخدمة: أقل من شهر';
    } catch (_) {
      return '-';
    }
  }

  static String calculateAge(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.trim().isEmpty) return '-';
    try {
      final birth = DateTime.parse(birthDateStr);
      final now = DateTime.now();
      int age = now.year - birth.year;
      if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) {
        age--;
      }
      return age > 0 ? '$age سنة' : '-';
    } catch (_) {
      return '-';
    }
  }

  static String calculateRetirementDate(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.trim().isEmpty) return '-';
    try {
      final birth = DateTime.parse(birthDateStr);
      final retDate = DateTime(birth.year + 60, birth.month, birth.day);
      return '${retDate.year}/${retDate.month.toString().padLeft(2, '0')}/${retDate.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return '-';
    }
  }

  static String calculateRemainingToPension(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.trim().isEmpty) return '-';
    try {
      final birth = DateTime.parse(birthDateStr);
      final retirementDate = DateTime(birth.year + 60, birth.month, birth.day);
      final now = DateTime.now();
      if (now.isAfter(retirementDate)) return 'بلغ سن المعاش القانوني';
      final diffDays = retirementDate.difference(now).inDays;
      final years = diffDays ~/ 365;
      final months = (diffDays % 365) ~/ 30;
      if (years > 0) {
        return months > 0 ? 'متبقي للمعاش: $years سنة و $months شهر' : 'متبقي للمعاش: $years سنة';
      }
      return 'متبقي للمعاش: $months شهر';
    } catch (_) {
      return '-';
    }
  }

  static String workCategoryLabel(int cat) {
    switch (cat) {
      case 1: return 'مهندسين';
      case 2: return 'إداريين';
      case 3: return 'عمال';
      case 4: return 'تشغيل';
      case 5: return 'سائقين';
      default: return '';
    }
  }
}
