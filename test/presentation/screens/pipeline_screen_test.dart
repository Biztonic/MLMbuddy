import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';
import 'package:mlmbuddy/presentation/screens/pipeline_screen.dart';

void main() {
  testWidgets('PipelineScreen displays 4 pipeline stages (Share, Follow-up, Convert, Repurchase)', (tester) async {
    final repo = MockContactRepository();
    final provider = ContactProvider(repo);
    await provider.loadContacts();

    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider.value(value: provider)],
        child: const MaterialApp(home: PipelineScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Share'), findsWidgets);
    expect(find.textContaining('Follow-up'), findsWidgets);
    expect(find.textContaining('Convert'), findsWidgets);
    expect(find.textContaining('Repurchase'), findsWidgets);
  });
}
