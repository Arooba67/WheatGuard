import 'package:flutter_test/flutter_test.dart';
import 'package:wheat/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Note: This might fail in a real test environment because Firebase isn't initialized,
    // but we're fixing the compilation error here.
    await tester.pumpWidget(const WheatGuardApp());

    // Verify that the app title or some initial text is present
    expect(find.text('WheatGuard'), findsOneWidget);
  });
}
