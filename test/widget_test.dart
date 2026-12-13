import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gt7_companion/main.dart';
import 'package:gt7_companion/providers/app_provider.dart';

void main() {
  testWidgets('App builds and switches tabs', (WidgetTester tester) async {
    // Provider must sit above GT7App (as it does in main()); without init()
    // no network fires, so the tabs render with empty data.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppProvider(),
        child: const GT7App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GT7App), findsOneWidget);
    expect(find.text('Buy today'), findsOneWidget);
    // No data and not loading: the error state offers pull-to-refresh.
    expect(find.textContaining('Pull down to try again'), findsWidgets);

    await tester.tap(find.text('Used'));
    await tester.pumpAndSettle();
    expect(find.text('Used cars'), findsOneWidget);

    await tester.tap(find.text('Legend'));
    await tester.pumpAndSettle();
    expect(find.text('Legend cars'), findsOneWidget);

    await tester.tap(find.text('Garage').last);
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load the car list."), findsOneWidget);

    // Settings open from the gear in the Garage header.
    await tester.tap(find.byTooltip('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Cars in catalog'), findsOneWidget);
    expect(find.text('NOTIFICATIONS'), findsOneWidget);
  });

  testWidgets('Language picker switches the UI to French', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = AppProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: provider, child: const GT7App()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    expect(provider.localeCode, 'fr');
    expect(find.text('Réglages'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_locale'), 'fr');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text("À acheter aujourd'hui"), findsOneWidget);
    expect(find.text('Occasion'), findsOneWidget);
    // "Pit board" is a product term and stays untranslated.
    expect(find.text('Pit board'), findsOneWidget);
  });

  test('toggleOwned normalizes ids, persists and updates counts', () async {
    SharedPreferences.setMockInitialValues({
      'owned_cars': ['3454'], // legacy unprefixed id
      'car_list_json_v2':
          '[{"id":"car3454","name":"A"},{"id":"car1","name":"B"}]',
      'last_car_list_updated_v2': DateTime.now().toIso8601String(),
      'gt_data_json': '{"used":{"date":"26-06-29","cars":[]},"legend":{}}',
      'last_updated': DateTime.now().toIso8601String(),
    });
    final p = AppProvider();
    await p.init();
    expect(p.totalCount, 2);
    expect(p.ownedCount, 1);
    expect(p.isOwned('car3454'), isTrue);

    final rev = p.collectionRevision;
    p.toggleOwned('3454'); // dealer-format id un-owns the legacy entry
    expect(p.isOwned('car3454'), isFalse);
    expect(p.ownedCount, 0);
    expect(p.collectionRevision, greaterThan(rev));

    p.toggleOwned('1');
    expect(p.ownedCount, 1);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('owned_cars'), ['car1']);
  });

  test('saved language is restored on init', () async {
    SharedPreferences.setMockInitialValues({
      'app_locale': 'ja',
      'gt_data_json': '{"used":{"date":"26-06-29","cars":[]},"legend":{}}',
      'last_updated': DateTime.now().toIso8601String(),
      'car_list_json_v2': '[{"id":"car1","name":"B"}]',
      'last_car_list_updated_v2': DateTime.now().toIso8601String(),
    });
    final p = AppProvider();
    await p.init();
    expect(p.locale, const Locale('ja'));
    p.setLocaleCode(null);
    expect(p.locale, isNull);
  });
}
