import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';

void main() {
  test('ContactRepository updates pipeline stage and sets repurchase date on convert', () async {
    final repo = MockContactRepository();
    final contacts = await repo.getContacts();
    expect(contacts.isNotEmpty, isTrue);

    final contact = contacts.first;
    final converted = contact.copyWith(
      stage: PipelineStage.convert,
      repurchaseDueDate: DateTime.now().add(const Duration(days: 30)),
    );
    await repo.updateContact(converted);
    final updated = (await repo.getContacts()).firstWhere((c) => c.id == contact.id);
    expect(updated.stage, PipelineStage.convert);
    expect(updated.repurchaseDueDate, isNotNull);
  });

  test('MockContactRepository adds new contacts and filters due follow-ups', () async {
    final repo = MockContactRepository();
    final newLead = ContactLead(
      id: 'test-999',
      name: 'Rohan Sharma',
      phone: '+91 98765 43210',
      email: 'rohan@example.com',
      companyId: 'herbalife',
      warmth: WarmthLevel.hot,
      stage: PipelineStage.followUp,
      focus: FocusArea.business,
      notes: 'Wants to know about compensation plan',
      nextActionDue: DateTime.now().subtract(const Duration(hours: 1)),
    );

    await repo.addContact(newLead);
    final allContacts = await repo.getContacts();
    expect(allContacts.any((c) => c.id == 'test-999'), isTrue);

    final due = await repo.getDueFollowups();
    expect(due.any((c) => c.id == 'test-999'), isTrue);
  });
}
