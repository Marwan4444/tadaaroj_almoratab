import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class SplashProgressBarWidget extends StatelessWidget {
  final Animation<double> progressAnimation;

  const SplashProgressBarWidget({
    super.key,
    required this.progressAnimation,
  });

  String _getStatusText(double progress) {
    if (progress < 0.35) {
      return 'جاري تهيئة منظومة الرواتب...';
    } else if (progress < 0.75) {
      return 'جاري فحص القواعد والعلاوات...';
    } else if (progress < 0.98) {
      return 'التحقق من البيانات وتدرج المرتبات...';
    } else {
      return 'جاهز للاستخدام، مرحباً بك!';
    }
  }

  IconData _getStatusIcon(double progress) {
    if (progress < 0.35) {
      return Icons.settings_suggest_rounded;
    } else if (progress < 0.75) {
      return Icons.account_balance_wallet_rounded;
    } else if (progress < 0.98) {
      return Icons.verified_user_rounded;
    } else {
      return Icons.check_circle_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final containerWidth = (screenWidth * 0.85).clamp(280.0, 420.0);

    return AnimatedBuilder(
      animation: progressAnimation,
      builder: (context, child) {
        final progress = progressAnimation.value.clamp(0.0, 1.0);
        final percentage = (progress * 100).toInt();
        final currentText = _getStatusText(progress);
        final currentIcon = _getStatusIcon(progress);

        return Container(
          width: containerWidth,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              const BoxShadow(
                color: AppColors.shadowSubtle,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Row: Status Text + Icon + Percentage
              Row(
                children: [
                  Icon(
                    currentIcon,
                    size: 18,
                    color: progress >= 0.98 ? AppColors.success : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      currentText,
                      style: TextStyle(
                        fontFamily: 'Segoe UI',
                        fontFamilyFallback: const ['Tahoma', 'Cairo', 'Arial'],
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: progress >= 0.98 ? AppColors.success : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Smooth Linear Progress Bar Track
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 6,
                  width: double.infinity,
                  color: AppColors.borderLight,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: progress,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primaryGradientStart,
                                AppColors.primary,
                                Color(0xFF00B4D8),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
