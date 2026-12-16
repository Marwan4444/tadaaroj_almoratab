import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:tadaaroj_almoratab/core/constants/app_colors.dart';
import 'contact_helpers.dart';

// =============================================================================
// STYLE 3: 3D Interactive Flip Card (Double-Sided: Developer & System Specs)
// =============================================================================
class InteractiveFlipCard extends StatefulWidget {
  final bool isSmallScreen;

  const InteractiveFlipCard({
    super.key,
    required this.isSmallScreen,
  });

  @override
  State<InteractiveFlipCard> createState() => _InteractiveFlipCardState();
}

class _InteractiveFlipCardState extends State<InteractiveFlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _flipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _flipController,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (_isFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _isFront = !_isFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: _toggleFlip,
          child: AnimatedBuilder(
            animation: _flipAnimation,
            builder: (context, child) {
              final angle = _flipAnimation.value * math.pi;
              final isUnder = angle > math.pi / 2;

              return Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0015)
                  ..rotateY(angle),
                alignment: Alignment.center,
                child: isUnder
                    ? Transform(
                        transform: Matrix4.identity()..rotateY(math.pi),
                        alignment: Alignment.center,
                        child: _buildBackSide(),
                      )
                    : _buildFrontSide(),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _toggleFlip,
          icon: const Icon(Icons.flip_rounded, size: 14),
          label: Text(
            _isFront
                ? 'اضغط لعرض مواصفات المنظومة (الظهر)'
                : 'اضغط لعرض بيانات المطور (الوجه)',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFrontSide() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(widget.isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF0D47A1), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'LEAD ARCHITECT',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: Color(0xFF93C5FD),
                ),
              ),
              Icon(Icons.touch_app_rounded, color: Colors.white70, size: 16),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.15),
            ),
            child: Icon(
              Icons.engineering_rounded,
              size: widget.isSmallScreen ? 30 : 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Eng. Marwan Elhebishy',
            style: TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: widget.isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          const Text(
            'Software Engineer & System Architect',
            style: TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 11,
              color: Color(0xFFBAE6FD),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBackSide() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(widget.isSmallScreen ? 14 : 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF334155)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'SYSTEM SPECS',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: Color(0xFF38BDF8),
                ),
              ),
              Icon(Icons.flip_rounded, color: Colors.white70, size: 14),
            ],
          ),
          const SizedBox(height: 10),
          _buildSpecRow('Platform', 'Flutter Responsive (Android / Windows)'),
          _buildSpecRow('Engine', 'High-Performance Salary Engine 3.1'),
          _buildSpecRow('Database', 'SQLite FFI with Relational Schema'),
          _buildSpecRow('Deployment', 'ENR Tanta Sector Enterprise'),
          _buildSpecRow('Direct Reach', DeveloperConstants.phone),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 10,
              color: Color(0xFF94A3B8),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
