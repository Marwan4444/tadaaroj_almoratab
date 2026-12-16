import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadaaroj_almoratab/features/salary_progression/presentation/views/salary_progression_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';
import '../widgets/splash_logo_widget.dart';
import '../widgets/splash_progress_bar_widget.dart';
import '../widgets/splash_footer_widget.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashCubit()..initializeApp(
        minDuration: const Duration(milliseconds: 5000),
      ),
      child: const _SplashContent(),
    );
  }
}

class _SplashContent extends StatefulWidget {
  const _SplashContent();

  @override
  State<_SplashContent> createState() => _SplashContentState();
}

class _SplashContentState extends State<_SplashContent>
    with TickerProviderStateMixin {
  // Intro entrance animation
  late AnimationController _introController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  // Ripples & financial pulse
  late AnimationController _rippleController;

  // Glassmorphism Light Sweep
  late AnimationController _shineController;

  // Progress Bar
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  // Ambient floating background blobs
  late AnimationController _ambientController;

  @override
  void initState() {
    super.initState();

    // 1. Intro Entrance (Fade + Scale-in with spring)
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Curves.easeOutBack,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Curves.easeOutCubic,
      ),
    );

    // 2. Ripple Waves (Continuous pulsing)
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    // 3. Light Sweep (Periodic shining sheen)
    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    // 4. Progress Bar Animation (Smooth 4.8s)
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4800),
    );

    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );

    // 5. Ambient Background Breathing Animation
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);

    // Start Intro and Progress
    _introController.forward();
    _progressController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    _rippleController.dispose();
    _shineController.dispose();
    _progressController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _navigateToNextScreen() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SalaryProgressionView(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 650),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is SplashCompleted) {
          _navigateToNextScreen();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Ambient Floating Gradient Background
            _buildAnimatedBackground(),

            // Main Foreground Content
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 3),

                  // Animated Glassmorphism Logo with Ripple Glow & Light Sweep
                  SplashLogoWidget(
                    fadeAnimation: _fadeAnimation,
                    scaleAnimation: _scaleAnimation,
                    rippleAnimation: _rippleController,
                    shineAnimation: _shineController,
                  ),

                  const SizedBox(height: 38),

                  // Modern Smooth Progress Bar with Percentage Counter
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SplashProgressBarWidget(
                      progressAnimation: _progressAnimation,
                    ),
                  ),

                  const Spacer(flex: 4),

                  // Glassmorphism Footer Credit
                  SplashFooterWidget(
                    fadeAnimation: _fadeAnimation,
                    slideAnimation: _slideAnimation,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _ambientController,
      builder: (context, child) {
        final t = _ambientController.value;

        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF0F6FF),
                Color(0xFFE8F1FA),
                Color(0xFFDEEBF7),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Top-Right Glowing Orb
              Positioned(
                top: -80 + (math.sin(t * math.pi) * 30),
                right: -60 + (math.cos(t * math.pi) * 30),
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primaryLight.withValues(alpha: 0.8),
                        AppColors.primaryLight.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom-Left Glowing Orb
              Positioned(
                bottom: -100 + (math.cos(t * math.pi) * 40),
                left: -80 + (math.sin(t * math.pi) * 40),
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF00B4D8).withValues(alpha: 0.15),
                        const Color(0xFF00B4D8).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),

              // Center Soft Glow
              Center(
                child: Container(
                  width: 450,
                  height: 450,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.7),
                        Colors.white.withValues(alpha: 0.0),
                      ],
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
