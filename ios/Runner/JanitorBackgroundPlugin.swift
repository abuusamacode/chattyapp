import BackgroundTasks
import Flutter
import UIKit

class JanitorBackgroundPlugin: NSObject, FlutterPlugin {
    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "chattick/janitor_background", binaryMessenger: registrar.messenger())
        let instance = JanitorBackgroundPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "setupBackgroundFetch":
            setupBackgroundFetch(arguments: call.arguments as? [String: Any])
            result(true)
        case "cancelBackgroundTasks":
            cancelBackgroundTasks()
            result(true)
        case "isBackgroundTasksEnabled":
            let isEnabled = isBackgroundTasksEnabled()
            result(isEnabled)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func setupBackgroundFetch(arguments: [String: Any]?) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            return
        }

        let minimumInterval = arguments?["minimumInterval"] as? TimeInterval ?? 24 * 60 * 60  // 24 hours

        UIApplication.shared.setMinimumBackgroundFetchInterval(minimumInterval)

        // Enable background fetch capability
        if #available(iOS 13.0, *) {
            // Use BGTaskScheduler for iOS 13+
            appDelegate.scheduleBackgroundCleanup()
            // NEW: Schedule contact sync tasks
            appDelegate.scheduleBackgroundContactSync()
        } else {
            // Use legacy background fetch for iOS 12 and below
            appDelegate.enableLegacyBackgroundFetch()
        }
    }

    private func cancelBackgroundTasks() {
        if #available(iOS 13.0, *) {
            BGTaskScheduler.shared.cancelAllTaskRequests()
        }
        UIApplication.shared.setMinimumBackgroundFetchInterval(
            UIApplication.backgroundFetchIntervalNever)
    }

    private func isBackgroundTasksEnabled() -> Bool {
        return UIApplication.shared.backgroundRefreshStatus == .available
    }
}
