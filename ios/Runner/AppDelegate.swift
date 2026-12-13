import Flutter
import UIKit
import UserNotifications
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Show local notifications while the app is in the foreground too.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate

    // Background engine used by workmanager needs the plugins (shared
    // preferences, notifications, http...) registered as well.
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }

    // Must match BGTaskSchedulerPermittedIdentifiers in Info.plist and
    // `backgroundTaskId` in lib/services/background_service.dart.
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: "gt7_bg_refresh",
      frequency: NSNumber(value: 12 * 60 * 60)
    )

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
