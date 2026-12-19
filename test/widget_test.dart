import 'package:flutter_test/flutter_test.dart';
import 'package:daily_muhurta/main.dart';

void main() {
  testWidgets('Daily Muhurta app loads',
      (WidgetTester tester) async {
    await tester.pumpWidget(DailyMuhurtaApp());

    expect(find.byType(DailyMuhurtaApp), findsOneWidget);
  });
}
