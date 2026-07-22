import 'package:flutter/foundation.dart';
import '../models/gt_data.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  final _api = ApiService();
  final _storage = StorageService();

  GtData? _gtData;
  List<CollectionCar> _collectionCars = [];
  Set<String> _ownedCars = {};
  bool _isLoadingData = false;
  bool _isLoadingCars = false;
  String? _dataError;
  String? _carListError;
  DateTime? _lastUpdated;
  bool _usedNotifications = true;
  bool _legendNotifications = true;

  GtData? get gtData => _gtData;
  bool get isLoadingData => _isLoadingData;
  bool get isLoadingCars => _isLoadingCars;
  String? get dataError => _dataError;
  String? get carListError => _carListError;
  DateTime? get lastUpdated => _lastUpdated;
  bool get usedNotifications => _usedNotifications;
  bool get legendNotifications => _legendNotifications;

  // Use isOwned (not a raw Set lookup) so counts stay correct even on the
  // scrape-fallback path, where CollectionCar.id is the unprefixed dealer form.
  int get ownedCount => _collectionCars.where((c) => isOwned(c.id)).length;
  int get totalCount => _collectionCars.length;

  List<CollectionCar> get collectionWithOwned => _collectionCars.map((c) {
        c.isOwned = isOwned(c.id);
        return c;
      }).toList();

  Future<void> init() async {
    _ownedCars = await _storage.loadOwnedCars();
    _lastUpdated = await _storage.loadLastUpdated();
    _usedNotifications = await _storage.loadUsedNotificationsEnabled();
    _legendNotifications = await _storage.loadLegendNotificationsEnabled();
    await Future.wait([
      _loadGtData(),
      _loadCarList(),
    ]);
    _ensureCollectionFallback();
  }

  // _loadCarList reads _gtData to decide whether to build the fallback
  // collection, but the two loads run concurrently, so _gtData may still be
  // null when the car-list load finishes. Reconcile once both are done.
  void _ensureCollectionFallback() {
    if (_collectionCars.isEmpty && _gtData != null) {
      _collectionCars = _api.buildFromGtData(_gtData!);
      if (_collectionCars.isNotEmpty) _carListError = null;
      notifyListeners();
    }
  }

  Future<void> _loadGtData({bool forceRefresh = false}) async {
    _isLoadingData = true;
    _dataError = null;
    notifyListeners();

    try {
      _gtData = await _api.fetchGtData(forceRefresh: forceRefresh);
      _lastUpdated = await _storage.loadLastUpdated();
      if (_gtData == null) _dataError = 'Could not load dealer data';
    } catch (e) {
      _dataError = e.toString();
    }

    _isLoadingData = false;
    notifyListeners();
  }

  Future<void> _loadCarList({bool forceRefresh = false}) async {
    _isLoadingCars = true;
    _carListError = null;
    notifyListeners();

    try {
      var cars = await _api.fetchCarList(forceRefresh: forceRefresh);
      if (cars.isEmpty && _gtData != null) {
        cars = _api.buildFromGtData(_gtData!);
      }
      _collectionCars = cars;
      if (cars.isEmpty) _carListError = 'Could not load car list';
    } catch (e) {
      _carListError = e.toString();
      if (_gtData != null) {
        _collectionCars = _api.buildFromGtData(_gtData!);
        _carListError = null;
      }
    }

    _isLoadingCars = false;
    notifyListeners();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      _loadGtData(forceRefresh: true),
      _loadCarList(forceRefresh: true),
    ]);
    _ensureCollectionFallback();
  }

  Future<void> refreshDealerData() async {
    await _loadGtData(forceRefresh: true);
    _ensureCollectionFallback();
  }

  void toggleOwned(String carId) {
    // Normalize to the collection's "car3454" format so ownership stays
    // consistent across the collection and dealer (used/legend) screens,
    // which otherwise pass IDs in different formats.
    final withPrefix = carId.startsWith('car') ? carId : 'car$carId';
    final withoutPrefix = withPrefix.substring(3);
    if (_ownedCars.contains(withPrefix) || _ownedCars.contains(withoutPrefix)) {
      _ownedCars.remove(withPrefix);
      _ownedCars.remove(withoutPrefix);
    } else {
      _ownedCars.add(withPrefix);
    }
    _storage.saveOwnedCars(_ownedCars);
    notifyListeners();
  }

  void setUsedNotifications(bool enabled) {
    _usedNotifications = enabled;
    _storage.saveUsedNotificationsEnabled(enabled);
    notifyListeners();
  }

  void setLegendNotifications(bool enabled) {
    _legendNotifications = enabled;
    _storage.saveLegendNotificationsEnabled(enabled);
    notifyListeners();
  }

  bool isOwned(String carId) {
    // Collection uses "car3454" format, dealer uses "3454" format
    // Check both to ensure cross-screen compatibility
    final withPrefix = carId.startsWith('car') ? carId : 'car$carId';
    final withoutPrefix = carId.startsWith('car') ? carId.substring(3) : carId;
    return _ownedCars.contains(carId) ||
        _ownedCars.contains(withPrefix) ||
        _ownedCars.contains(withoutPrefix);
  }
}
