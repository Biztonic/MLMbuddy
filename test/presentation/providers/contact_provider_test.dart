import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';

void main() {
  test('ContactProvider filters contacts by warmth level correctly', () async {
    final repo = MockContactRepository();
    final provider = ContactProvider(repo);
    await provider.loadContacts();

    expect(provider.contacts.isNotEmpty, isTrue);

    provider.setWarmthFilter(WarmthLevel.hot);
    expect(provider.filteredContacts.every((c) => c.warmth == WarmthLevel.hot), isTrue);

    provider.setSearchQuery('Priya');
    expect(provider.filteredContacts.length, 1);
    expect(provider.filteredContacts.first.name, 'Priya Patel');
  });

  test('ContactProvider imports raw phone contacts into pure list', () async {
    final repo = MockContactRepository();
    final provider = ContactProvider(repo);
    await provider.loadContacts();

    final countBefore = provider.contacts.length;
    await provider.importContacts([
      RawPhoneContact(
        name: 'Sunita Mehra',
        phone: '+91 99001 12233',
        email: 'sunita@example.com',
      ),
    ], defaultWarmth: WarmthLevel.hot, defaultFocus: FocusArea.product);

    expect(provider.contacts.length, countBefore + 1);
    expect(provider.contacts.any((c) => c.name == 'Sunita Mehra'), isTrue);
  });
}
