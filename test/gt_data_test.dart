import 'dart:io';

import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:gt7_companion/l10n/app_localizations.dart';
import 'package:gt7_companion/models/gt_data.dart';
import 'package:gt7_companion/screens/collection_screen.dart';
import 'package:gt7_companion/screens/dealer_cars_screen.dart';
import 'package:gt7_companion/services/api_service.dart';
import 'package:gt7_companion/services/notification_service.dart';
import 'package:gt7_companion/utils/format.dart';

CarEntry _car(
  String id, {
  String state = 'normal',
  int days = 3,
  int? maxDays,
  String name = 'Car',
}) =>
    CarEntry(
      carid: id,
      manufacturer: 'M',
      region: 'jp',
      name: name,
      credits: 10000,
      state: state,
      estimateDays: days,
      maxEstimateDays: maxDays,
      isNew: false,
    );

GtData _data({List<CarEntry> used = const [], List<CarEntry> legend = const []}) =>
    GtData(
      used: CarSection(date: '26-06-29', cars: used),
      legend: CarSection(date: '26-06-29', cars: legend),
    );

void main() {
  group('GtData parsing (data.json sample)', () {
    late GtData data;

    setUpAll(() {
      final raw = File('data.json').readAsStringSync();
      final parsed = ApiService.decodeGtData(raw);
      expect(parsed, isNotNull);
      data = parsed!;
    });

    test('parses both sections', () {
      expect(data.used.cars, hasLength(32));
      expect(data.legend.cars, hasLength(12));
      expect(data.used.date, '26-06-29');
    });

    test('parses nested objects and nullable fields', () {
      final rx7 = data.used.cars.firstWhere((c) => c.carid == '374');
      expect(rx7.isSoldOut, isTrue);
      expect(rx7.rewardCar?.type, 'mission');
      expect(rx7.rewardCar?.requirement, 'gold');
      expect(rx7.engineSwap?.engineName, 'R26B-787B');
      expect(rx7.lotteryCar, isNull);

      expect(data.used.cars.where((c) => c.lotteryCar != null), isNotEmpty);
      expect(data.used.cars.where((c) => c.isNew), hasLength(1));
    });

    test('section date is YY-MM-DD and parses', () {
      expect(data.used.parsedDate, DateTime.utc(2026, 6, 29));
    });
  });

  group('robust parsing', () {
    test('tolerates wrong types and junk entries', () {
      final d = GtData.fromJson({
        'used': {
          'date': 260629,
          'cars': [
            'junk',
            {
              'carid': 12,
              'name': 99,
              'credits': '15000',
              'estimatedays': 2.0,
              'rewardcar': 'not-a-map',
              'engineswap': null,
            },
          ],
        },
        'legend': 'oops',
      });
      expect(d.used.cars, hasLength(1));
      final c = d.used.cars.single;
      expect(c.carid, '12');
      expect(c.name, '99');
      expect(c.credits, 15000);
      expect(c.estimateDays, 2);
      expect(c.maxEstimateDays, 2);
      expect(c.rewardCar, isNull);
      expect(c.state, 'normal');
      expect(d.legend.cars, isEmpty);
    });

    test('decodeGtData rejects non-object payloads', () {
      expect(ApiService.decodeGtData(null), isNull);
      expect(ApiService.decodeGtData(''), isNull);
      expect(ApiService.decodeGtData('[1,2]'), isNull);
      expect(ApiService.decodeGtData('{not json'), isNull);
    });
  });

  group('dates and estimates', () {
    test('parseFeedDate handles both year formats and rejects junk', () {
      expect(CarSection.parseFeedDate('26-06-29'), DateTime.utc(2026, 6, 29));
      expect(CarSection.parseFeedDate('2026-06-29'), DateTime.utc(2026, 6, 29));
      expect(CarSection.parseFeedDate(''), isNull);
      expect(CarSection.parseFeedDate('26-13-01'), isNull);
      expect(CarSection.parseFeedDate('yesterday'), isNull);
    });

    test('daysSinceUpdate counts calendar days and never goes negative', () {
      final s = CarSection(date: '26-06-29', cars: const []);
      expect(s.daysSinceUpdate(DateTime(2026, 6, 29, 23, 59)), 0);
      expect(s.daysSinceUpdate(DateTime(2026, 7, 2, 1)), 3);
      expect(s.daysSinceUpdate(DateTime(2026, 6, 28)), 0);
      expect(CarSection(date: '', cars: const []).daysSinceUpdate(DateTime(2030)), 0);
    });

    test('daysLeft shifts by elapsed days and ignores sold-out sentinels', () {
      expect(_car('1', days: 5).daysLeft(0), 5);
      expect(_car('1', days: 5).daysLeft(2), 3);
      expect(_car('1', days: 1).daysLeft(4), 0);
      expect(_car('1', state: 'soldout', days: -2).daysLeft(0), isNull);
      expect(_car('1', state: 'limited', days: 2).daysLeft(0), 2);
    });

    test('daysChipLabel', () {
      final en = lookupAppLocalizations(const Locale('en'));
      String? label(CarEntry c, int elapsed) => daysChipLabel(en, Departure.of(c, elapsed));
      expect(label(_car('1', days: 3), 0), '3 d');
      expect(label(_car('1', days: 3, maxDays: 5), 0), '3–5 d');
      expect(label(_car('1', days: 0), 0), 'Last day');
      expect(label(_car('1', days: 2), 5), 'Last day');
      expect(label(_car('1', state: 'soldout', days: -2), 0), isNull);

      final fr = lookupAppLocalizations(const Locale('fr'));
      expect(daysChipLabel(fr, Departure.of(_car('1', days: 2), 0)), '2 j');
      expect(daysChipLabel(fr, Departure.of(_car('1', days: 0), 0)), 'Dernier jour');
    });

    test('formatFeedDate', () async {
      await initializeDateFormatting('en');
      expect(formatFeedDate('26-06-29', 'en'), 'Jun 29, 2026');
      expect(formatFeedDate('', 'en'), '—');
      expect(formatFeedDate('garbage', 'en'), 'garbage');
    });

    test('formatCredits groups digits per locale', () {
      expect(formatCredits('en', 1450600), '1,450,600');
      // French groups with a (narrow) no-break space.
      expect(formatCredits('fr', 1450600).replaceAll(RegExp(r'\s'), ' '), '1 450 600');
    });
  });

  group('dealer filter/sort', () {
    final cars = [
      _car('1', state: 'soldout', days: -2, name: 'Sold'),
      _car('2', days: 5, name: 'B'),
      _car('3', state: 'limited', days: 1, name: 'Lim'),
      _car('4', days: 5, name: 'A'),
      _car('5', state: 'soldout', days: 0, name: 'Sold2'),
    ];

    test('available first by days, sold out last, stable tie-break', () {
      final r = applyDealerFilterSort(cars, 'all', (_) => false);
      expect(r.map((c) => c.carid), ['3', '4', '2', '5', '1']);
    });

    test('unknown (negative) estimates sort after real ones', () {
      final list = [
        _car('u', days: -2, name: 'Unknown'),
        _car('t', days: 1, name: 'Tomorrow'),
        _car('w', days: 6, name: 'Week'),
      ];
      expect(
        applyDealerFilterSort(list, 'all', (_) => false).map((c) => c.carid),
        ['t', 'w', 'u'],
      );
    });

    test('filters', () {
      expect(applyDealerFilterSort(cars, 'soldout', (_) => false), hasLength(2));
      expect(applyDealerFilterSort(cars, 'limited', (_) => false).single.carid, '3');
      // Limited stock is still buyable, so it counts as available.
      expect(
        applyDealerFilterSort(cars, 'available', (_) => false).map((c) => c.carid),
        containsAll(['3']),
      );
      expect(
        applyDealerFilterSort(cars, 'available', (_) => false).where((c) => c.isSoldOut),
        isEmpty,
      );
      expect(
        applyDealerFilterSort(cars, 'owned', (id) => id == '4').single.carid,
        '4',
      );
      expect(
        applyDealerFilterSort(cars, 'notowned', (id) => id != '4').single.carid,
        '4',
      );
      expect(applyDealerFilterSort(cars, 'notowned', (id) => id == '4'), hasLength(4));
    });
  });

  group('ownership ids', () {
    test('both id formats match', () {
      expect(isCarOwned({'car3454'}, '3454'), isTrue);
      expect(isCarOwned({'3454'}, 'car3454'), isTrue);
      expect(isCarOwned({'car3454'}, 'car3454'), isTrue);
      expect(isCarOwned({'car345'}, '3454'), isFalse);
      expect(normalizeCarId('12'), 'car12');
      expect(normalizeCarId('car12'), 'car12');
    });

    test('fallback collection uses prefixed ids and dedupes', () {
      final d = _data(used: [_car('7'), _car('7')], legend: [_car('7'), _car('8')]);
      final list = ApiService().buildFromGtData(d);
      expect(list.map((c) => c.id), ['car7', 'car8']);
      expect(list.first.imageUrl, endsWith('/car7.png'));
    });
  });

  group('notification diff', () {
    final d = _data(
      used: [
        _car('1'),
        _car('2', state: 'soldout', days: -2),
        _car('3', state: 'limited', days: 1),
      ],
      legend: [_car('3'), _car('9')],
    );

    test('alerts only new, unowned, available cars, once each', () {
      final r = NotificationService.computeNewAlerts(
        d,
        owned: {'car9'},
        notified: {'1'},
        usedEnabled: true,
        legendEnabled: true,
      );
      expect(r.availableIds, {'1', '3'});
      expect(r.toAlert.map((c) => c.carid), ['3']);
    });

    test('disabled sections still feed the baseline but do not alert', () {
      final r = NotificationService.computeNewAlerts(
        d,
        owned: const {},
        notified: const {},
        usedEnabled: false,
        legendEnabled: true,
      );
      expect(r.availableIds, {'1', '3', '9'});
      expect(r.toAlert.map((c) => c.carid), ['3', '9']);
    });

    test('notification locale: saved choice, then platform, then English', () {
      Locale r(String? saved, String platform) =>
          NotificationService.resolveNotificationLocale(saved, platform);
      expect(r('fr', 'en_US'), const Locale('fr'));
      expect(r(null, 'ja_JP.UTF-8'), const Locale('ja'));
      expect(r(null, 'pt-BR'), const Locale('pt'));
      expect(r(null, 'ko_KR'), const Locale('en'));
      expect(r('xx', 'de_DE'), const Locale('de'));
    });
  });

  group('collection filter/sort', () {
    List<CollectionCar> cars() => [
          CollectionCar(id: 'car3', name: 'b', manufacturer: 'Mazda', region: 'jp'),
          CollectionCar(id: 'car1', name: 'A', manufacturer: 'Mazda', region: 'jp', isOwned: true),
          CollectionCar(id: 'car2', name: 'a', manufacturer: 'BMW', region: 'de'),
        ];

    test('by name case-insensitively; ownership does not move cars', () {
      final r = filterAndSortCollection(cars());
      expect(r.map((c) => c.id), ['car1', 'car2', 'car3']);
    });

    test('brand sort ties broken by name', () {
      final r = filterAndSortCollection(cars(), sortBy: 'brand');
      expect(r.map((c) => c.id), ['car2', 'car1', 'car3']);
    });

    test('search matches brand + model words, ignoring accents and punctuation', () {
      final list = [
        CollectionCar(id: 'car10', name: "Skyline GT-R V·spec II (R32) '94", manufacturer: 'Nissan', region: 'jp'),
        CollectionCar(id: 'car11', name: 'DS 21 Pallas', manufacturer: 'Citroën', region: 'fr'),
        CollectionCar(id: 'car12', name: 'Silvia', manufacturer: 'Nissan', region: 'jp'),
      ];
      expect(filterAndSortCollection(list, query: 'nissan skyline').single.id, 'car10');
      expect(filterAndSortCollection(list, query: 'gt-r r32').single.id, 'car10');
      expect(filterAndSortCollection(list, query: 'citroen').single.id, 'car11');
      expect(filterAndSortCollection(list, query: 'CITROËN ds').single.id, 'car11');
      expect(filterAndSortCollection(list, query: 'nissan'), hasLength(2));
      expect(filterAndSortCollection(list, query: 'nissan ferrari'), isEmpty);
    });

    test('search, region and owned filters', () {
      expect(filterAndSortCollection(cars(), query: ' bmw ').single.id, 'car2');
      expect(filterAndSortCollection(cars(), region: 'jp'), hasLength(2));
      expect(filterAndSortCollection(cars(), ownedOnly: true).single.id, 'car1');
    });

    test('"other" region groups every region without its own chip', () {
      final list = [
        ...cars(),
        CollectionCar(id: 'car4', name: 'X', manufacturer: 'Koenigsegg', region: 'se'),
        CollectionCar(id: 'car5', name: 'Y', manufacturer: 'Generic', region: 'other'),
      ];
      expect(filterAndSortCollection(list, region: 'other').map((c) => c.id), ['car4', 'car5']);
      final progress = regionProgress(list);
      expect(progress.map((p) => p.region), ['jp', 'de', 'other']);
      expect(progress.first.owned, 1);
      expect(progress.first.total, 2);
    });
  });
}
