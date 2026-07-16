import 'package:flutter_test/flutter_test.dart';
import 'package:gt7_companion/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GT7App());
  });
}
