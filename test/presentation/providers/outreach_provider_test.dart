import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/providers/outreach_provider.dart';

void main() {
  test('OutreachProvider compiles daily queue and advances through contacts', () async {
    final repo = MockContactRepository();
    final contactProvider = ContactProvider(repo);
    await contactProvider.loadContacts();

    final outreachProvider = OutreachProvider(contactProvider);
    outreachProvider.buildQueue();

    expect(outreachProvider.queue.isNotEmpty, isTrue);

    final firstContact = outreachProvider.currentContact;
    expect(firstContact, isNotNull);

    // Render personalized script
    final script = outreachProvider.renderCurrentMessage();
    expect(script, contains(firstContact!.name.split(' ').first));

    // Complete action
    await outreachProvider.markCurrentAndAdvance(
      newStage: PipelineStage.followUp,
      note: 'Sent follow-up #1 on WhatsApp',
    );

    expect(outreachProvider.currentIndex, 1);
  });
}
