import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gt7_companion/l10n/app_localizations.dart';
import 'package:gt7_companion/models/gt_data.dart';
import 'package:gt7_companion/providers/app_provider.dart';
import 'package:gt7_companion/screens/dealer_cars_screen.dart';
import 'package:gt7_companion/screens/pit_board_screen.dart';
import 'package:gt7_companion/theme/hud_theme.dart';
import 'package:gt7_companion/widgets/dealer_car_row.dart';
import 'package:gt7_companion/widgets/hud_widgets.dart';

CarEntry _car(String id, String name, int credits, int days,
        {String state = 'normal', int? maxDays}) =>
    CarEntry(
      carid: id,
      manufacturer: 'Maker',
      region: 'jp',
      name: name,
      credits: credits,
      state: state,
      estimateDays: days,
      maxEstimateDays: maxDays,
      isNew: false,
    );

/// Feed dated today, so the estimates are not shifted.
GtData _feed({required List<CarEntry> used, required List<CarEntry> legend}) {
  final today = DateFormat('yy-MM-dd').format(DateTime.now());
  return GtData(
    used: CarSection(date: today, cars: used),
    legend: CarSection(date: today, cars: legend),
  );
}

Widget _app(AppProvider provider, {Locale locale = const Locale('en')}) =>
    ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        theme: Hud.theme,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PitBoardScreen(),
      ),
    );

void main() {
  setUp(() {
    CarImage.debugDisableNetwork = true;
    SharedPreferences.setMockInitialValues({});
  });

  final data = _feed(
    used: [
      _car('1', 'Two Days Cheap', 50000, 2),
      _car('2', 'One Day', 49800, 1),
      _car('3', 'Owned Last Day', 999999, 0),
      _car('4', 'Sold Out', 10000, 0, state: 'soldout'),
      _car('5', 'Five Days', 30000, 5),
      _car('6', 'Two Days Pricey', 398300, 2, state: 'limited'),
    ],
    legend: [
      _car('10', 'Legend Last Day', 740000, 0),
      _car('11', 'Legend Week', 2000000, 7),
      // Listed in both dealers: counted once.
      _car('2', 'One Day', 49800, 1),
    ],
  );

  test('computePitBoard ranks by urgency and excludes owned / sold out', () {
    final board = computePitBoard(data, DateTime.now(), (id) => id == '3');
    expect(board.hero!.car.carid, '10');
    expect(board.hero!.section, DealerSection.legend);
    expect(board.leaving.map((e) => e.car.carid), ['10', '2', '6', '1']);
    expect(board.leavingTotal, 740000 + 49800 + 398300 + 50000);
    expect(board.rows.map((e) => e.car.carid), ['2', '6', '1']);
  });

  test('when nothing leaves within 48h, rows show the next departures', () {
    final calm = _feed(
      used: [_car('1', 'A', 1000, 5), _car('2', 'B', 2000, 3), _car('3', 'C', 3000, 9)],
      legend: const [],
    );
    final board = computePitBoard(calm, DateTime.now(), (_) => false);
    expect(board.leaving, isEmpty);
    expect(board.hero!.car.carid, '2');
    expect(board.rows.map((e) => e.car.carid), ['1', '3']);
  });

  testWidgets('Pit board shows hero, urgency-ordered rows and the total', (tester) async {
    final provider = AppProvider()..toggleOwned('3');
    provider.debugSetGtData(data);
    await tester.pumpWidget(_app(provider));
    await tester.pumpAndSettle();

    // Hero: the legend car on its last day.
    final hero = find.byKey(const ValueKey('pitBoardHero'));
    expect(find.descendant(of: hero, matching: find.text('Legend Last Day')), findsOneWidget);
    expect(find.descendant(of: hero, matching: find.text('740,000')), findsOneWidget);
    expect(find.descendant(of: hero, matching: find.text('LAST DAY')), findsOneWidget);

    expect(find.text('LEAVING WITHIN 48H · 4'), findsOneWidget);
    final total = tester.widget<Text>(find.byKey(const ValueKey('pitBoardTotal')));
    expect(total.data, 'Σ 1,238,100');

    final rows = tester.widgetList<DealerCarRow>(find.byType(DealerCarRow)).toList();
    expect(rows.map((r) => r.car.fullName), ['Maker One Day', 'Maker Two Days Pricey', 'Maker Two Days Cheap']);
    expect(find.text('Maker Owned Last Day'), findsNothing);
    expect(find.text('Maker Sold Out'), findsNothing);
    expect(find.text('Maker Five Days'), findsNothing);
  });

  testWidgets('Pit board formats credits for French', (tester) async {
    final provider = AppProvider()..debugSetGtData(data);
    await tester.pumpWidget(_app(provider, locale: const Locale('fr')));
    await tester.pumpAndSettle();

    expect(find.text("À acheter aujourd'hui"), findsOneWidget);
    expect(find.text('PART SOUS 48 H · 5'), findsOneWidget);
    final total = tester.widget<Text>(find.byKey(const ValueKey('pitBoardTotal')));
    expect(total.data!.replaceAll(RegExp(r'\s'), ' '), 'Σ 2 238 099');
  });
}
