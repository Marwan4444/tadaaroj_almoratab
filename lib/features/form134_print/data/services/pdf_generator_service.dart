import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../models/employee.dart';
import '../../../../models/calculation_models.dart';

class PdfGeneratorService {
  // Static in-memory cache to prevent decoding TTF fonts on every render
  static pw.Font? _cachedFont;
  static pw.Font? _cachedBoldFont;
  static pw.MemoryImage? _cachedLogo;

  /// Preload & cache font and logo assets in memory
  static Future<void> preloadAssets() async {
    try {
      if (_cachedFont != null && _cachedBoldFont != null && _cachedLogo != null) return;
      final results = await Future.wait([
        rootBundle.load(AppAssets.fontTahoma),
        rootBundle.load(AppAssets.fontTahomaBold),
        rootBundle.load(AppAssets.railwayLogo),
      ]);

      _cachedFont ??= pw.Font.ttf(results[0]);
      _cachedBoldFont ??= pw.Font.ttf(results[1]);
      _cachedLogo ??= pw.MemoryImage(results[2].buffer.asUint8List());
    } catch (_) {}
  }

  static Future<Uint8List> generateForm134Pdf({
    required Employee employee,
    required CalculationResult result,
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    // Ensure assets are loaded into memory cache
    await preloadAssets();

    if (_cachedFont == null || _cachedBoldFont == null || _cachedLogo == null) {
      throw StateError('تعذر تحميل خطوط الطباعة أو شعار السكة. أعد تشغيل التطبيق وحاول مرة أخرى.');
    }

    final font = _cachedFont!;
    final boldFont = _cachedBoldFont!;
    final logoImage = _cachedLogo!;

    final pdf = pw.Document();
    final form = result.form134;
    final entries = result.progressionEntries;

    final int entryCount = entries.length;

    // حساب إعدادات تكبير وتوضيح الأرقام والنصوص في كامل الاستمارة ديناميكياً لتناسب صفحة واحدة A4 دائماً
    final double progCellFontSize;
    final double progHeaderFontSize;
    final double progVerticalPadding;

    final double bonusCellFontSize;
    final double bonusHeaderFontSize;
    final double bonusVerticalPadding;

    final double summaryRowPadding;
    final double summaryFontSize;
    final double summarySubFontSize;
    final double spaceBetweenBonusAndSummary;
    final double signatureTopMargin;
    final double signatureBottomSpace;
    final double logoHeight;
    final double headerSpacing;

    if (entryCount <= 32) {
      progCellFontSize = 8.2;
      progHeaderFontSize = 8.8;
      progVerticalPadding = 1.6;

      bonusCellFontSize = 6.8;
      bonusHeaderFontSize = 7.4;
      bonusVerticalPadding = 0.65;

      summaryRowPadding = 1.5;
      summaryFontSize = 9.0;
      summarySubFontSize = 8.0;
      spaceBetweenBonusAndSummary = 4.5;
      signatureTopMargin = 8.0;
      signatureBottomSpace = 18.0;
      logoHeight = 48.0;
      headerSpacing = 3.0;
    } else if (entryCount <= 42) {
      progCellFontSize = 7.5;
      progHeaderFontSize = 8.0;
      progVerticalPadding = 1.2;

      bonusCellFontSize = 6.4;
      bonusHeaderFontSize = 7.0;
      bonusVerticalPadding = 0.55;

      summaryRowPadding = 1.3;
      summaryFontSize = 8.5;
      summarySubFontSize = 7.5;
      spaceBetweenBonusAndSummary = 4.0;
      signatureTopMargin = 6.0;
      signatureBottomSpace = 14.0;
      logoHeight = 44.0;
      headerSpacing = 2.5;
    } else if (entryCount <= 50) {
      progCellFontSize = 6.8;
      progHeaderFontSize = 7.4;
      progVerticalPadding = 0.75;

      bonusCellFontSize = 6.0;
      bonusHeaderFontSize = 6.6;
      bonusVerticalPadding = 0.4;

      summaryRowPadding = 1.0;
      summaryFontSize = 8.0;
      summarySubFontSize = 7.0;
      spaceBetweenBonusAndSummary = 3.0;
      signatureTopMargin = 4.5;
      signatureBottomSpace = 10.0;
      logoHeight = 40.0;
      headerSpacing = 2.0;
    } else if (entryCount <= 60) {
      progCellFontSize = 6.0;
      progHeaderFontSize = 6.6;
      progVerticalPadding = 0.38;

      bonusCellFontSize = 5.6;
      bonusHeaderFontSize = 6.2;
      bonusVerticalPadding = 0.22;

      summaryRowPadding = 0.8;
      summaryFontSize = 7.5;
      summarySubFontSize = 6.5;
      spaceBetweenBonusAndSummary = 2.5;
      signatureTopMargin = 3.0;
      signatureBottomSpace = 6.0;
      logoHeight = 36.0;
      headerSpacing = 1.5;
    } else {
      // 61+ حركات خاصة وتاريخ قديم جداً
      progCellFontSize = 5.4;
      progHeaderFontSize = 6.0;
      progVerticalPadding = 0.2;

      bonusCellFontSize = 5.2;
      bonusHeaderFontSize = 5.8;
      bonusVerticalPadding = 0.12;

      summaryRowPadding = 0.55;
      summaryFontSize = 7.0;
      summarySubFontSize = 6.0;
      spaceBetweenBonusAndSummary = 1.8;
      signatureTopMargin = 2.2;
      signatureBottomSpace = 4.0;
      logoHeight = 32.0;
      headerSpacing = 1.2;
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context ctx) {
          final now = DateTime.now();
          final printDateStr =
              '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // الشريط العلوي للتوثيق والتدقيق الإلكتروني (Top Audit Bar)
                  pw.Container(
                    padding:
                        const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    margin: const pw.EdgeInsets.only(bottom: 3),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'تم استخراج هذا البيان إلكترونياً عبر منظومة تدرج المرتبات | إعداد وتطوير: Eng. Marwan Elhebishy',
                          style: pw.TextStyle(
                              font: font, fontSize: 7, color: PdfColors.grey800),
                          textDirection: pw.TextDirection.rtl,
                        ),
                        pw.Text(
                          'طُبع بتاريخ: ${AppFormatters.toArabicDigits(printDateStr)}',
                          style: pw.TextStyle(
                              font: font, fontSize: 7, color: PdfColors.grey800),
                          textDirection: pw.TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),

                  // 1. ترويسة الاستمارة الرسمية
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'الهيئة القومية لسكك حديد مصر',
                            style: pw.TextStyle(font: boldFont, fontSize: 10.5),
                            textDirection: pw.TextDirection.rtl,
                          ),
                          pw.SizedBox(height: 1),
                          pw.Text(
                            'قطاع الموارد البشرية بطنطا',
                            style: pw.TextStyle(font: boldFont, fontSize: 12.5),
                            textDirection: pw.TextDirection.rtl,
                          ),
                        ],
                      ),
                      pw.Column(
                        children: [
                          pw.Text(
                            'إستمارة ١٣٤ "ع . ح"',
                            style: pw.TextStyle(font: boldFont, fontSize: 14),
                            textDirection: pw.TextDirection.rtl,
                          ),
                          pw.Text(
                            'بيان تدرج المرتب الأساسي لحساب المعاش',
                            style: pw.TextStyle(font: boldFont, fontSize: 9),
                            textDirection: pw.TextDirection.rtl,
                          ),
                        ],
                      ),
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          // ختم التوثيق الإلكتروني الرقمي (Digital System Verification Stamp)
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 5, vertical: 3),
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(
                                  color: PdfColors.grey600, width: 0.6),
                              borderRadius: const pw.BorderRadius.all(
                                  pw.Radius.circular(4)),
                              color: PdfColors.grey100,
                            ),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  'SYSTEM VERIFIED • ENGINE V3.1',
                                  style: pw.TextStyle(
                                      font: boldFont,
                                      fontSize: 5.5,
                                      color: PdfColors.grey800),
                                ),
                                pw.SizedBox(height: 1),
                                pw.Text(
                                  'Eng. Marwan Elhebishy',
                                  style: pw.TextStyle(
                                      font: boldFont,
                                      fontSize: 6.0,
                                      color: PdfColors.black),
                                ),
                              ],
                            ),
                          ),
                          pw.SizedBox(width: 8),
                          pw.Container(
                            width: 105,
                            height: logoHeight,
                            margin: const pw.EdgeInsets.only(right: 4, left: 4),
                            child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: headerSpacing),

                  // 2. بطاقة بيانات الموظف
                  pw.Container(
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.black, width: 0.8),
                    ),
                    padding:
                        const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    child: pw.Column(
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Expanded(
                              flex: 32,
                              child: _buildInfoItem('الاسم', employee.name,
                                   boldFont, font, isBoldVal: true),
                            ),
                            pw.Expanded(
                              flex: 20,
                              child: _buildInfoItem(
                                  'القطاع', employee.sector ?? '-', boldFont, font),
                            ),
                            pw.Expanded(
                              flex: 18,
                              child: _buildInfoItem('المنطقة',
                                  employee.region ?? '-', boldFont, font),
                            ),
                            pw.Expanded(
                              flex: 20,
                              child: _buildInfoItem(
                                  'رقم ساب',
                                  AppFormatters.toArabicDigits(employee.sapId.toString()),
                                  boldFont,
                                  font,
                                  isBoldVal: true),
                            ),
                          ],
                        ),
                        pw.SizedBox(height: 2.5),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Expanded(
                              flex: 32,
                              child: _buildInfoItem('الوظيفة',
                                  employee.jobTitle ?? '-', boldFont, font),
                            ),
                            pw.Expanded(
                              flex: 20,
                              child: _buildInfoItem(
                                  'تاريخ التعيين',
                                  AppFormatters.toArabicDigits(AppFormatters.formatDate(employee.hireDate)),
                                  boldFont,
                                  font,
                                  isBoldVal: true),
                            ),
                            pw.Expanded(
                              flex: 20,
                              child: _buildInfoItem(
                                  'تاريخ الميلاد',
                                  AppFormatters.toArabicDigits(AppFormatters.formatDate(employee.birthDate)),
                                  boldFont,
                                  font,
                                  isBoldVal: true),
                            ),
                            pw.Expanded(
                              flex: 18,
                              child: pw.Container(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: headerSpacing),

                  // 3. الجداول الرسمية (بدون pw.Expanded لمنع الـ Layout Crash)
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // ====== جدول التدرج المالي (يسار) ======
                      pw.Expanded(
                        flex: 5,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                          children: [
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(vertical: 2),
                              decoration: pw.BoxDecoration(
                                border: pw.Border.all(
                                    color: PdfColors.black, width: 0.8),
                                color: PdfColors.grey200,
                              ),
                              child: pw.Center(
                                child: pw.Text(
                                  'شريط تدرج المرتب الأساسي',
                                  style:
                                      pw.TextStyle(font: boldFont, fontSize: 9.5),
                                  textDirection: pw.TextDirection.rtl,
                                ),
                              ),
                            ),
                            pw.TableHelper.fromTextArray(
                              border: pw.TableBorder.all(
                                  color: PdfColors.black, width: 0.5),
                              columnWidths: const {
                                0: pw.FlexColumnWidth(1.25), // البيان
                                1: pw.FlexColumnWidth(0.85), // الدرجة
                                2: pw.FlexColumnWidth(1.0), // الشامل
                                3: pw.FlexColumnWidth(0.95), // المجرد
                                4: pw.FlexColumnWidth(1.15), // التاريخ
                              },
                              headerStyle:
                                  pw.TextStyle(font: boldFont, fontSize: progHeaderFontSize),
                              cellStyle: pw.TextStyle(font: boldFont, fontSize: progCellFontSize),
                              headerDecoration: const pw.BoxDecoration(
                                  color: PdfColors.grey200),
                              cellAlignment: pw.Alignment.center,
                              headerAlignment: pw.Alignment.center,
                              cellPadding: pw.EdgeInsets.symmetric(
                                  horizontal: 1.0, vertical: progVerticalPadding),
                              headers: [
                                'البيان',
                                'الدرجة',
                                'الشامل',
                                'المجرد',
                                'التاريخ'
                              ],
                              data: entries.map((e) {
                                return [
                                  AppFormatters.toArabicDigits(e.eventType),
                                  e.degreeName ?? '-',
                                  AppFormatters.toArabicDigits(e.cumulativeBasic.toStringAsFixed(1)),
                                  AppFormatters.toArabicDigits(e.bareBasic.toStringAsFixed(1)),
                                  AppFormatters.toArabicDigits('${e.date.year}/${e.date.month.toString().padLeft(2, '0')}/${e.date.day.toString().padLeft(2, '0')}'),
                                ];
                              }).toList(),
                              cellDecoration: (colIndex, cellData, rowNum) {
                                final dataIndex = rowNum - 1;
                                if (dataIndex < 0 || dataIndex >= entries.length) {
                                  return const pw.BoxDecoration();
                                }
                                final entry = entries[dataIndex];
                                final hasEvent = entry.eventType.trim().isNotEmpty;
                                if (hasEvent) {
                                  return const pw.BoxDecoration(color: PdfColors.grey300);
                                } else if (dataIndex % 2 == 1) {
                                  return const pw.BoxDecoration(color: PdfColors.grey100);
                                } else {
                                  return const pw.BoxDecoration();
                                }
                              },
                            ),
                          ],
                        ),
                      ),

                      pw.SizedBox(width: 8),

                      // ====== جدول العلاوات الخاصة والملخص المالي (يمين) ======
                      pw.Expanded(
                        flex: 5,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                          children: [
                            // جدول العلاوات الخاصة
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(vertical: 2),
                              decoration: pw.BoxDecoration(
                                border: pw.Border.all(
                                    color: PdfColors.black, width: 0.8),
                                color: PdfColors.grey200,
                              ),
                              child: pw.Center(
                                child: pw.Text(
                                  'بيان بالعلاوات الخاصة',
                                  style:
                                      pw.TextStyle(font: boldFont, fontSize: 9.5),
                                  textDirection: pw.TextDirection.rtl,
                                ),
                              ),
                            ),
                            pw.TableHelper.fromTextArray(
                              border: pw.TableBorder.all(
                                  color: PdfColors.black, width: 0.5),
                              columnWidths: const {
                                0: pw.FlexColumnWidth(1.15), // المبلغ
                                1: pw.FlexColumnWidth(0.75), // ملاحظات
                                2: pw.FlexColumnWidth(0.75), // النسبة
                                3: pw.FlexColumnWidth(1.35), // العلاوة
                              },
                              headerStyle:
                                  pw.TextStyle(font: boldFont, fontSize: bonusHeaderFontSize),
                              cellStyle: pw.TextStyle(font: font, fontSize: bonusCellFontSize),
                              headerDecoration: const pw.BoxDecoration(
                                  color: PdfColors.grey200),
                              cellAlignment: pw.Alignment.center,
                              headerAlignment: pw.Alignment.center,
                              cellPadding: pw.EdgeInsets.symmetric(
                                  horizontal: 1.0, vertical: bonusVerticalPadding),
                              headers: ['المبلغ', 'ملاحظات', 'النسبة', 'العلاوة'],
                              data: form.bonusDetails
                                  .map((b) => [
                                        AppFormatters.toArabicDigits(b.calculatedAmount.toStringAsFixed(2)),
                                        AppFormatters.toArabicDigits(b.note),
                                        b.percentage > 0
                                            ? '${AppFormatters.toArabicDigits((b.percentage * 100).toInt())}%'
                                            : 'جدول',
                                        AppFormatters.toArabicDigits(b.name),
                                      ])
                                  .toList(),
                              oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
                            ),
                            pw.SizedBox(height: spaceBetweenBonusAndSummary),

                            // جدول ملخص الاستمارة وحساب المعاش
                            pw.Container(
                              decoration: pw.BoxDecoration(
                                border: pw.Border.all(
                                    color: PdfColors.black, width: 0.8),
                              ),
                              child: pw.Column(
                                children: [
                                  _bwSummaryRow('الأساسي المجرد', form.bareBasic,
                                      boldFont,
                                      fontSize: summaryFontSize,
                                      paddingVertical: summaryRowPadding,
                                      isHeader: true),
                                  _bwSummaryRow('علاوات مضمومة غير خاضعة',
                                      form.nonTaxableIncluded, boldFont,
                                      fontSize: summaryFontSize,
                                      paddingVertical: summaryRowPadding),
                                  _bwSummaryRow('علاوات مضمومة خاضعة',
                                      form.taxableIncluded, boldFont,
                                      fontSize: summaryFontSize,
                                      paddingVertical: summaryRowPadding),
                                  _bwSummaryRow(
                                      '  - علاوة 2016 + 2017 + 2018',
                                      form.bonus2016to2018,
                                      boldFont,
                                      fontSize: summarySubFontSize,
                                      paddingVertical: summaryRowPadding,
                                      isSub: true),
                                  _bwSummaryRow(
                                      '  - علاوة 2019 حتي 2026',
                                      form.bonus2019toLatest,
                                      boldFont,
                                      fontSize: summarySubFontSize,
                                      paddingVertical: summaryRowPadding,
                                      isSub: true),
                                  pw.Container(
                                      height: 0.6, color: PdfColors.black),
                                  _bwSummaryRow('حافز الإثابة',
                                      form.performanceIncentive, boldFont,
                                      fontSize: summaryFontSize,
                                      paddingVertical: summaryRowPadding),
                                  _bwSummaryRow(
                                      'طبيعة العمل', form.workNature, boldFont,
                                      fontSize: summaryFontSize,
                                      paddingVertical: summaryRowPadding,
                                      hideZero: true),
                                  _bwSummaryRow('حافز الوقاية',
                                      form.preventionIncentive, boldFont,
                                      fontSize: summaryFontSize,
                                      paddingVertical: summaryRowPadding),
                                ],
                              ),
                            ),

                            pw.SizedBox(height: signatureTopMargin),

                            // خانة التوقيعات والاعتماد الرسمي
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 2),
                              child: pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Column(
                                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                                    children: [
                                      pw.Text(
                                        'إعداد واستخراج إلكتروني:',
                                        style: pw.TextStyle(
                                            font: font,
                                            fontSize: 6.5,
                                            color: PdfColors.grey700),
                                        textDirection: pw.TextDirection.rtl,
                                      ),
                                      pw.SizedBox(height: 1),
                                      pw.Text(
                                        'Eng. Marwan Elhebishy',
                                        style: pw.TextStyle(
                                            font: boldFont, fontSize: 7.2),
                                      ),
                                    ],
                                  ),
                                  pw.Column(
                                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                                    children: [
                                      pw.Text(
                                        'مـراجـعـة:',
                                        style: pw.TextStyle(
                                            font: boldFont, fontSize: 7.5),
                                        textDirection: pw.TextDirection.rtl,
                                      ),
                                      pw.SizedBox(height: 1),
                                      pw.Text(
                                        '....................',
                                        style: pw.TextStyle(
                                            font: font, fontSize: 7.0),
                                      ),
                                    ],
                                  ),
                                  pw.Column(
                                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                                    children: [
                                      pw.Text(
                                        'يعتمد،،،',
                                        style: pw.TextStyle(
                                            font: font, fontSize: 7.0),
                                        textDirection: pw.TextDirection.rtl,
                                      ),
                                      pw.SizedBox(height: 1),
                                      pw.Text(
                                        'مدير إدارة المعاشات بطنطا',
                                        style: pw.TextStyle(
                                            font: boldFont, fontSize: 8.0),
                                        textDirection: pw.TextDirection.rtl,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            pw.SizedBox(height: signatureBottomSpace),
                          ],
                        ),
                      ),
                    ],
                  ),

                  pw.Spacer(),

                  // 4. شريط التدقيق والتوثيق الإلكتروني أسفل الصفحة (Audit Footer)
                  pw.Container(
                    padding:
                        const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        top: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'تم استخراج هذا البيان إلكترونياً عبر منظومة تدرج المرتبات | إعداد وتطوير: Eng. Marwan Elhebishy',
                          style: pw.TextStyle(
                              font: font, fontSize: 7, color: PdfColors.grey800),
                          textDirection: pw.TextDirection.rtl,
                        ),
                        pw.Text(
                          'طُبع بتاريخ: ${AppFormatters.toArabicDigits(printDateStr)}',
                          style: pw.TextStyle(
                              font: font, fontSize: 7, color: PdfColors.grey800),
                          textDirection: pw.TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );

    return pdf.save();
  }

  static pw.Widget _bwSummaryRow(
      String label, double value, pw.Font fontStyle,
      {bool isSub = false,
      bool isHeader = false,
      double fontSize = 9.5,
      double paddingVertical = 2.0,
      bool hideZero = false}) {
    final valStr = (hideZero && value <= 0)
        ? ''
        : AppFormatters.toArabicDigits(value.toStringAsFixed(2));
    return pw.Container(
      color: isHeader ? PdfColors.grey200 : null,
      padding: pw.EdgeInsets.symmetric(horizontal: 6, vertical: paddingVertical),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            AppFormatters.toArabicDigits(label),
            style: pw.TextStyle(font: fontStyle, fontSize: fontSize),
            textDirection: pw.TextDirection.rtl,
          ),
          pw.Text(
            valStr,
            style: pw.TextStyle(font: fontStyle, fontSize: fontSize),
            textDirection: pw.TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoItem(
      String label, String value, pw.Font boldFont, pw.Font font,
      {bool isBoldVal = true}) {
    return pw.RichText(
      textDirection: pw.TextDirection.rtl,
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: '$label: ',
            style: pw.TextStyle(font: boldFont, fontSize: 9.5),
          ),
          pw.TextSpan(
            text: value,
            style: pw.TextStyle(font: isBoldVal ? boldFont : font, fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}
