import 'package:url_launcher/url_launcher.dart';

class WhatsAppHelper {
  WhatsAppHelper._();

  /// Cleans phone number by removing spaces, brackets, dashes, and ensures country code
  static String sanitizePhoneNumber(String rawPhone, {String defaultCountryCode = '91'}) {
    String digitsOnly = rawPhone.replaceAll(RegExp(r'\D'), '');

    // If starts with country code without plus or local
    if (digitsOnly.length == 10 && !digitsOnly.startsWith(defaultCountryCode)) {
      digitsOnly = '$defaultCountryCode$digitsOnly';
    }

    return digitsOnly;
  }

  /// Builds a valid wa.me URL with clean phone and url-encoded text
  static Uri buildWhatsAppUri({
    required String phone,
    required String message,
    String defaultCountryCode = '91',
  }) {
    final cleanPhone = sanitizePhoneNumber(phone, defaultCountryCode: defaultCountryCode);
    return Uri.https('wa.me', '/$cleanPhone', {
      'text': message,
    });
  }

  /// Launches WhatsApp via deep link
  static Future<bool> launchWhatsApp({
    required String phone,
    required String message,
  }) async {
    final uri = buildWhatsAppUri(phone: phone, message: message);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
