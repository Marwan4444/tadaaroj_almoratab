import 'package:flutter/material.dart';
import '../../../../models/employee.dart';
import '../../../../models/calculation_models.dart';
import '../../../form134_print/presentation/views/form134_view.dart';

class SalaryBottomActionBar extends StatelessWidget {
  final Employee employee;
  final CalculationResult result;

  const SalaryBottomActionBar({
    super.key,
    required this.employee,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final form = result.form134;
    final entries = result.progressionEntries;
    final grossBasic = form.grossBasic > 0
        ? form.grossBasic
        : (entries.isNotEmpty ? entries.last.cumulativeBasic : 0.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFCBD5E1), width: 1.2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // زر الطباعة ومعاينة استمارة 134
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Form134View(
                    employee: employee,
                    result: result,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.print_rounded, size: 18),
            label: const Text(
              'معاينة وطباعة استمارة 134 (Ctrl+P)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),

          const SizedBox(width: 16),
          const VerticalDivider(width: 1, color: Color(0xFFCBD5E1)),
          const SizedBox(width: 16),

          // شريط الأرقام والمؤشرات المالية بكلام صغير وأنيق
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMetricItem(
                  title: 'الأساسي المجرد',
                  value: '${form.bareBasic.toStringAsFixed(1)} ج',
                  color: const Color(0xFF0284C7),
                ),
                _buildMetricItem(
                  title: 'الشامل المضموم (2026)',
                  value: '${grossBasic.toStringAsFixed(1)} ج',
                  color: const Color(0xFF16A34A),
                  isHighlight: true,
                ),
                _buildMetricItem(
                  title: 'غير خاضعة (87-15)',
                  value: '${form.nonTaxableIncluded.toStringAsFixed(0)} ج',
                  color: const Color(0xFF475569),
                ),
                _buildMetricItem(
                  title: 'خاضعة (16-26)',
                  value: '${form.taxableIncluded.toStringAsFixed(0)} ج',
                  color: const Color(0xFF475569),
                ),
                _buildMetricItem(
                  title: 'حافز الإثابة (70%)',
                  value: '${form.performanceIncentive.toStringAsFixed(1)} ج',
                  color: const Color(0xFF7C3AED),
                ),
                _buildMetricItem(
                  title: 'طبيعة العمل',
                  value: '${form.workNature.toStringAsFixed(1)} ج',
                  color: const Color(0xFFD97706),
                ),
                _buildMetricItem(
                  title: 'حافز الوقاية',
                  value: '${form.preventionIncentive.toStringAsFixed(1)} ج',
                  color: const Color(0xFFDC2626),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String title,
    required String value,
    required Color color,
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlight ? color.withValues(alpha: 0.08) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHighlight ? color.withValues(alpha: 0.3) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 13 : 12,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
