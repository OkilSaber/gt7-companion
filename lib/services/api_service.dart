import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/gt_data.dart';
import 'storage_service.dart';

class ApiService {
  static const _gtDataUrl = 'https://ddm999.github.io/gt7info/data.json';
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
      final cached = _tryDecodeGtData(await _storage.loadGtData());
      final stale = await _storage.isGtDataStale();
      if (cached != null && !stale) return cached;
    }

    try {
      final resp = await http
          .get(Uri.parse(_gtDataUrl))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode == 200) {
        final body = _utf8Body(resp);
        final data = GtData.fromJson(jsonDecode(body));
        // Only cache what actually parsed, so a bad payload can't poison it.
        await _storage.saveGtData(body);
        await _storage.saveLastUpdated(DateTime.now());
        return data;
      }
    } catch (_) {}

    // Fall back to cache (even if stale) when the network fails.
    return _tryDecodeGtData(await _storage.loadGtData());
  }

  GtData? _tryDecodeGtData(String? json) {
    if (json == null) return null;
    try {
      return GtData.fromJson(jsonDecode(json));
    } catch (_) {
      return null; // corrupt cache: ignore so we retry the network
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
      final list = jsonDecode(json) as List<dynamic>;
      return list.map((e) => CollectionCar.fromJson(e)).toList();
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
            RegExp(r'(tnr\d+):\{[^}]*name:"([^"]+)"'),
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
            RegExp(r'(carctry\d+):\{[^}]*name:"([^"]+)"'),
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
      'import\\("\\./($escaped-[A-Za-z0-9_-]+\\.js)"\\)',
    ).firstMatch(entryJs);
    return m != null ? '$_gtAssetBase${m.group(1)!}' : null;
  }

  Map<String, String> _parseLookup(String js, RegExp pattern) {
    final map = <String, String>{};
    for (final m in pattern.allMatches(js)) {
      map[m.group(1)!] = m.group(2)!.trim();
    }
    return map;
  }

  List<CollectionCar> _parseCarsJs(
    String js,
    Map<String, String> tuners,
    Map<String, String> countries,
  ) {
    final cars = <CollectionCar>[];
    // Each car block: car102:{field:"val",...,id:"car102",...}
    // Values never contain '}' so [^}]+ is safe
    final carPattern = RegExp(r'(car\d+):\{([^}]+)\}');

    for (final m in carPattern.allMatches(js)) {
      final id = m.group(1)!;
      final block = m.group(2)!;

      final name =
          RegExp(r'nameLong:"([^"]+)"').firstMatch(block)?.group(1);
      if (name == null) continue;

      final mfrId =
          RegExp(r'manufacturerId:"([^"]+)"').firstMatch(block)?.group(1) ??
          '';
      final ctryId =
          RegExp(r'countryId:"([^"]+)"').firstMatch(block)?.group(1) ?? '';

      final manufacturer = tuners[mfrId] ?? '';
      final country = countries[ctryId] ?? '';
      final region = _regionFromCountry(country);

      cars.add(CollectionCar(
        id: id,
        name: name,
        manufacturer: manufacturer,
        region: region,
        imageUrl: _gtCarImageUrl(id),
      ));
    }

    return cars;
  }

  String _regionFromCountry(String country) {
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
      case 'Korea':
        return 'other';
      default:
        return 'other';
    }
  }

  /// Build collection cars from GT data as fallback when scraping fails
  List<CollectionCar> buildFromGtData(GtData data) {
    final seen = <String>{};
    final cars = <CollectionCar>[];

    void addCar(CarEntry c) {
      if (seen.contains(c.carid)) return;
      seen.add(c.carid);
      cars.add(CollectionCar(
        // Match the scrape path's "car3454" id format so ownership/counts
        // stay consistent regardless of which path built the collection.
        id: c.carid.startsWith('car') ? c.carid : 'car${c.carid}',
        name: c.name,
        manufacturer: c.manufacturer,
        region: c.region,
        imageUrl: _gtCarImageUrl(c.carid),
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

  String _gtCarImageUrl(String carid) {
    final id = carid.startsWith('car') ? carid : 'car$carid';
    return 'https://www.gran-turismo.com/common/dist/gt7/carlist/car_thumbnails/$id.png';
  }
}
