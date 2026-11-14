import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/core/utils/whatsapp_helper.dart';

void main() {
  test('WhatsAppHelper cleans phone numbers and generates valid wa.me URI', () {
    final uri = WhatsAppHelper.buildWhatsAppUri(
      phone: '+1 (555) 234-5678',
      message: 'Hello John! Check out this offer: https://mlmbuddy.app/p/123',
    );
    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/15552345678');
    expect(uri.queryParameters['text'], contains('Hello John!'));
  });

  test('WhatsAppHelper sanitizes indian local phone numbers with country code', () {
    final sanitized = WhatsAppHelper.sanitizePhoneNumber('9876543210', defaultCountryCode: '91');
    expect(sanitized, '919876543210');

    final alreadyWithPlus = WhatsAppHelper.sanitizePhoneNumber('+91 98765 43210');
    expect(alreadyWithPlus, '919876543210');
  });
}
