import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/main.dart';

void main() {
  testWidgets('App boots and renders navigation tabs smoothly', (tester) async {
    await tester.pumpWidget(const MlmBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('Pure List'), findsWidgets);
    expect(find.text('Pipeline'), findsWidgets);
    expect(find.text('Outreach'), findsWidgets);
    expect(find.text('Commons'), findsWidgets);
    expect(find.text('Schedule'), findsWidgets);
  });
}
