class GtData {
  final CarSection used;
  final CarSection legend;

  GtData({
    required this.used,
    required this.legend,
  });

  factory GtData.fromJson(Map<String, dynamic> json) => GtData(
        used: CarSection.fromJson(json['used'] ?? {}),
        legend: CarSection.fromJson(json['legend'] ?? {}),
      );
}

class CarSection {
  final String date;
  final List<CarEntry> cars;

  CarSection({required this.date, required this.cars});

  factory CarSection.fromJson(Map<String, dynamic> json) => CarSection(
        date: json['date'] ?? '',
        cars: (json['cars'] as List<dynamic>? ?? [])
            .map((c) => CarEntry.fromJson(c))
            .toList(),
      );
}

class CarEntry {
  final String carid;
  final String manufacturer;
  final String region;
  final String name;
  final int credits;
  final String state;
  final int estimateDays;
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
    required this.isNew,
    this.rewardCar,
    this.engineSwap,
    this.lotteryCar,
  });

  bool get isSoldOut => state == 'soldout';
  bool get isLimited => state == 'limited';
  bool get isAvailable => state == 'normal' || state == 'limited';

  factory CarEntry.fromJson(Map<String, dynamic> json) => CarEntry(
        carid: json['carid']?.toString() ?? '',
        manufacturer: json['manufacturer'] ?? '',
        region: json['region'] ?? '',
        name: json['name'] ?? '',
        // Use num (not `as int`) so a JSON value like 1500000.0 doesn't throw
        // and abort parsing of the entire feed.
        credits: (json['credits'] as num?)?.toInt() ?? 0,
        state: json['state'] ?? 'normal',
        estimateDays: (json['estimatedays'] as num?)?.toInt() ?? 0,
        isNew: json['new'] == true,
        rewardCar: json['rewardcar'] != null
            ? RewardCar.fromJson(json['rewardcar'])
            : null,
        engineSwap: json['engineswap'] != null
            ? EngineSwap.fromJson(json['engineswap'])
            : null,
        lotteryCar: json['lotterycar']?.toString(),
      );
}

class RewardCar {
  final String type;
  final String name;
  final String? requirement;

  RewardCar({required this.type, required this.name, this.requirement});

  factory RewardCar.fromJson(Map<String, dynamic> json) => RewardCar(
        type: json['type'] ?? '',
        name: json['name']?.toString() ?? '',
        requirement: json['requirement']?.toString(),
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
        carid: json['carid']?.toString() ?? '',
        manufacturer: json['manufacturer'] ?? '',
        region: json['region'] ?? '',
        name: json['name'] ?? '',
        engineName: json['enginename'] ?? '',
      );
}

class CollectionCar {
  final String id;
  final String name;
  final String manufacturer;
  final String region;
  final String? imageUrl;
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
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        manufacturer: json['manufacturer'] ?? '',
        region: json['region'] ?? '',
        imageUrl: json['imageUrl'],
      );
}
