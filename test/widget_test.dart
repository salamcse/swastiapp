import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:swasti_app/main.dart';

void main() {
  testWidgets('App boots to the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SwastiApp()));
    // Flush past TokenStorage's 5s read timeout so no real Timer is left
    // pending when the test tears down.
    await tester.pump(const Duration(seconds: 6));

    expect(find.text('Swasti Health'), findsOneWidget);
  });
}
