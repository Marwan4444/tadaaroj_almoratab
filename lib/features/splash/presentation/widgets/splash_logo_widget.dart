import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_assets.dart';

class SplashLogoWidget extends StatelessWidget {
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;
  final Animation<double> rippleAnimation;
  final Animation<double> shineAnimation;

  const SplashLogoWidget({
    super.key,
    required this.fadeAnimation,
    required this.scaleAnimation,
    required this.rippleAnimation,
    required this.shineAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnimation,
      child: ScaleTransition(
        scale: scaleAnimation,
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ripple Wave 1 (Outer pulse)
              AnimatedBuilder(
                animation: rippleAnimation,
                builder: (context, child) {
                  final progress = rippleAnimation.value;
                  final size = 260 + (progress * 90);
                  final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.45;

                  return Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: opacity),
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryLight.withValues(
                            alpha: opacity * 0.5,
                          ),
                          blurRadius: 25,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Ripple Wave 2 (Inner pulse, staggered)
              AnimatedBuilder(
                animation: rippleAnimation,
                builder: (context, child) {
                  final progress = (rippleAnimation.value + 0.5) % 1.0;
                  final size = 260 + (progress * 65);
                  final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.35;

                  return Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryGradientEnd.withValues(
                          alpha: opacity,
                        ),
                        width: 1.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF00B4D8,
                          ).withValues(alpha: opacity * 0.4),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Glassmorphism Logo Card with Light Sweep
              Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  // Glassmorphic Gradient
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.95),
                      Colors.white.withValues(alpha: 0.85),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.9),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      blurRadius: 35,
                      spreadRadius: 2,
                      offset: const Offset(0, 14),
                    ),
                    BoxShadow(
                      color: AppColors.primaryLight.withValues(alpha: 0.5),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Logo Image
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Image.asset(
                          AppAssets.splashLogo,
                          width: 200,
                          height: 200,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withValues(
                                  alpha: 0.5,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_rounded,
                                size: 90,
                                color: AppColors.primary,
                              ),
                            );
                          },
                        ),
                      ),

                      // Light Sweep / Shine overlay effect
                      AnimatedBuilder(
                        animation: shineAnimation,
                        builder: (context, child) {
                          // Moves the beam across from -1.5 to 1.5
                          final shineValue = (shineAnimation.value * 3.0) - 1.5;

                          return Positioned.fill(
                            child: Transform.rotate(
                              angle: -math.pi / 4, // 45 degree angle
                              child: Transform.translate(
                                offset: Offset(shineValue * 260, 0),
                                child: Container(
                                  width: 70,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withValues(alpha: 0.0),
                                        Colors.white.withValues(alpha: 0.45),
                                        Colors.white.withValues(alpha: 0.75),
                                        Colors.white.withValues(alpha: 0.45),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                      stops: const [
                                        0.0,
                                        0.35,
                                        0.5,
                                        0.65,
                                        1.0,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
