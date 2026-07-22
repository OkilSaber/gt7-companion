import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/gt_data.dart';
import 'storage_service.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'gt7_cars';
  static const _channelName = 'GT7 Car Alerts';

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Alerts for GT7 car dealer updates',
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> checkAndNotify(List<CarEntry> cars) async {
    final storage = StorageService();
    final owned = await storage.loadOwnedCars();
    final notified = await storage.loadNotifiedCars();
    final nowAvailableIds = <String>{};
    final processed = <String>{};

    int notifId = 100;
    for (final car in cars) {
      // A carid can appear in more than one section (used + legend); the
      // caller may pass both, so alert on each car at most once.
      if (!processed.add(car.carid)) continue;
      if (car.isAvailable && !_isOwned(owned, car.carid)) {
        nowAvailableIds.add(car.carid);
        if (!notified.contains(car.carid)) {
          await _sendNotification(
            id: notifId++,
            title: '🚗 GT7 Car Available!',
            body:
                '${car.name} is now ${car.isLimited ? "⚡ LIMITED" : "available"} for ${_formatCredits(car.credits)} Cr.',
          );
        }
      }
    }

    // Remember exactly the cars available this run, so one that leaves and
    // later returns can notify again while in-stock cars don't re-notify.
    await storage.saveNotifiedCars(nowAvailableIds);
  }

  // Collection stores IDs as "car3454"; dealer data uses "3454".
  // Match either format so owned cars are never notified about.
  static bool _isOwned(Set<String> owned, String carId) {
    final withPrefix = carId.startsWith('car') ? carId : 'car$carId';
    final withoutPrefix =
        carId.startsWith('car') ? carId.substring(3) : carId;
    return owned.contains(carId) ||
        owned.contains(withPrefix) ||
        owned.contains(withoutPrefix);
  }

  static Future<void> _sendNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const android = AndroidNotificationDetails(
      _channelId,
      _channelName,
      icon: '@mipmap/ic_launcher',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
    );
    const details = NotificationDetails(
      android: android,
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(id, title, body, details);
  }

  static String _formatCredits(int credits) {
    if (credits >= 1000000) {
      return '${(credits / 1000000).toStringAsFixed(1)}M';
    }
    if (credits >= 1000) {
      return '${(credits / 1000).toStringAsFixed(0)}K';
    }
    return credits.toString();
  }
}
