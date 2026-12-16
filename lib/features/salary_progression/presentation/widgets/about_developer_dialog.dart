import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import 'about_developer/developer_contact_section.dart';
import 'about_developer/holographic_3d_card.dart';
import 'about_developer/interactive_flip_card.dart';
import 'about_developer/liquid_glass_vision_card.dart';

export 'about_developer/contact_helpers.dart';
export 'about_developer/developer_contact_section.dart';
export 'about_developer/holographic_3d_card.dart';
export 'about_developer/interactive_flip_card.dart';
export 'about_developer/liquid_glass_vision_card.dart';

void showAboutDeveloperDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => const _AboutDeveloperDialogContent(),
  );
}

class _AboutDeveloperDialogContent extends StatefulWidget {
  const _AboutDeveloperDialogContent();

  @override
  State<_AboutDeveloperDialogContent> createState() =>
      _AboutDeveloperDialogContentState();
}

class _AboutDeveloperDialogContentState
    extends State<_AboutDeveloperDialogContent> {
  int _selectedStyleIndex = 0; // 0: Holographic 3D, 1: Liquid Glass, 2: 3D Flip Card

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 10 : 20,
        vertical: 16,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xF8FFFFFF),
                Color(0xF0F3F8FF),
                Color(0xF8FAFDFF),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.16),
                blurRadius: 28,
                spreadRadius: 1,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Header Bar
                _buildHeaderBar(context, isSmallScreen),

                // Style Switcher Segmented Control
                _buildStyleSwitcher(isSmallScreen),

                const SizedBox(height: 12),

                // Active Card Presentation
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isSmallScreen ? 12 : 18,
                    0,
                    isSmallScreen ? 12 : 18,
                    12,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.97, end: 1.0)
                              .animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(_selectedStyleIndex),
                      child: _buildSelectedCard(isSmallScreen),
                    ),
                  ),
                ),

                // Contact Details & Direct Action Buttons (WhatsApp, Phone, LinkedIn)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isSmallScreen ? 12 : 18,
                    0,
                    isSmallScreen ? 12 : 18,
                    16,
                  ),
                  child: DeveloperContactSection(isSmallScreen: isSmallScreen),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBar(BuildContext context, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 14 : 18,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0x12000000), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.primaryGradientStart,
                  Color(0xFF0284C7),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.verified_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'System & Developer Showcase',
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontWeight: FontWeight.bold,
                fontSize: isSmallScreen ? 13.5 : 15,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, size: 18),
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: 0.04),
              hoverColor: Colors.red.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyleSwitcher(bool isSmallScreen) {
    final styles = [
      {'title': 'Hologram', 'icon': Icons.view_in_ar_rounded},
      {'title': 'Liquid Glass', 'icon': Icons.auto_awesome_rounded},
      {'title': 'Flip Card', 'icon': Icons.flip_camera_android_rounded},
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isSmallScreen ? 12 : 18,
        10,
        isSmallScreen ? 12 : 18,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            for (int index = 0; index < styles.length; index++) ...[
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedStyleIndex = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: _selectedStyleIndex == index
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: _selectedStyleIndex == index
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          styles[index]['icon'] as IconData,
                          size: 13,
                          color: _selectedStyleIndex == index
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            styles[index]['title'] as String,
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: isSmallScreen ? 10.5 : 11.5,
                              fontWeight: _selectedStyleIndex == index
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: _selectedStyleIndex == index
                                  ? AppColors.primaryDark
                                  : AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedCard(bool isSmallScreen) {
    switch (_selectedStyleIndex) {
      case 0:
        return Holographic3DCard(isSmallScreen: isSmallScreen);
      case 1:
        return LiquidGlassVisionCard(isSmallScreen: isSmallScreen);
      case 2:
        return InteractiveFlipCard(isSmallScreen: isSmallScreen);
      default:
        return Holographic3DCard(isSmallScreen: isSmallScreen);
    }
  }
}
