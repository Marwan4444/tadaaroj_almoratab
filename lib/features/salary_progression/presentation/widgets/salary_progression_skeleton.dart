import 'package:flutter/material.dart';

// =============================================================================
// SALARY PROGRESSION — Skeleton Loading UI
// أداء مُحسَّن: AnimationController واحد مشترك لكل العناصر
// =============================================================================

// ─────────────────────────────────────────────────────
// MOBILE: Cards Skeleton
// ─────────────────────────────────────────────────────
class SalaryProgressionCardsSkeleton extends StatefulWidget {
  const SalaryProgressionCardsSkeleton({super.key});

  @override
  State<SalaryProgressionCardsSkeleton> createState() =>
      _SalaryProgressionCardsSkeletonState();
}

class _SalaryProgressionCardsSkeletonState
    extends State<SalaryProgressionCardsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 950),
      vsync: this,
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.30, end: 0.70).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary: يعزل إعادة الرسم عن باقي الشاشة
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, _) {
          final c = _skelColor(_anim.value);
          return ListView.separated(
            itemCount: 6,
            padding: const EdgeInsets.only(bottom: 16),
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _SkeletonCard(color: c, isFirst: i == 0),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// DESKTOP: Table Rows Skeleton
// ─────────────────────────────────────────────────────
class SalaryTableSkeleton extends StatefulWidget {
  const SalaryTableSkeleton({super.key});

  @override
  State<SalaryTableSkeleton> createState() => _SalaryTableSkeletonState();
}

class _SalaryTableSkeletonState extends State<SalaryTableSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 950),
      vsync: this,
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.30, end: 0.70).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, _) {
          final c = _skelColor(_anim.value);
          return Column(
            children: List.generate(
              8,
              (i) => _SkeletonTableRow(color: c, isEven: i.isEven),
            ),
          );
        },
      ),
    );
  }
}

// =============================================================================
// PRIVATE WIDGETS
// =============================================================================

/// كرت Skeleton — يحاكي هيكل _buildEntryCard بدقة
class _SkeletonCard extends StatelessWidget {
  final Color color;
  final bool isFirst;
  const _SkeletonCard({required this.color, this.isFirst = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isFirst ? const Color(0xFFF8FAFC) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x060F172A), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── الصف العلوي: رقم + تاريخ + درجة + زر ──
          Row(
            children: [
              _SBox(w: 22, h: 22, r: 6, color: color),   // الرقم
              const SizedBox(width: 6),
              _SBox(w: 82, h: 12, color: color),           // التاريخ
              const SizedBox(width: 6),
              _SBox(w: 54, h: 16, r: 6, color: color),   // الدرجة
              const Spacer(),
              // زر الإضافة
              _SBox(w: 22, h: 22, r: 11, color: color),
            ],
          ),

          const SizedBox(height: 8),
          Divider(height: 1, color: color.withValues(alpha: 0.4)),
          const SizedBox(height: 8),

          // ── صف المقاييس الأول ──
          Row(
            children: [
              _SkelMetric(label: 65, value: 60, color: color),  // الشامل
              _SkelMetric(label: 55, value: 50, color: color),  // المجرد
              _SkelMetric(label: 35, value: 30, color: color),  // دورية
            ],
          ),

          const SizedBox(height: 6),

          // ── صف المقاييس الثاني ──
          Row(
            children: [
              _SkelMetric(label: 50, value: 35, color: color),  // تشجيعية
              _SkelMetric(label: 45, value: 30, color: color),  // ترقية
              _SkelMetric(label: 55, value: 40, color: color),  // مضمومة
            ],
          ),
        ],
      ),
    );
  }
}

/// صف Skeleton للجدول (Desktop)
class _SkeletonTableRow extends StatelessWidget {
  final Color color;
  final bool isEven;
  const _SkeletonTableRow({required this.color, required this.isEven});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isEven ? Colors.white : const Color(0xFFF8FAFC),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          // 12 أعمدة تحاكي هيكل الجدول الفعلي
          Expanded(flex: 1, child: _center(_SBox(w: 18, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 75, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 35, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 50, h: 13, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 55, h: 13, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 28, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 32, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 35, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 45, h: 12, color: color))),
          Expanded(flex: 2, child: _center(_SBox(w: 40, h: 12, color: color))),
          Expanded(flex: 3, child: _center(_SBox(w: 60, h: 20, r: 6, color: color))),
          Expanded(flex: 1, child: _center(_SBox(w: 20, h: 20, r: 10, color: color))),
        ],
      ),
    );
  }

  Widget _center(Widget child) => Center(child: child);
}

/// خلية مقياس (label + value) — تحاكي _buildMetricCell
class _SkelMetric extends StatelessWidget {
  final double label;
  final double value;
  final Color color;
  const _SkelMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _SBox(w: label, h: 9, color: color),   // Label placeholder
          const SizedBox(height: 4),
          _SBox(w: value, h: 12, color: color),  // Value placeholder
        ],
      ),
    );
  }
}

/// الصندوق الأساسي للـ Skeleton
class _SBox extends StatelessWidget {
  final double? w;
  final double h;
  final double r;
  final Color color;
  const _SBox({this.w, required this.h, this.r = 6, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }
}

// =============================================================================
// HELPERS
// =============================================================================

Color _skelColor(double opacity) =>
    Color.fromARGB((opacity * 255).round(), 0xCB, 0xD5, 0xE1);
