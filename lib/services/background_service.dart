import 'dart:io' show Platform;
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';
import 'api_service.dart';
import 'storage_service.dart';
import 'notification_service.dart';

/// Android task name passed back to the callback.
const _taskName = 'gt7_refresh';

/// Unique work name. On iOS this is also the BGTaskScheduler identifier: it
/// must match `BGTaskSchedulerPermittedIdentifiers` in Info.plist and the
/// identifier registered in AppDelegate.swift, and it is what iOS passes back
/// as `taskName` to the callback.
const backgroundTaskId = 'gt7_bg_refresh';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    // Background isolate: bindings and Dart-side plugin registrations are not
    // set up automatically.
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    // Android reports [_taskName]; iOS reports the BGTask identifier
    // ([backgroundTaskId]) or [Workmanager.iOSBackgroundTask]. There is only
    // one job in this app, so run it for any of them.
    if (taskName == _taskName ||
        taskName == backgroundTaskId ||
        taskName == Workmanager.iOSBackgroundTask) {
      return backgroundRefresh();
    }
    return true;
  });
}

/// Fetches fresh dealer data and posts alerts. Returns false on a network
/// failure so Android WorkManager retries with backoff.
Future<bool> backgroundRefresh() async {
  try {
    final storage = StorageService();
    // Only act on *fresh* data: alerting from a stale cache would be wrong.
    final data = await ApiService().fetchFreshGtData();
    if (data == null) return false;

    // Respect the per-section toggles set on the About screen.
    final usedEnabled = await storage.loadUsedNotificationsEnabled();
    final legendEnabled = await storage.loadLegendNotificationsEnabled();

    // This runs in a separate isolate, so the notification plugin's static
    // state from main() isn't shared here — initialize it before showing
    // anything, or the alerts silently never deliver.
    await NotificationService.init();
    await NotificationService.checkAndNotify(
      data,
      usedEnabled: usedEnabled,
      legendEnabled: legendEnabled,
    );
    return true;
  } catch (e) {
    debugPrint('GT7 background refresh failed: $e');
    return false;
  }
}

class BackgroundService {
  static bool get _supported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Initializes workmanager and (re)registers the periodic refresh. Never
  /// throws: background refresh is optional and must not block app startup.
  static Future<void> init() async {
    if (!_supported) return;
    try {
      await Workmanager().initialize(callbackDispatcher);
      await Workmanager().registerPeriodicTask(
        backgroundTaskId,
        _taskName,
        frequency: const Duration(hours: 12),
        constraints: Constraints(networkType: NetworkType.connected),
        // keep: re-registering on every launch must not reset the schedule.
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } catch (e) {
      debugPrint('GT7 background task registration failed: $e');
    }
  }
}
