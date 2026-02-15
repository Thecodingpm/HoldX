import 'package:flutter_test/flutter_test.dart';
import 'package:holdx/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const HoldXApp());
    await tester.pumpAndSettle();
    
    // Verify splash screen appears
    expect(find.text('HoldX'), findsOneWidget);
  });
}
