import 'dart:convert';
import 'package:workmanager/workmanager.dart';
import 'package:http/http.dart' as http;
import '../models/gt_data.dart';
import 'storage_service.dart';
import 'notification_service.dart';

const _taskName = 'gt7_refresh';
const _taskTag = 'gt7_bg_refresh';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == _taskName) {
      await _bgRefresh();
    }
    return true;
  });
}

Future<void> _bgRefresh() async {
  try {
    final storage = StorageService();
    final resp = await http
        .get(Uri.parse('https://ddm999.github.io/gt7info/data.json'))
        .timeout(const Duration(seconds: 15));

    if (resp.statusCode != 200) return;

    // http falls back to Latin-1 without a charset header, mangling
    // accented characters; decode the raw bytes as UTF-8 instead.
    final body = utf8.decode(resp.bodyBytes, allowMalformed: true);
    await storage.saveGtData(body);
    await storage.saveLastUpdated(DateTime.now());

    final data = GtData.fromJson(jsonDecode(body));

    // Respect the per-section toggles set on the About screen.
    final usedEnabled = await storage.loadUsedNotificationsEnabled();
    final legendEnabled = await storage.loadLegendNotificationsEnabled();
    final cars = <CarEntry>[
      if (usedEnabled) ...data.used.cars,
      if (legendEnabled) ...data.legend.cars,
    ];

    // This runs in a separate workmanager isolate, so the notification
    // plugin's static state from main() isn't shared here — initialize it
    // before showing anything, or the alerts silently never deliver.
    await NotificationService.init();
    await NotificationService.checkAndNotify(cars);
  } catch (_) {}
}

class BackgroundService {
  static Future<void> init() async {
    await Workmanager().initialize(callbackDispatcher);
  }

  static Future<void> registerPeriodicTask() async {
    await Workmanager().registerPeriodicTask(
      _taskTag,
      _taskName,
      frequency: const Duration(hours: 12),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }

  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }
}
