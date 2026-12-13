import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _keyGtData = 'gt_data_json';
  // v2: names no longer repeat the brand (catalog parser rewrite).
  static const _keyCarList = 'car_list_json_v2';
  static const _keyOwnedCars = 'owned_cars';
  static const _keyNotifiedCars = 'notified_cars';
  static const _keyLastUpdated = 'last_updated';
  static const _keyLastCarListUpdated = 'last_car_list_updated_v2';
  static const _keyUsedNotif = 'used_notifications_enabled';
  static const _keyLegendNotif = 'legend_notifications_enabled';
  static const _keyLocale = 'app_locale';

  /// Re-reads values from disk. Each isolate keeps its own in-memory copy of
  /// SharedPreferences, so writes made by the background (workmanager) isolate
  /// are invisible to the UI isolate until this is called.
  Future<void> reload() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
  }

  /// Whether the notified-cars baseline was ever written. Used so the very
  /// first background run seeds it silently instead of firing one
  /// notification per car currently at the dealer.
  Future<bool> hasNotifiedCarsBaseline() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyNotifiedCars);
  }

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

  /// UI language code chosen in Settings ("fr", "ja"...), or null to follow
  /// the system language.
  Future<void> saveLocaleCode(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == null || code.isEmpty) {
      await prefs.remove(_keyLocale);
    } else {
      await prefs.setString(_keyLocale, code);
    }
  }

  Future<String?> loadLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_keyLocale);
    return code == null || code.isEmpty ? null : code;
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
