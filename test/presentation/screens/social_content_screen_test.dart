import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mlmbuddy/data/repositories/mock_social_content_repository.dart';
import 'package:mlmbuddy/presentation/providers/social_content_provider.dart';
import 'package:mlmbuddy/presentation/screens/social_content_screen.dart';

void main() {
  testWidgets('SocialContentScreen renders daily social recommendation and content calendar', (tester) async {
    final repo = MockSocialContentRepository();
    final provider = SocialContentProvider(repo);
    await provider.loadPosts('herbalife');

    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider.value(value: provider)],
        child: const MaterialApp(home: SocialContentScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Today\'s Post'), findsWidgets);
    expect(find.textContaining('7-Day Content Schedule'), findsWidgets);
  });
}
