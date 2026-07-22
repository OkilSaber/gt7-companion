import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:gt7_companion/main.dart';
import 'package:gt7_companion/providers/app_provider.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    // Provider must sit above GT7App (as it does in main()); without init()
    // no network fires, so the tabs render with empty data.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppProvider(),
        child: const GT7App(),
      ),
    );

    expect(find.byType(GT7App), findsOneWidget);
    expect(find.text('USED CARS'), findsOneWidget);
  });
}
