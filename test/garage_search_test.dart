import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gt7_companion/l10n/app_localizations.dart';
import 'package:gt7_companion/models/gt_data.dart';
import 'package:gt7_companion/providers/app_provider.dart';
import 'package:gt7_companion/screens/collection_screen.dart';
import 'package:gt7_companion/theme/hud_theme.dart';
import 'package:gt7_companion/widgets/hud_widgets.dart';

void main() {
  setUp(() {
    CarImage.debugDisableNetwork = true;
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('garage search narrows the list and can be cleared', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final provider = AppProvider()
      ..debugSetCollection([
        CollectionCar(id: 'car1', name: "Skyline GT-R (R32) '89", manufacturer: 'Nissan', region: 'jp'),
        CollectionCar(id: 'car2', name: 'Silvia (S15)', manufacturer: 'Nissan', region: 'jp'),
        CollectionCar(id: 'car3', name: 'DS 21 Pallas', manufacturer: 'Citroën', region: 'fr'),
      ]);
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        theme: Hud.theme,
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CollectionScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text("Skyline GT-R (R32) '89"), findsOneWidget);
    expect(find.text('DS 21 Pallas'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nissan skyline');
    await tester.pumpAndSettle();
    expect(find.text("Skyline GT-R (R32) '89"), findsOneWidget);
    expect(find.text('Silvia (S15)'), findsNothing);
    expect(find.text('DS 21 Pallas'), findsNothing);

    await tester.enterText(find.byType(TextField), 'citroen');
    await tester.pumpAndSettle();
    expect(find.text('DS 21 Pallas'), findsOneWidget);
    expect(find.text("Skyline GT-R (R32) '89"), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('DS 21 Pallas'), findsNothing);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.tap(find.text(l10n.clearFilters));
    await tester.pumpAndSettle();
    expect(find.text('DS 21 Pallas'), findsOneWidget);
    expect(find.text('Silvia (S15)'), findsOneWidget);
  });
}
