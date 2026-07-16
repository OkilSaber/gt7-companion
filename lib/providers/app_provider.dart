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

  GtData? get gtData => _gtData;
  List<CollectionCar> get collectionCars => _collectionCars;
  Set<String> get ownedCars => _ownedCars;
  bool get isLoadingData => _isLoadingData;
  bool get isLoadingCars => _isLoadingCars;
  String? get dataError => _dataError;
  String? get carListError => _carListError;
  DateTime? get lastUpdated => _lastUpdated;

  int get ownedCount => _collectionCars.where((c) => _ownedCars.contains(c.id)).length;
  int get totalCount => _collectionCars.length;

  List<CollectionCar> get collectionWithOwned => _collectionCars.map((c) {
        c.isOwned = _ownedCars.contains(c.id);
        return c;
      }).toList();

  Future<void> init() async {
    _ownedCars = await _storage.loadOwnedCars();
    _lastUpdated = await _storage.loadLastUpdated();
    await Future.wait([
      _loadGtData(),
      _loadCarList(),
    ]);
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
  }

  Future<void> refreshDealerData() async {
    await _loadGtData(forceRefresh: true);
  }

  void toggleOwned(String carId) {
    if (_ownedCars.contains(carId)) {
      _ownedCars.remove(carId);
    } else {
      _ownedCars.add(carId);
    }
    _storage.saveOwnedCars(_ownedCars);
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
