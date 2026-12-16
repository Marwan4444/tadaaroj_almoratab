import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/employee.dart';
import '../../../../models/calculation_models.dart';
import '../../data/services/pdf_generator_service.dart';

class Form134View extends StatelessWidget {
  final Employee employee;
  final CalculationResult result;

  const Form134View({
    super.key,
    required this.employee,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyP, control: true): () =>
            _printForm(context),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              isMobile ? 'استمارة 134 (${employee.sapId})' : AppStrings.form134ScreenTitle,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: ElevatedButton.icon(
                  onPressed: () => _printForm(context),
                  icon: const Icon(Icons.print_rounded, size: 18),
                  label: Text(
                    isMobile ? 'طباعة' : 'طباعة فورية (Ctrl+P)',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ),
            ],
          ),
          body: PdfPreview(
            build: (format) => PdfGeneratorService.generateForm134Pdf(
              employee: employee,
              result: result,
              format: format,
            ),
            allowPrinting: true,
            allowSharing: true,
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
            dynamicLayout: false,
            pdfFileName: 'استمارة_134_${employee.sapId}.pdf',
            loadingWidget: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 14),
                  Text(
                    'جاري تجهيز استمارة 134 بالبيانات المحدثة...',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            onError: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.red,
                      size: 44,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'حدث خطأ أثناء معالجة الاستمارة: $error',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _printForm(BuildContext context) async {
    final pdfData = await PdfGeneratorService.generateForm134Pdf(
      employee: employee,
      result: result,
      format: PdfPageFormat.a4,
    );
    await Printing.layoutPdf(onLayout: (_) => pdfData);
  }
}
