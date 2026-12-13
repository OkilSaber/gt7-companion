import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/gt_data.dart';
import 'storage_service.dart';

class ApiService {
  static const gtDataUrl = 'https://ddm999.github.io/gt7info/data.json';
  static const _carListPageUrl = 'https://www.gran-turismo.com/gb/gt7/carlist/';
  static const _gtAssetBase =
      'https://www.gran-turismo.com/common/dist/gt7/carlist/assets/';

  final StorageService _storage = StorageService();

  /// Decodes a response body as UTF-8. The `http` package falls back to
  /// Latin-1 when the response omits a charset, which mangles accented
  /// characters (e.g. "Citroën" -> "CitroÃ«n").
  static String _utf8Body(http.Response r) =>
      utf8.decode(r.bodyBytes, allowMalformed: true);

  Future<GtData?> fetchGtData({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = decodeGtData(await _storage.loadGtData());
      final stale = await _storage.isGtDataStale();
      if (cached != null && !stale) return cached;
    }

    final fresh = await fetchFreshGtData();
    if (fresh != null) return fresh;

    // Fall back to cache (even if stale) when the network fails.
    return decodeGtData(await _storage.loadGtData());
  }

  /// Downloads, parses and caches the dealer feed. Returns null on any
  /// network/HTTP/parse failure, without touching the cache. Used directly by
  /// the background task, which must not act on stale cached data.
  Future<GtData?> fetchFreshGtData() async {
    try {
      final resp = await http
          .get(Uri.parse(gtDataUrl))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return null;
      final body = _utf8Body(resp);
      final data = decodeGtData(body);
      // Only cache what actually parsed, so a bad payload can't poison it.
      if (data == null) return null;
      await _storage.saveGtData(body);
      await _storage.saveLastUpdated(DateTime.now());
      return data;
    } catch (_) {
      return null;
    }
  }

  /// Parses a raw feed payload; null if it is missing or malformed.
  static GtData? decodeGtData(String? json) {
    if (json == null || json.isEmpty) return null;
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) return null;
      return GtData.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null; // corrupt payload/cache: ignore so we retry the network
    }
  }

  Future<List<CollectionCar>> fetchCarList({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _tryDecodeCarList(await _storage.loadCarList());
      final stale = await _storage.isCarListStale();
      if (cached != null && !stale) return cached;
    }

    try {
      final cars = await _scrapeCarList();
      if (cars.isNotEmpty) {
        final json = jsonEncode(cars.map((c) => c.toJson()).toList());
        await _storage.saveCarList(json);
        await _storage.saveLastCarListUpdated(DateTime.now());
        return cars;
      }
    } catch (_) {}

    return _tryDecodeCarList(await _storage.loadCarList()) ?? [];
  }

  List<CollectionCar>? _tryDecodeCarList(String? json) {
    if (json == null) return null;
    try {
      final list = jsonDecode(json);
      if (list is! List) return null;
      final cars = [
        for (final e in list)
          if (e is Map) CollectionCar.fromJson(Map<String, dynamic>.from(e)),
      ];
      // An empty cached list is useless: treat it as a miss.
      return cars.isEmpty ? null : cars;
    } catch (_) {
      return null; // corrupt cache: ignore so we retry the scrape
    }
  }

  /// Fetches the full GT7 car list by:
  /// 1. Loading the carlist page to discover the current entry-script URL
  /// 2. Parsing the entry script to find the hashed cars/tuners/countries chunk names
  /// 3. Fetching and parsing those chunks
  Future<List<CollectionCar>> _scrapeCarList() async {
    const headers = {
      'User-Agent':
          'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 Chrome/120',
      'Accept': 'text/html,*/*',
    };

    // Step 1: get page HTML to find entry script
    final pageResp = await http
        .get(Uri.parse(_carListPageUrl), headers: headers)
        .timeout(const Duration(seconds: 15));
    if (pageResp.statusCode != 200) return [];

    final entryMatch = RegExp(
      r'src="(/common/dist/gt7/carlist/assets/[^"]+\.js)"',
    ).firstMatch(_utf8Body(pageResp));
    if (entryMatch == null) return [];

    // Step 2: fetch entry bundle to find chunk filenames
    final entryUrl = 'https://www.gran-turismo.com${entryMatch.group(1)!}';
    final entryResp = await http
        .get(Uri.parse(entryUrl))
        .timeout(const Duration(seconds: 25));
    if (entryResp.statusCode != 200) return [];

    final entryBody = _utf8Body(entryResp);
    final carsUrl = _chunkUrl('cars.gb', entryBody);
    final tunersUrl = _chunkUrl('tuners.gb', entryBody);
    final countriesUrl = _chunkUrl('countries.gb', entryBody);

    if (carsUrl == null) return [];

    // Step 3: fetch and parse lookup tables
    Map<String, String> tunerNames = {};
    Map<String, String> countryNames = {};

    if (tunersUrl != null) {
      try {
        final r = await http
            .get(Uri.parse(tunersUrl))
            .timeout(const Duration(seconds: 15));
        if (r.statusCode == 200) {
          tunerNames = _parseLookup(
            _utf8Body(r),
            lookupPattern('tnr'),
          );
        }
      } catch (_) {}
    }

    if (countriesUrl != null) {
      try {
        final r = await http
            .get(Uri.parse(countriesUrl))
            .timeout(const Duration(seconds: 15));
        if (r.statusCode == 200) {
          countryNames = _parseLookup(
            _utf8Body(r),
            lookupPattern('carctry'),
          );
        }
      } catch (_) {}
    }

    // Step 4: fetch and parse car catalog (~330 KB)
    final carsResp = await http
        .get(Uri.parse(carsUrl))
        .timeout(const Duration(seconds: 30));
    if (carsResp.statusCode != 200) return [];

    return _parseCarsJs(_utf8Body(carsResp), tunerNames, countryNames);
  }

  String? _chunkUrl(String name, String entryJs) {
    // Escape the literal '.' in names like "cars.gb" so it isn't a wildcard.
    final escaped = name.replaceAll('.', r'\.');
    final m = RegExp(
      // The bundler has used both "…" and `…` for import specifiers.
      'import\\(["\'`]\\./($escaped-[A-Za-z0-9_-]+\\.js)["\'`]\\)',
    ).firstMatch(entryJs);
    return m != null ? '$_gtAssetBase${m.group(1)!}' : null;
  }

  /// A JS string literal in any of the three quote styles, for use after one
  /// capturing group: group 2 is the quote, group 3 the content. The closing
  /// quote must match the opening one because car names contain apostrophes
  /// ("Skyline GT-R '89").
  static const _jsString = r'''(["'`])(.*?)\2''';

  Map<String, String> _parseLookup(String js, RegExp pattern) =>
      parseLookupForTest(js, pattern);

  @visibleForTesting
  static Map<String, String> parseLookupForTest(String js, RegExp pattern) {
    final map = <String, String>{};
    for (final m in pattern.allMatches(js)) {
      map[m.group(1)!] = m.group(3)!.trim();
    }
    return map;
  }

  @visibleForTesting
  static RegExp lookupPattern(String prefix) =>
      RegExp('($prefix\\d+):\\{[^}]*\\bname:$_jsString');

  static String? _field(String block, String key) =>
      RegExp('\\b$key:' r'''(["'`])(.*?)\1''').firstMatch(block)?.group(2);

  List<CollectionCar> _parseCarsJs(
    String js,
    Map<String, String> tuners,
    Map<String, String> countries,
  ) =>
      parseCarsJs(js, tuners, countries);

  @visibleForTesting
  static List<CollectionCar> parseCarsJs(
    String js,
    Map<String, String> tuners,
    Map<String, String> countries,
  ) {
    final cars = <CollectionCar>[];
    // Each car block: car102:{field:`val`,...,id:`car102`,...}
    // Values never contain '}' so [^}]+ is safe.
    final carPattern = RegExp(r'\b(car\d+):\{([^}]+)\}');
    final seen = <String>{};

    for (final m in carPattern.allMatches(js)) {
      final id = m.group(1)!;
      if (!seen.add(id)) continue;
      final block = m.group(2)!;

      var name = _field(block, 'nameLong')?.trim();
      if (name == null || name.isEmpty) continue;

      final mfrId = _field(block, 'manufacturerId') ?? '';
      final ctryId = _field(block, 'countryId') ?? '';

      final manufacturer = tuners[mfrId] ?? '';
      final country = countries[ctryId] ?? '';
      final region = _regionFromCountry(country);

      // nameLong repeats the brand ("Nissan Skyline GT-R '89"); the dealer
      // feed and the UI keep brand and model apart, so strip it.
      if (manufacturer.isNotEmpty &&
          name.toLowerCase().startsWith('${manufacturer.toLowerCase()} ')) {
        name = name.substring(manufacturer.length + 1).trim();
      }

      cars.add(CollectionCar(
        id: id,
        name: name,
        manufacturer: manufacturer,
        region: region,
        imageUrl: gtCarImageUrl(id),
      ));
    }

    return cars;
  }

  static String _regionFromCountry(String country) {
    switch (country) {
      case 'Japan':
        return 'jp';
      case 'United States':
        return 'us';
      case 'United Kingdom':
        return 'gb';
      case 'Germany':
      case 'Austria':
        return 'de';
      case 'France':
        return 'fr';
      case 'Italy':
        return 'it';
      default:
        return 'other';
    }
  }

  /// Build collection cars from GT data as fallback when scraping fails
  List<CollectionCar> buildFromGtData(GtData data) {
    final seen = <String>{};
    final cars = <CollectionCar>[];

    void addCar(CarEntry c) {
      if (c.carid.isEmpty || !seen.add(c.carid)) return;
      cars.add(CollectionCar(
        // Match the scrape path's "car3454" id format so ownership/counts
        // stay consistent regardless of which path built the collection.
        id: normalizeCarId(c.carid),
        name: c.name,
        manufacturer: c.manufacturer,
        region: c.region,
        imageUrl: gtCarImageUrl(c.carid),
      ));
    }

    for (final c in data.used.cars) {
      addCar(c);
    }
    for (final c in data.legend.cars) {
      addCar(c);
    }
    return cars;
  }
}
