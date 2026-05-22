import 'package:flutter_test/flutter_test.dart';

import 'package:world_clock/main.dart';

void main() {
  testWidgets('App loads and displays dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const WorldClockApp());
    await tester.pumpAndSettle();
    expect(find.text('World Dashboard'), findsWidgets);
  });
}
