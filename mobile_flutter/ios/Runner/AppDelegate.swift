import UIKit
import Flutter
import UserNotifications
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // Show notifications (and play the azan) while the app is in the
    // foreground, and let flutter_local_notifications handle taps.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate

    // Background isolates (BGAppRefreshTask) need the plugins registered.
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }

    // The only background task: refresh prayer times and re-register the
    // next 10 days of alarms. Identifier must match Info.plist
    // BGTaskSchedulerPermittedIdentifiers and the Dart-side task name.
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: "prayerDailyRefresh",
      earliestBeginInSeconds: NSNumber(value: 24 * 60 * 60)
    )

    registerSystemChannel()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Reports Background App Refresh / time-sensitive / authorization status so
  /// Dart can warn when prayer alerts are at risk.
  private func registerSystemChannel() {
    guard let registrar = self.registrar(forPlugin: "SystemChannel") else { return }
    let channel = FlutterMethodChannel(
      name: "com.ramykhashan.quran_app/system",
      binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "iosStatus" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let refresh: String
      switch UIApplication.shared.backgroundRefreshStatus {
      case .available: refresh = "available"
      case .denied: refresh = "denied"
      case .restricted: refresh = "restricted"
      @unknown default: refresh = "available"
      }
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        var timeSensitive = "notSupported"
        if #available(iOS 15.0, *) {
          switch settings.timeSensitiveSetting {
          case .enabled: timeSensitive = "enabled"
          case .disabled: timeSensitive = "disabled"
          default: timeSensitive = "notSupported"
          }
        }
        var auth: String
        switch settings.authorizationStatus {
        case .authorized: auth = "authorized"
        case .denied: auth = "denied"
        case .provisional: auth = "provisional"
        case .ephemeral: auth = "ephemeral"
        default: auth = "notDetermined"
        }
        DispatchQueue.main.async {
          result([
            "backgroundRefresh": refresh,
            "timeSensitive": timeSensitive,
            "authorization": auth,
          ])
        }
      }
    }
  }
}
