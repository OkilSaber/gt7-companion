import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import '../models/gt_data.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  AppProvider({ApiService? api, StorageService? storage})
      : _api = api ?? ApiService(),
        _storage = storage ?? StorageService();

  final ApiService _api;
  final StorageService _storage;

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
  String? _localeCode;
  int _ownedCount = 0;
  int _collectionRevision = 0;
  bool _disposed = false;

  // In-flight loads, so overlapping triggers (startup, pull-to-refresh, the
  // About buttons, app resume) share one request instead of racing each other
  // and flipping the loading flags out of order.
  Future<void>? _gtDataLoad;
  Future<void>? _carListLoad;

  GtData? get gtData => _gtData;
  bool get isLoadingData => _isLoadingData;
  bool get isLoadingCars => _isLoadingCars;
  String? get dataError => _dataError;
  String? get carListError => _carListError;
  DateTime? get lastUpdated => _lastUpdated;
  bool get usedNotifications => _usedNotifications;
  bool get legendNotifications => _legendNotifications;

  /// Language chosen in Settings, or null to follow the system.
  String? get localeCode => _localeCode;
  Locale? get locale => _localeCode == null ? null : Locale(_localeCode!);

  int get ownedCount => _ownedCount;
  int get totalCount => _collectionCars.length;

  /// Bumped whenever the collection list or ownership changes, so screens can
  /// cache derived (filtered/sorted) lists instead of recomputing on every
  /// unrelated notification.
  int get collectionRevision => _collectionRevision;

  /// Collection cars with an up-to-date [CollectionCar.isOwned] flag.
  List<CollectionCar> get collectionWithOwned =>
      List.unmodifiable(_collectionCars);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> init() async {
    try {
      _ownedCars = await _storage.loadOwnedCars();
      _lastUpdated = await _storage.loadLastUpdated();
      _usedNotifications = await _storage.loadUsedNotificationsEnabled();
      _legendNotifications = await _storage.loadLegendNotificationsEnabled();
      _localeCode = await _storage.loadLocaleCode();
    } catch (e) {
      debugPrint('GT7 failed to load preferences: $e');
    }
    _notify();
    await Future.wait([
      _loadGtData(),
      _loadCarList(),
    ]);
    _ensureCollectionFallback();
  }

  /// Called when the app returns to the foreground. Picks up data written by
  /// the background isolate and refetches if the cache went stale while the
  /// app was suspended.
  Future<void> onResume() async {
    try {
      await _storage.reload();
      _lastUpdated = await _storage.loadLastUpdated();
    } catch (_) {}
    await _loadGtData();
    _ensureCollectionFallback();
  }

  // _loadCarList reads _gtData to decide whether to build the fallback
  // collection, but the two loads run concurrently, so _gtData may still be
  // null when the car-list load finishes. Reconcile once both are done.
  void _ensureCollectionFallback() {
    if (_collectionCars.isEmpty && _gtData != null) {
      _setCollection(_api.buildFromGtData(_gtData!));
      if (_collectionCars.isNotEmpty) _carListError = null;
      _notify();
    }
  }

  void _setCollection(List<CollectionCar> cars) {
    _collectionCars = cars;
    _refreshOwnership();
  }

  /// Recomputes the per-car owned flags and count once, instead of on every
  /// getter call during build.
  void _refreshOwnership() {
    var count = 0;
    for (final c in _collectionCars) {
      c.isOwned = isCarOwned(_ownedCars, c.id);
      if (c.isOwned) count++;
    }
    _ownedCount = count;
    _collectionRevision++;
  }

  Future<void> _loadGtData({bool forceRefresh = false}) {
    final inFlight = _gtDataLoad;
    // A forced refresh must not be satisfied by a non-forced load that may
    // just return cache; otherwise join the running load.
    if (inFlight != null && !forceRefresh) return inFlight;
    final load = (inFlight ?? Future.value())
        .then((_) => _doLoadGtData(forceRefresh: forceRefresh));
    _gtDataLoad = load;
    return load.whenComplete(() {
      if (identical(_gtDataLoad, load)) _gtDataLoad = null;
    });
  }

  Future<void> _doLoadGtData({bool forceRefresh = false}) async {
    _isLoadingData = true;
    _dataError = null;
    _notify();

    try {
      final data = await _api.fetchGtData(forceRefresh: forceRefresh);
      // Keep previously loaded data if this attempt produced nothing.
      if (data != null) _gtData = data;
      _lastUpdated = await _storage.loadLastUpdated();
      if (data == null) _dataError = 'Could not load dealer data';
    } catch (e) {
      _dataError = e.toString();
    }

    _isLoadingData = false;
    _notify();
  }

  Future<void> _loadCarList({bool forceRefresh = false}) {
    final inFlight = _carListLoad;
    if (inFlight != null && !forceRefresh) return inFlight;
    final load = (inFlight ?? Future.value())
        .then((_) => _doLoadCarList(forceRefresh: forceRefresh));
    _carListLoad = load;
    return load.whenComplete(() {
      if (identical(_carListLoad, load)) _carListLoad = null;
    });
  }

  Future<void> _doLoadCarList({bool forceRefresh = false}) async {
    _isLoadingCars = true;
    _carListError = null;
    _notify();

    try {
      var cars = await _api.fetchCarList(forceRefresh: forceRefresh);
      if (cars.isEmpty && _gtData != null) {
        cars = _api.buildFromGtData(_gtData!);
      }
      // Don't wipe a good list because a refresh failed.
      if (cars.isNotEmpty || _collectionCars.isEmpty) _setCollection(cars);
      if (_collectionCars.isEmpty) _carListError = 'Could not load car list';
    } catch (e) {
      _carListError = e.toString();
      if (_collectionCars.isEmpty && _gtData != null) {
        _setCollection(_api.buildFromGtData(_gtData!));
        _carListError = null;
      }
    }

    _isLoadingCars = false;
    _notify();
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
    final withPrefix = normalizeCarId(carId);
    final withoutPrefix = withPrefix.substring(3);
    if (isCarOwned(_ownedCars, withPrefix)) {
      _ownedCars.remove(withPrefix);
      _ownedCars.remove(withoutPrefix);
    } else {
      _ownedCars.add(withPrefix);
    }
    _refreshOwnership();
    unawaited(_storage.saveOwnedCars(Set.of(_ownedCars)));
    _notify();
  }

  void setUsedNotifications(bool enabled) {
    _usedNotifications = enabled;
    unawaited(_storage.saveUsedNotificationsEnabled(enabled));
    _notify();
  }

  void setLegendNotifications(bool enabled) {
    _legendNotifications = enabled;
    unawaited(_storage.saveLegendNotificationsEnabled(enabled));
    _notify();
  }

  void setLocaleCode(String? code) {
    if (code == _localeCode) return;
    _localeCode = code;
    unawaited(_storage.saveLocaleCode(code));
    _notify();
  }

  /// Test hook: installs dealer data without going through the network/cache.
  @visibleForTesting
  @visibleForTesting
  void debugSetCollection(List<CollectionCar> cars) {
    _setCollection(cars);
    _notify();
  }

  void debugSetGtData(GtData data) {
    _gtData = data;
    _notify();
  }

  /// Accepts either the dealer ("3454") or collection ("car3454") id format.
  bool isOwned(String carId) => isCarOwned(_ownedCars, carId);
}
