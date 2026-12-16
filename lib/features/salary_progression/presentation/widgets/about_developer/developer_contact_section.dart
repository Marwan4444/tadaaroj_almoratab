import 'package:flutter/material.dart';
import 'package:tadaaroj_almoratab/core/constants/app_colors.dart';
import 'contact_helpers.dart';

class DeveloperContactSection extends StatelessWidget {
  final bool isSmallScreen;

  const DeveloperContactSection({
    super.key,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.connect_without_contact_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'بيانات التواصل المباشر مع المطور',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  'دعم فني واستفسارات',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Contact details: Phone and Email
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                // Phone Row
                InkWell(
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.phoneTelUrl,
                    DeveloperConstants.phone,
                    'رقم الهاتف',
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.phone_android_rounded,
                          size: 16,
                          color: Color(0xFF0284C7),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'الهاتف:',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            DeveloperConstants.phone,
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'نسخ رقم الهاتف',
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () => copyToClipboard(
                            context,
                            DeveloperConstants.phone,
                            'رقم الهاتف',
                          ),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(4),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(
                  height: 8,
                  thickness: 0.8,
                  color: Color(0xFFE2E8F0),
                ),
                // Email Row
                InkWell(
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.mailtoUrl,
                    DeveloperConstants.email,
                    'البريد الإلكتروني',
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.email_outlined,
                          size: 16,
                          color: Color(0xFFEA4335),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'البريد:',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              DeveloperConstants.email,
                              style: TextStyle(
                                fontFamily: 'Segoe UI',
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'نسخ البريد الإلكتروني',
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () => copyToClipboard(
                            context,
                            DeveloperConstants.email,
                            'البريد الإلكتروني',
                          ),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 3 Action Buttons: WhatsApp, Phone, LinkedIn
          Row(
            children: [
              // WhatsApp Button
              Expanded(
                child: _buildDirectActionButton(
                  context: context,
                  label: 'واتساب',
                  iconWidget: _buildWhatsAppBadge(),
                  backgroundColor: const Color(0xFF25D366),
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.whatsAppUrl,
                    DeveloperConstants.whatsAppUrl,
                    'رابط واتساب',
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Phone Call Button
              Expanded(
                child: _buildDirectActionButton(
                  context: context,
                  label: 'اتصال هاتف',
                  iconWidget: const Icon(
                    Icons.phone_in_talk_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                  backgroundColor: const Color(0xFF0284C7),
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.phoneTelUrl,
                    DeveloperConstants.phone,
                    'رقم الهاتف',
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // LinkedIn Button
              Expanded(
                child: _buildDirectActionButton(
                  context: context,
                  label: 'لينكد إن',
                  iconWidget: _buildLinkedInBadge(),
                  backgroundColor: const Color(0xFF0A66C2),
                  onTap: () => launchExternalUrl(
                    context,
                    DeveloperConstants.linkedInUrl,
                    DeveloperConstants.linkedInUrl,
                    'رابط لينكد إن',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDirectActionButton({
    required BuildContext context,
    required String label,
    required Widget iconWidget,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        elevation: 1.5,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget,
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkedInBadge() {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
      ),
      alignment: Alignment.center,
      child: const Text(
        'in',
        style: TextStyle(
          color: Color(0xFF0A66C2),
          fontWeight: FontWeight.w900,
          fontSize: 10.5,
          height: 1.0,
          fontFamily: 'Segoe UI',
        ),
      ),
    );
  }

  Widget _buildWhatsAppBadge() {
    return const SizedBox(
      width: 17,
      height: 17,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.chat_bubble_rounded, size: 17, color: Colors.white),
          Icon(Icons.phone_rounded, size: 9, color: Color(0xFF25D366)),
        ],
      ),
    );
  }
}
