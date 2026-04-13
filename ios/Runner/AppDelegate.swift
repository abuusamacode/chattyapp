import AVFoundation
import BackgroundTasks
import Flutter
import PushKit
import UIKit
import UserNotifications

#if canImport(flutter_callkit_incoming)
    import flutter_callkit_incoming
#endif

#if canImport(FirebaseCore)
    import FirebaseCore
#endif
#if canImport(FirebaseAuth)
    import FirebaseAuth
#endif

@main
@objc
class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate {
    private var screenshotChannel: FlutterMethodChannel?
    private var voipChannel: FlutterMethodChannel?
    private var micChannel: FlutterMethodChannel?
    private var cameraChannel: FlutterMethodChannel?
    private var audioRouterChannel: FlutterMethodChannel?
    private var proximityChannel: FlutterMethodChannel?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Configure Firebase if available
        #if canImport(FirebaseCore)
            FirebaseApp.configure()
        #endif

        // Register Flutter plugins before using the binary messenger
        GeneratedPluginRegistrant.register(with: self)

        // Guarded access to FlutterViewController (avoid force unwrap in release)
        guard let controller = window?.rootViewController as? FlutterViewController else {
            print("[AppDelegate] RootViewController not ready; deferring channel setup")
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
        }

        // Set up screenshot detection method channel
        screenshotChannel = FlutterMethodChannel(
            name: "com.chattick.app/screenshot",
            binaryMessenger: controller.binaryMessenger
        )
        // Set up mic permission method channel
        micChannel = FlutterMethodChannel(
            name: "com.chattick.app/mic",
            binaryMessenger: controller.binaryMessenger
        )

        // Set up camera permission method channel
        cameraChannel = FlutterMethodChannel(
            name: "com.chattick.app/camera",
            binaryMessenger: controller.binaryMessenger
        )

        micChannel?.setMethodCallHandler {
            (call: FlutterMethodCall, result: @escaping FlutterResult) in
            if call.method == "requestMic" {
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    result(granted)
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        }

        cameraChannel?.setMethodCallHandler {
            (call: FlutterMethodCall, result: @escaping FlutterResult) in
            if call.method == "requestCamera" {
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    result(granted)
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        }

        // Set up VoIP bridge channel to Flutter
        voipChannel = FlutterMethodChannel(
            name: "chattick/voip_notifications",
            binaryMessenger: controller.binaryMessenger
        )

        // Set up audio router method channel (minimal implementation)
        audioRouterChannel = FlutterMethodChannel(
            name: "chattick/audio_router",
            binaryMessenger: controller.binaryMessenger
        )

        audioRouterChannel?.setMethodCallHandler {
            [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let self = self else { return }
            let session = AVAudioSession.sharedInstance()
            switch call.method {
            case "setupAudioSession":
                do {
                    try session.setCategory(
                        .playAndRecord, mode: .voiceChat,
                        options: [.allowBluetoothHFP, .allowBluetoothA2DP, .duckOthers])
                    try session.setActive(true, options: [])
                    result(true)
                } catch {
                    result(
                        FlutterError(
                            code: "AUDIO_SETUP_FAILED", message: error.localizedDescription,
                            details: nil))
                }
            case "getCurrentAudioRoute":
                let route = session.currentRoute
                // If any output port is built-in speaker, report speaker
                let isSpeaker = route.outputs.contains { $0.portType == .builtInSpeaker }
                result(isSpeaker ? "speaker" : "earpiece")
            case "getAvailableAudioRoutes":
                // Minimal set; advanced detection can be added later
                result(["speaker", "earpiece"])
            case "setAudioRoute":
                guard let target = call.arguments as? String else {
                    result(
                        FlutterError(
                            code: "AUDIO_SET_FAILED", message: "Missing target route", details: nil)
                    )
                    return
                }
                do {
                    if target == "speaker" {
                        try session.overrideOutputAudioPort(.speaker)
                    } else {
                        try session.overrideOutputAudioPort(.none)
                    }
                    result(true)
                } catch {
                    result(
                        FlutterError(
                            code: "AUDIO_ROUTE_FAILED", message: error.localizedDescription,
                            details: nil))
                }
            case "configureAudioSessionForCall":
                do {
                    try session.setCategory(
                        .playAndRecord, mode: .voiceChat,
                        options: [.allowBluetoothHFP, .allowBluetoothA2DP, .duckOthers])
                    try session.setActive(true, options: [])
                    result(true)
                } catch {
                    result(
                        FlutterError(
                            code: "AUDIO_CONFIG_FAILED", message: error.localizedDescription,
                            details: nil))
                }
            case "restoreAudioSessionAfterCall":
                do {
                    try session.setActive(false, options: [.notifyOthersOnDeactivation])
                    // Restore to a non-intrusive category
                    try session.setCategory(.soloAmbient, mode: .default, options: [])
                    result(true)
                } catch {
                    result(
                        FlutterError(
                            code: "AUDIO_RESTORE_FAILED", message: error.localizedDescription,
                            details: nil))
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        // Proximity control method channel
        proximityChannel = FlutterMethodChannel(
            name: "chattick/proximity",
            binaryMessenger: controller.binaryMessenger
        )

        proximityChannel?.setMethodCallHandler {
            (call: FlutterMethodCall, result: @escaping FlutterResult) in
            switch call.method {
            case "ping":
                result(true)
            case "enableProximity":
                UIDevice.current.isProximityMonitoringEnabled = true
                // Add observer for proximity state changes
                NotificationCenter.default.addObserver(
                    forName: UIDevice.proximityStateDidChangeNotification,
                    object: nil,
                    queue: .main
                ) { _ in
                    let isNear = UIDevice.current.proximityState
                    // Control screen based on proximity
                    UIApplication.shared.isIdleTimerDisabled = isNear

                    // Notify Flutter about proximity changes
                    self.proximityChannel?.invokeMethod(
                        "onProximityChanged",
                        arguments: [
                            "isNear": isNear
                        ])
                }
                result(true)
            case "disableProximity":
                UIDevice.current.isProximityMonitoringEnabled = false
                // Remove proximity observer
                NotificationCenter.default.removeObserver(
                    self,
                    name: UIDevice.proximityStateDidChangeNotification,
                    object: nil
                )
                // Restore normal screen behavior
                UIApplication.shared.isIdleTimerDisabled = false
                result(true)
            case "hasProximitySensor":
                // iOS devices always have proximity sensor
                result(true)
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        // Start listening for screenshot notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenshotTaken),
            name: UIApplication.userDidTakeScreenshotNotification,
            object: nil
        )

        // Setup UNUserNotificationCenter delegate (missed call notifications etc.)
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().delegate = self
        }

        // Setup PushKit for VoIP (only works on real devices)
        let mainQueue = DispatchQueue.main
        let voipRegistry: PKPushRegistry = PKPushRegistry(queue: mainQueue)
        voipRegistry.delegate = self
        voipRegistry.desiredPushTypes = [.voIP]

        // Register Janitor background plugin (guard registrar)
        if let reg = registrar(forPlugin: "JanitorBackgroundPlugin") {
            JanitorBackgroundPlugin.register(with: reg)
        } else {
            print("[AppDelegate] JanitorBackgroundPlugin registrar not available yet")
        }

        // Register background tasks for iOS 13+
        if #available(iOS 13.0, *) {
            registerBackgroundTasks()
            // Schedule initial BG tasks so the first run is queued
            scheduleBackgroundSync()
            scheduleBackgroundMediaRetry()
            scheduleBackgroundCleanup()
            scheduleBackgroundContactSync()
            scheduleBackgroundOutboxSync()
            // Schedule message deletion tasks
            scheduleMessageDeletionTasks()
        }
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // MARK: - Background Processing

    @available(iOS 13.0, *)
    private func registerBackgroundTasks() {
        // Storage cleanup task
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.chattick.app.storage-cleanup", using: nil
        ) { task in
            self.handleBackgroundCleanup(task: task as! BGAppRefreshTask)
        }

        // NEW: Contact sync task
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.chattick.app.contact-sync", using: nil
        ) { task in
            self.handleBackgroundContactSync(task: task as! BGAppRefreshTask)
        }

        // NEW: Outbox sync task
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.chattick.app.outbox-sync", using: nil
        ) { task in
            self.handleBackgroundOutboxSync(task: task as! BGAppRefreshTask)
        }
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "dev.chattick.periodic_sync", using: nil
        ) { task in
            self.handleBackgroundSync(task: task as! BGProcessingTask)
        }
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "dev.chattick.media_upload_retry", using: nil
        ) { task in
            self.handleBackgroundMediaRetry(task: task as! BGProcessingTask)
        }
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "dev.chattick.janitor_cleanup", using: nil
        ) { task in
            self.handleBackgroundCleanup(task: task as! BGAppRefreshTask)
        }

        // Message deletion tasks
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "dev.chattick.delete_seen_messages", using: nil
        ) { task in
            self.handleMessageDeletion(
                task: task as! BGAppRefreshTask, taskName: "delete_seen_messages")
        }
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "dev.chattick.delete_unseen_messages", using: nil
        ) { task in
            self.handleMessageDeletion(
                task: task as! BGAppRefreshTask, taskName: "delete_unseen_messages")
        }
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "dev.chattick.message_disappearing", using: nil
        ) { task in
            self.handleMessageDeletion(
                task: task as! BGAppRefreshTask, taskName: "message_disappearing")
        }
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "dev.chattick.wipe_messages_after", using: nil
        ) { task in
            self.handleMessageDeletion(
                task: task as! BGAppRefreshTask, taskName: "wipe_messages_after")
        }
    }

    @available(iOS 13.0, *)
    func scheduleBackgroundCleanup() {
        let request = BGAppRefreshTaskRequest(identifier: "com.chattick.app.storage-cleanup")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 24 * 60 * 60)  // 24 hours from now

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule background cleanup: \(error)")
        }
    }

    // NEW: Schedule contact sync background task
    @available(iOS 13.0, *)
    func scheduleBackgroundContactSync() {
        let request = BGAppRefreshTaskRequest(identifier: "com.chattick.app.contact-sync")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 6 * 60 * 60)  // 6 hours from now

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule background contact sync: \(error)")
        }
    }

    // NEW: Schedule outbox sync background task (more frequent)
    @available(iOS 13.0, *)
    func scheduleBackgroundOutboxSync() {
        let request = BGAppRefreshTaskRequest(identifier: "com.chattick.app.outbox-sync")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)  // 15 minutes from now

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule background outbox sync: \(error)")
        }
    }

    @available(iOS 13.0, *)
    private func handleBackgroundCleanup(task: BGAppRefreshTask) {
        // Schedule the next background cleanup
        scheduleBackgroundCleanup()

        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }

        // Perform cleanup in background
        performBackgroundStorageCleanup { success in
            task.setTaskCompleted(success: success)
        }
    }

    // NEW: Handle contact sync background task
    @available(iOS 13.0, *)
    private func handleBackgroundContactSync(task: BGAppRefreshTask) {
        // Schedule the next contact sync
        scheduleBackgroundContactSync()

        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }

        // Perform contact sync in background
        performBackgroundContactSync { success in
            task.setTaskCompleted(success: success)
        }
    }

    // NEW: Handle outbox sync background task
    @available(iOS 13.0, *)
    private func handleBackgroundOutboxSync(task: BGAppRefreshTask) {
        // Schedule the next outbox sync
        scheduleBackgroundOutboxSync()

        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }

        // Perform outbox sync in background
        performBackgroundOutboxSync { success in
            task.setTaskCompleted(success: success)
        }
    }

    @available(iOS 13.0, *)
    func scheduleBackgroundSync() {
        let request = BGProcessingTaskRequest(identifier: "dev.chattick.periodic_sync")
        request.requiresNetworkConnectivity = true
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        do { try BGTaskScheduler.shared.submit(request) } catch {
            print("Cannot schedule periodic_sync: \(error)")
        }
    }

    @available(iOS 13.0, *)
    func scheduleBackgroundMediaRetry() {
        let request = BGProcessingTaskRequest(identifier: "dev.chattick.media_upload_retry")
        request.requiresNetworkConnectivity = true
        request.earliestBeginDate = Date(timeIntervalSinceNow: 30 * 60)
        do { try BGTaskScheduler.shared.submit(request) } catch {
            print("Cannot schedule media_upload_retry: \(error)")
        }
    }

    @available(iOS 13.0, *)
    private func handleBackgroundSync(task: BGProcessingTask) {
        scheduleBackgroundSync()
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        guard let controller = window?.rootViewController as? FlutterViewController else {
            task.setTaskCompleted(success: false)
            return
        }
        let channel = FlutterMethodChannel(
            name: "chattick/workmanager_bridge", binaryMessenger: controller.binaryMessenger)
        channel.invokeMethod("runTask", arguments: ["name": "periodic_sync"]) { _ in
            task.setTaskCompleted(success: true)
        }
    }

    @available(iOS 13.0, *)
    private func handleBackgroundMediaRetry(task: BGProcessingTask) {
        scheduleBackgroundMediaRetry()
        task.expirationHandler = { task.setTaskCompleted(success: false) }
        guard let controller = window?.rootViewController as? FlutterViewController else {
            task.setTaskCompleted(success: false)
            return
        }
        let channel = FlutterMethodChannel(
            name: "chattick/workmanager_bridge", binaryMessenger: controller.binaryMessenger)
        channel.invokeMethod("runTask", arguments: ["name": "media_upload_retry"]) { _ in
            task.setTaskCompleted(success: true)
        }
    }

    // MARK: - Message Deletion Background Tasks

    @available(iOS 13.0, *)
    func scheduleMessageDeletionTasks() {
        scheduleMessageDeletionTask(
            identifier: "dev.chattick.delete_seen_messages", intervalMinutes: 15)
        scheduleMessageDeletionTask(
            identifier: "dev.chattick.delete_unseen_messages", intervalMinutes: 15)
        scheduleMessageDeletionTask(
            identifier: "dev.chattick.message_disappearing", intervalMinutes: 15)
        scheduleMessageDeletionTask(
            identifier: "dev.chattick.wipe_messages_after", intervalMinutes: 15)
    }

    @available(iOS 13.0, *)
    private func scheduleMessageDeletionTask(identifier: String, intervalMinutes: Int) {
        let request = BGAppRefreshTaskRequest(identifier: identifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: TimeInterval(intervalMinutes * 60))

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule \(identifier): \(error)")
        }
    }

    @available(iOS 13.0, *)
    private func handleMessageDeletion(task: BGAppRefreshTask, taskName: String) {
        // Reschedule for next run
        scheduleMessageDeletionTask(identifier: task.identifier, intervalMinutes: 15)

        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }

        guard let controller = window?.rootViewController as? FlutterViewController else {
            task.setTaskCompleted(success: false)
            return
        }

        let channel = FlutterMethodChannel(
            name: "chattick/workmanager_bridge", binaryMessenger: controller.binaryMessenger)

        channel.invokeMethod("runTask", arguments: ["name": taskName]) { result in
            let success = (result as? [String: Any])?["success"] as? Bool ?? false
            task.setTaskCompleted(success: success)
        }
    }

    // Legacy background fetch for iOS 12 and below
    func enableLegacyBackgroundFetch() {
        // Legacy background fetch is already enabled via Info.plist UIBackgroundModes
    }

    override func application(
        _ application: UIApplication,
        performFetchWithCompletionHandler completionHandler:
            @escaping (UIBackgroundFetchResult) ->
            Void
    ) {
        performBackgroundStorageCleanup { success in
            completionHandler(success ? .newData : .failed)
        }
    }

    private func performBackgroundStorageCleanup(completion: @escaping (Bool) -> Void) {
        // Get the Flutter engine and invoke cleanup
        guard let controller = window?.rootViewController as? FlutterViewController else {
            completion(false)
            return
        }

        let channel = FlutterMethodChannel(
            name: "chattick/janitor_background", binaryMessenger: controller.binaryMessenger)

        channel.invokeMethod("performCleanup", arguments: nil) { result in
            if let resultDict = result as? [String: Any],
                let success = resultDict["success"] as? Bool
            {
                completion(success)
            } else {
                completion(false)
            }
        }
    }

    // NEW: Perform contact sync in background
    private func performBackgroundContactSync(completion: @escaping (Bool) -> Void) {
        // Get the Flutter engine and invoke contact sync
        guard let controller = window?.rootViewController as? FlutterViewController else {
            completion(false)
            return
        }

        let channel = FlutterMethodChannel(
            name: "chattick/janitor_background", binaryMessenger: controller.binaryMessenger)

        channel.invokeMethod("performContactSync", arguments: nil) { result in
            if let resultDict = result as? [String: Any],
                let success = resultDict["success"] as? Bool
            {
                completion(success)
            } else {
                completion(false)
            }
        }
    }

    // NEW: Perform outbox sync in background
    private func performBackgroundOutboxSync(completion: @escaping (Bool) -> Void) {
        // Get the Flutter engine and invoke outbox sync
        guard let controller = window?.rootViewController as? FlutterViewController else {
            completion(false)
            return
        }

        let channel = FlutterMethodChannel(
            name: "chattick/janitor_background", binaryMessenger: controller.binaryMessenger)

        channel.invokeMethod("performOutboxSync", arguments: nil) { result in
            if let resultDict = result as? [String: Any],
                let success = resultDict["success"] as? Bool
            {
                completion(success)
            } else {
                completion(false)
            }
        }
    }

    // MARK: - UNUserNotificationCenter delegate for missed call notification (foreground display)
    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
            @escaping (UNNotificationPresentationOptions) ->
            Void
    ) {
        #if canImport(flutter_callkit_incoming)
            // Forward to CallkitNotificationManager to present when app is foreground
            CallkitNotificationManager.shared.userNotificationCenter(
                center, willPresent: notification, withCompletionHandler: completionHandler)
        #else
            // Fallback: present notification normally when plugin is unavailable
            if #available(iOS 14.0, *) {
                completionHandler([.banner, .list, .sound])
            } else {
                completionHandler([.alert, .sound])
            }
        #endif
    }

    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        #if canImport(flutter_callkit_incoming)
            if response.actionIdentifier == CallkitNotificationManager.CALLBACK_ACTION {
                if let data = response.notification.request.content.userInfo as? [String: Any] {
                    SwiftFlutterCallkitIncomingPlugin.sharedInstance?.sendCallbackEvent(data)
                }
            }
        #endif
        completionHandler()
    }

    // MARK: - PushKit delegate
    func pushRegistry(
        _ registry: PKPushRegistry, didUpdate pushCredentials: PKPushCredentials,
        for type: PKPushType
    ) {
        // Send VoIP token to server if needed
        let token = pushCredentials.token.map { String(format: "%02x", $0) }.joined()
        // Optionally forward to Flutter for upload
        voipChannel?.invokeMethod("onVoIPToken", arguments: ["token": token])
    }

    // Received VoIP push – show CallKit and forward payload to Flutter
    func pushRegistry(
        _ registry: PKPushRegistry,
        didReceiveIncomingPushWith payload: PKPushPayload,
        for type: PKPushType,
        completion: @escaping () -> Void
    ) {
        handleIncomingVoipPush(payload: payload, completion: completion)
    }

    // iOS 11+
    func pushRegistry(
        _ registry: PKPushRegistry,
        didReceiveIncomingPushWith payload: PKPushPayload,
        for type: PKPushType,
        withCompletionHandler completion: @escaping () -> Void
    ) {
        handleIncomingVoipPush(payload: payload, completion: completion)
    }

    private func handleIncomingVoipPush(payload: PKPushPayload, completion: @escaping () -> Void) {
        let dict = payload.dictionaryPayload as? [String: Any] ?? [:]
        // Normalize fields from server payload
        let data = dict["data"] as? [String: Any] ?? dict
        let callId =
            (data["callId"] as? String) ?? (data["channelName"] as? String) ?? UUID().uuidString
        let callerName =
            (data["callerName"] as? String) ?? (data["contactName"] as? String) ?? "Unknown"
        let callType = (data["callType"] as? String) ?? "voice"
        let avatar = (data["callerProfileUrl"] as? String) ?? ""

        // Prepare CallKit data per flutter_callkit_incoming
        var info: [String: Any?] = [:]
        info["id"] = callId
        info["nameCaller"] = callerName
        info["handle"] = data["callerId"] as? String
        info["type"] = (callType.lowercased() == "video") ? 1 : 0
        info["avatar"] = avatar
        info["textAccept"] = "Accept"
        info["textDecline"] = "Decline"
        info["extra"] = data

        #if canImport(flutter_callkit_incoming)
            // Show CallKit immediately (when plugin is available)
            SwiftFlutterCallkitIncomingPlugin.sharedInstance?.showCallkitIncoming(
                flutter_callkit_incoming.Data(args: info), fromPushKit: true)
        #else
            // Plugin not available; skip showing CallKit UI
        #endif

        // Forward to Flutter method channel so Dart FSM can process when engine is ready
        voipChannel?.invokeMethod("onVoIPNotificationReceived", arguments: data)

        // Ensure completion gets called
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            completion()
        }
    }

    // Handle custom URL schemes for Firebase phone authentication
    override func application(
        _ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        // Handle Firebase Auth URL redirects (for reCAPTCHA)
        #if canImport(FirebaseAuth)
            if Auth.auth().canHandle(url) {
                return true
            }
        #endif

        // Let other plugins handle the URL if Firebase doesn't handle it
        return super.application(app, open: url, options: options)
    }

    // Handle universal links (iOS 9+)
    override func application(
        _ application: UIApplication, continue userActivity: NSUserActivity,
        restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
    ) -> Bool {
        // Handle Firebase Auth universal links
        #if canImport(FirebaseAuth)
            if let url = userActivity.webpageURL, Auth.auth().canHandle(url) {
                return true
            }
        #endif

        return super.application(
            application, continue: userActivity, restorationHandler: restorationHandler)
    }

    // Handle APNs device token for silent push notifications
    override func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Foundation.Data
    ) {
        #if canImport(FirebaseAuth)
            Auth.auth().setAPNSToken(deviceToken, type: .unknown)
        #endif
        super.application(
            application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
    }

    // Handle APNs notification received
    override func application(
        _ application: UIApplication,
        didReceiveRemoteNotification notification: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        #if canImport(FirebaseAuth)
            if Auth.auth().canHandleNotification(notification) {
                completionHandler(.noData)
                return
            }
        #endif

        super.application(
            application, didReceiveRemoteNotification: notification,
            fetchCompletionHandler: completionHandler)
    }

    @objc private func screenshotTaken() {
        screenshotChannel?.invokeMethod("screenshotTaken", arguments: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
