import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/main.dart';

void main() {
  testWidgets('App integrates social hub and booking lead pipeline smoothly', (tester) async {
    await tester.pumpWidget(const MlmBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('Pure List'), findsWidgets);
    expect(find.text('Pipeline'), findsWidgets);
    expect(find.text('Outreach'), findsWidgets);
    expect(find.text('Social'), findsWidgets);
    expect(find.text('Commons'), findsWidgets);
    expect(find.text('Schedule'), findsWidgets);
  });
}
