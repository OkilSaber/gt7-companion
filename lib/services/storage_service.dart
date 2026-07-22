import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _keyGtData = 'gt_data_json';
  static const _keyCarList = 'car_list_json';
  static const _keyOwnedCars = 'owned_cars';
  static const _keyNotifiedCars = 'notified_cars';
  static const _keyLastUpdated = 'last_updated';
  static const _keyLastCarListUpdated = 'last_car_list_updated';
  static const _keyUsedNotif = 'used_notifications_enabled';
  static const _keyLegendNotif = 'legend_notifications_enabled';

  Future<void> saveGtData(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGtData, json);
  }

  Future<String?> loadGtData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyGtData);
  }

  Future<void> saveCarList(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCarList, json);
  }

  Future<String?> loadCarList() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCarList);
  }

  Future<void> saveOwnedCars(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyOwnedCars, ids.toList());
  }

  Future<Set<String>> loadOwnedCars() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_keyOwnedCars) ?? []).toSet();
  }

  Future<void> saveNotifiedCars(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyNotifiedCars, ids.toList());
  }

  Future<Set<String>> loadNotifiedCars() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_keyNotifiedCars) ?? []).toSet();
  }

  Future<void> saveUsedNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyUsedNotif, enabled);
  }

  Future<bool> loadUsedNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyUsedNotif) ?? true;
  }

  Future<void> saveLegendNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLegendNotif, enabled);
  }

  Future<bool> loadLegendNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLegendNotif) ?? true;
  }

  Future<void> saveLastUpdated(DateTime dt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastUpdated, dt.toIso8601String());
  }

  Future<DateTime?> loadLastUpdated() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_keyLastUpdated);
    return s != null ? DateTime.tryParse(s) : null;
  }

  Future<void> saveLastCarListUpdated(DateTime dt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCarListUpdated, dt.toIso8601String());
  }

  Future<DateTime?> loadLastCarListUpdated() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_keyLastCarListUpdated);
    return s != null ? DateTime.tryParse(s) : null;
  }

  Future<bool> isGtDataStale() async {
    final last = await loadLastUpdated();
    if (last == null) return true;
    return DateTime.now().difference(last) > const Duration(hours: 12);
  }

  Future<bool> isCarListStale() async {
    final last = await loadLastCarListUpdated();
    if (last == null) return true;
    return DateTime.now().difference(last) > const Duration(days: 7);
  }
}
