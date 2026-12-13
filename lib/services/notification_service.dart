import 'dart:io' show Platform;

import 'dart:ui' show Locale;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../l10n/app_localizations.dart';
import '../models/gt_data.dart';
import '../utils/format.dart';
import 'storage_service.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'gt7_cars';

  /// Above this many new cars in one run, a single summary notification is
  /// posted instead of one per car.
  static const _maxIndividualAlerts = 4;
  static const _summaryId = 1;

  static Future<void>? _initFuture;

  /// Initializes the plugin and the Android channel. Safe to call more than
  /// once per isolate. Never prompts for permission: that is done explicitly
  /// from the UI via [requestPermission], because the background isolate
  /// cannot show a permission dialog.
  static Future<void> init() {
    // Memoized; reset on failure so a later call can retry.
    return _initFuture ??= _init().catchError((Object e) {
      _initFuture = null;
      throw e;
    });
  }

  static Future<void> _init() async {
    const android = AndroidInitializationSettings('@drawable/ic_stat_gt7');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);

    // Re-creating an existing channel only updates its name/description, so
    // this also follows a language change on the next init.
    final l10n = await _localizations();
    final channel = AndroidNotificationChannel(
      _channelId,
      l10n.notifChannelName,
      description: l10n.notifChannelDescription,
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Asks the OS for notification permission (Android 13+ runtime permission,
  /// iOS authorization). Must be called from the UI isolate.
  static Future<void> requestPermission() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      await init();
      if (Platform.isAndroid) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      } else if (Platform.isIOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
    } catch (_) {
      // Permission prompt is best-effort; the app works without it.
    }
  }

  /// Compares the dealer feed against the cars already alerted on and posts
  /// notifications for unowned cars that newly became available, in the
  /// sections the user enabled.
  ///
  /// The "already notified" baseline is computed over *all* sections, not just
  /// the enabled ones, so toggling a section off and back on does not re-alert
  /// every car currently in stock.
  static Future<void> checkAndNotify(
    GtData data, {
    required bool usedEnabled,
    required bool legendEnabled,
  }) async {
    final storage = StorageService();
    final owned = await storage.loadOwnedCars();
    final hasBaseline = await storage.hasNotifiedCarsBaseline();
    final notified = await storage.loadNotifiedCars();

    final result = computeNewAlerts(
      data,
      owned: owned,
      notified: notified,
      usedEnabled: usedEnabled,
      legendEnabled: legendEnabled,
    );

    // First run: just record what is in stock, so installing the app (or
    // upgrading from a version without the baseline) doesn't fire one alert
    // per car currently at the dealer.
    if (hasBaseline && result.toAlert.isNotEmpty) {
      final l10n = await _localizations(storage);
      String price(CarEntry c) => formatCredits(l10n.localeName, c.credits);
      if (result.toAlert.length > _maxIndividualAlerts) {
        await _sendNotification(
          l10n,
          id: _summaryId,
          title: l10n.notifSummaryTitle(result.toAlert.length),
          body: result.toAlert.map((c) => c.fullName).join(', '),
        );
      } else {
        for (final car in result.toAlert) {
          await _sendNotification(
            l10n,
            id: _notificationIdFor(car.carid),
            title: l10n.notifSingleTitle,
            body: car.isLimited
                ? l10n.notifSingleBodyLimited(car.fullName, price(car))
                : l10n.notifSingleBody(car.fullName, price(car)),
          );
        }
      }
    }

    // Remember exactly the cars available this run, so one that leaves and
    // later returns can notify again while in-stock cars don't re-notify.
    await storage.saveNotifiedCars(result.availableIds);
  }

  /// Pure diffing logic, separated for unit testing.
  static ({Set<String> availableIds, List<CarEntry> toAlert}) computeNewAlerts(
    GtData data, {
    required Set<String> owned,
    required Set<String> notified,
    required bool usedEnabled,
    required bool legendEnabled,
  }) {
    final availableIds = <String>{};
    final toAlert = <CarEntry>[];
    final alerted = <String>{};

    void scan(List<CarEntry> cars, bool enabled) {
      for (final car in cars) {
        if (car.carid.isEmpty || !car.isAvailable) continue;
        if (isCarOwned(owned, car.carid)) continue;
        availableIds.add(car.carid);
        // A carid can appear in both sections: alert at most once.
        if (enabled && !notified.contains(car.carid) && alerted.add(car.carid)) {
          toAlert.add(car);
        }
      }
    }

    scan(data.used.cars, usedEnabled);
    scan(data.legend.cars, legendEnabled);
    return (availableIds: availableIds, toAlert: toAlert);
  }

  /// Stable per-car id, so a re-alert for the same car replaces its previous
  /// notification instead of stacking or overwriting another car's alert.
  static int _notificationIdFor(String carid) =>
      1000 + (int.tryParse(carid.replaceFirst('car', '')) ?? carid.hashCode & 0xFFFFF);

  /// Localizations for code running without a BuildContext (including the
  /// background isolate): the language picked in Settings, else the device
  /// language, else English.
  static Future<AppLocalizations> _localizations([StorageService? storage]) async {
    String? code;
    try {
      code = await (storage ?? StorageService()).loadLocaleCode();
    } catch (_) {}
    return lookupAppLocalizations(resolveNotificationLocale(code, Platform.localeName));
  }

  /// Picks a supported locale from the saved language code or a platform
  /// locale name such as "fr_FR" / "pt-BR" / "ja_JP.UTF-8".
  static Locale resolveNotificationLocale(String? savedCode, String platformLocaleName) {
    final supported =
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet();
    for (final candidate in [savedCode, platformLocaleName]) {
      if (candidate == null || candidate.isEmpty) continue;
      final lang = candidate.split(RegExp(r'[-_.@]')).first.toLowerCase();
      if (supported.contains(lang)) return Locale(lang);
    }
    return const Locale('en');
  }

  static Future<void> _sendNotification(
    AppLocalizations l10n, {
    required int id,
    required String title,
    required String body,
  }) async {
    final android = AndroidNotificationDetails(
      _channelId,
      l10n.notifChannelName,
      channelDescription: l10n.notifChannelDescription,
      icon: '@drawable/ic_stat_gt7',
      importance: Importance.high,
      priority: Priority.high,
      // BigTextStyle with an empty string replaced the expanded body with
      // nothing; pass the real text so long alerts are readable.
      styleInformation: BigTextStyleInformation(body),
    );
    final details = NotificationDetails(
      android: android,
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.show(id, title, body, details);
  }
}
