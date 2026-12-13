// JSON helpers: the feed is third-party, so never trust a field's type. A
// single unexpected value (number instead of string, object instead of list)
// must not abort parsing of the whole payload.
String _str(dynamic v, [String fallback = '']) => v == null ? fallback : v.toString();

String? _strOrNull(dynamic v) => v?.toString();

int _int(dynamic v, [int fallback = 0]) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt() ?? fallback;
  return fallback;
}

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : const <String, dynamic>{};

/// Builds the GT7 thumbnail URL for a car id, accepting both the dealer
/// format ("3454") and the collection format ("car3454").
String gtCarImageUrl(String carid) {
  final id = carid.startsWith('car') ? carid : 'car$carid';
  return 'https://www.gran-turismo.com/common/dist/gt7/carlist/car_thumbnails/$id.png';
}

class GtData {
  final CarSection used;
  final CarSection legend;

  GtData({
    required this.used,
    required this.legend,
  });

  factory GtData.fromJson(Map<String, dynamic> json) => GtData(
        used: CarSection.fromJson(_map(json['used'])),
        legend: CarSection.fromJson(_map(json['legend'])),
      );
}

class CarSection {
  /// Raw dealer-rotation date from the feed, e.g. "26-06-29" (YY-MM-DD).
  final String date;
  final List<CarEntry> cars;

  CarSection({required this.date, required this.cars});

  factory CarSection.fromJson(Map<String, dynamic> json) {
    final rawCars = json['cars'];
    return CarSection(
      date: _str(json['date']),
      cars: [
        if (rawCars is List)
          for (final c in rawCars)
            if (c is Map) CarEntry.fromJson(Map<String, dynamic>.from(c)),
      ],
    );
  }

  /// The rotation date as a UTC calendar day, or null if unparseable.
  /// Accepts both "YY-MM-DD" (what the feed actually sends) and "YYYY-MM-DD".
  DateTime? get parsedDate => parseFeedDate(date);

  static DateTime? parseFeedDate(String raw) {
    final m = RegExp(r'^(\d{2}|\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(raw.trim());
    if (m == null) return null;
    var year = int.parse(m.group(1)!);
    if (year < 100) year += 2000;
    final month = int.parse(m.group(2)!);
    final day = int.parse(m.group(3)!);
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    return DateTime.utc(year, month, day);
  }

  /// Whole days elapsed between the rotation date and [now] (local calendar
  /// day). 0 when the data is from today, or when the date is unknown.
  int daysSinceUpdate(DateTime now) {
    final d = parsedDate;
    if (d == null) return 0;
    final today = DateTime.utc(now.year, now.month, now.day);
    final diff = today.difference(d).inDays;
    return diff < 0 ? 0 : diff;
  }
}

class CarEntry {
  final String carid;
  final String manufacturer;
  final String region;
  final String name;
  final int credits;
  final String state;

  /// Estimated days the car stays at the dealer, counted from the section's
  /// rotation date. The feed uses negative sentinels (e.g. -2) for sold-out
  /// cars, so only meaningful for available cars.
  final int estimateDays;
  final int maxEstimateDays;
  final bool isNew;
  final RewardCar? rewardCar;
  final EngineSwap? engineSwap;
  final String? lotteryCar;

  CarEntry({
    required this.carid,
    required this.manufacturer,
    required this.region,
    required this.name,
    required this.credits,
    required this.state,
    required this.estimateDays,
    int? maxEstimateDays,
    required this.isNew,
    this.rewardCar,
    this.engineSwap,
    this.lotteryCar,
  }) : maxEstimateDays = maxEstimateDays ?? estimateDays;

  bool get isSoldOut => state == 'soldout';
  bool get isLimited => state == 'limited';
  bool get isAvailable => state == 'normal' || state == 'limited';

  String get imageUrl => gtCarImageUrl(carid);

  /// "Daihatsu Copen '02": the feed's names omit the manufacturer.
  String get fullName {
    final m = manufacturer.trim();
    if (m.isEmpty || name.toLowerCase().startsWith(m.toLowerCase())) return name;
    return '$m $name';
  }

  /// Days left at the dealer once [elapsed] days have passed since the feed's
  /// rotation date. Null when not applicable (sold out / sentinel values).
  int? daysLeft(int elapsed) {
    if (!isAvailable || estimateDays < 0) return null;
    final left = estimateDays - elapsed;
    return left < 0 ? 0 : left;
  }

  int? maxDaysLeft(int elapsed) {
    if (!isAvailable || maxEstimateDays < 0) return null;
    final left = maxEstimateDays - elapsed;
    return left < 0 ? 0 : left;
  }

  factory CarEntry.fromJson(Map<String, dynamic> json) {
    final estimate = _int(json['estimatedays']);
    final reward = json['rewardcar'];
    final swap = json['engineswap'];
    return CarEntry(
      carid: _str(json['carid']),
      manufacturer: _str(json['manufacturer']),
      region: _str(json['region']),
      name: _str(json['name']),
      credits: _int(json['credits']),
      state: _str(json['state'], 'normal'),
      estimateDays: estimate,
      maxEstimateDays: _int(json['maxestimatedays'], estimate),
      isNew: json['new'] == true,
      rewardCar: reward is Map ? RewardCar.fromJson(_map(reward)) : null,
      engineSwap: swap is Map ? EngineSwap.fromJson(_map(swap)) : null,
      lotteryCar: _strOrNull(json['lotterycar']),
    );
  }
}

class RewardCar {
  final String type;
  final String name;
  final String? requirement;

  RewardCar({required this.type, required this.name, this.requirement});

  factory RewardCar.fromJson(Map<String, dynamic> json) => RewardCar(
        type: _str(json['type']),
        name: _str(json['name']),
        requirement: _strOrNull(json['requirement']),
      );
}

class EngineSwap {
  final String carid;
  final String manufacturer;
  final String region;
  final String name;
  final String engineName;

  EngineSwap({
    required this.carid,
    required this.manufacturer,
    required this.region,
    required this.name,
    required this.engineName,
  });

  factory EngineSwap.fromJson(Map<String, dynamic> json) => EngineSwap(
        carid: _str(json['carid']),
        manufacturer: _str(json['manufacturer']),
        region: _str(json['region']),
        name: _str(json['name']),
        engineName: _str(json['enginename']),
      );
}

class CollectionCar {
  final String id;
  final String name;
  final String manufacturer;
  final String region;
  final String? imageUrl;

  /// Ownership snapshot, refreshed by [AppProvider] whenever ownership or the
  /// collection changes. Not persisted (ownership lives in its own key).
  bool isOwned;

  CollectionCar({
    required this.id,
    required this.name,
    required this.manufacturer,
    required this.region,
    this.imageUrl,
    this.isOwned = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'manufacturer': manufacturer,
        'region': region,
        'imageUrl': imageUrl,
      };

  factory CollectionCar.fromJson(Map<String, dynamic> json) => CollectionCar(
        id: _str(json['id']),
        name: _str(json['name']),
        manufacturer: _str(json['manufacturer']),
        region: _str(json['region']),
        imageUrl: _strOrNull(json['imageUrl']),
      );
}

/// Normalizes a car id to the collection's "car3454" form, so dealer ids
/// ("3454") and collection ids ("car3454") compare equal.
String normalizeCarId(String carId) =>
    carId.startsWith('car') ? carId : 'car$carId';

/// True if [carId] (in either format) is in [owned] (which may hold either
/// format, for backward compatibility with older saved data).
bool isCarOwned(Set<String> owned, String carId) {
  final withPrefix = normalizeCarId(carId);
  return owned.contains(withPrefix) || owned.contains(withPrefix.substring(3));
}
