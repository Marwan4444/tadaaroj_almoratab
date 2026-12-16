import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class DeveloperConstants {
  static const String phone = '01027904990';
  static const String email = 'marawantamer95@gmail.com';
  static const String whatsAppUrl = 'https://wa.me/201027904990';
  static const String linkedInUrl = 'https://www.linkedin.com/in/marwanelhebishy/';
  static const String phoneTelUrl = 'tel:01027904990';
  static const String mailtoUrl = 'mailto:marawantamer95@gmail.com';
}

void copyToClipboard(BuildContext context, String text, String label) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('تم نسخ $label: $text'),
      duration: const Duration(milliseconds: 1600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

Future<void> launchExternalUrl(
  BuildContext context,
  String urlString,
  String fallbackCopyText,
  String label,
) async {
  try {
    final uri = Uri.parse(urlString);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      await Clipboard.setData(ClipboardData(text: fallbackCopyText));
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم نسخ $label: $fallbackCopyText'),
            duration: const Duration(milliseconds: 1800),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: fallbackCopyText));
    if (context.mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم نسخ $label: $fallbackCopyText'),
          duration: const Duration(milliseconds: 1800),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }
}
