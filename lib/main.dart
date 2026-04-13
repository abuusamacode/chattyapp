import 'package:chattik/app_data/service/database_service.dart';
import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:chattik/app_data/service/localization/localization_service.dart';
import 'package:chattik/app_data/providers/localization_provider.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:chattik/app_data/routes/routes.dart';
import 'package:chattik/app_data/service/call/core/call_coordinator.dart';
import 'package:chattik/app_data/service/call/media/media_permissions.dart';
import 'package:chattik/app_data/service/fcm/fcm_service.dart';
import 'package:chattik/app_data/service/message_delivery/background_message_handler.dart';
import 'package:chattik/app_data/service/navigation/firestore_notification_navigation_service.dart';
import 'package:chattik/app_data/service/notification_permission_helper.dart';
import 'package:chattik/app_data/service/storage/janitor_background_manager.dart';
import 'package:chattik/app_data/service/storage/janitor_service.dart';
import 'package:chattik/app_data/service/sync/sync_initializer.dart';
import 'package:chattik/app_data/service/analytics/analytics_service.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/app_data/service/referral/referral_service.dart';
import 'package:chattik/app_data/service/referral/install_referrer_service.dart';
import 'package:chattik/core/logging/app_logger.dart' hide LogLevel;
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/delete_seen_messages_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/delete_unseen_messages_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_disappearing_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/wipe_messages_after_service.dart';
import 'package:chattik/screens/onboarding/splash_screen.dart';
import 'package:chattik/themes/provider/theme_provider.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:chattik/app_data/service/network/network_status_provider.dart';
import 'package:app_links/app_links.dart';
import 'package:chattik/app_data/service/payments/stripe_connect_events.dart';
import 'package:chattik/app_data/service/subscription/local_subscription_plan_providers.dart';
import 'package:chattik/app_data/service/analytics/route_observer.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';
import 'package:uuid/uuid.dart';

import 'firebase_options.dart';
import 'local_database/local_database_helper.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:chattik/app_data/service/subscription/revenuecat_provider.dart';
import 'package:chattik/app_data/service/subscription/revenuecat_status.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chattik/app_data/service/startup/deferred_init_queue.dart';
import 'package:chattik/app_data/service/sync/outbox_processor.dart';

// RevenueCat configuration status is exposed via
// `lib/app_data/service/subscription/revenuecat_status.dart` to avoid
// circular imports between main.dart and the RevenueCat provider.

// Note: Background call data is handled by notifications and FCM; persistent
// storage is not required here. Any pending call restoration is checked below.

/// Remove stored background call data
Future<void> _removeBackgroundCallData(String callId) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pending_call_$callId');

    // Clear last background call if it matches
    final lastCall = prefs.getString('last_background_call');
    if (lastCall == callId) {
      await prefs.remove('last_background_call');
    }
  } catch (e) {
    AppLogger.instance.e('Error removing background call data', e);
  }
}

/// Check for pending background calls when app comes to foreground
Future<void> _checkForPendingBackgroundCalls(
    GlobalKey<NavigatorState> navigatorKey) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final lastBackgroundCall = prefs.getString('last_background_call');

    if (lastBackgroundCall != null) {
      final callDataString =
          prefs.getString('pending_call_$lastBackgroundCall');

      if (callDataString != null) {
        final callData = jsonDecode(callDataString) as Map<String, dynamic>;

        // Check if call is still active in Firebase
        final isCallActive =
            await _isCallStillActive(lastBackgroundCall, callData);

        if (isCallActive) {
          // Hand off to CallCoordinator to transition FSM and present UI
          CallCoordinator.instance.handleIncomingCallPayload(callData);
          // Clear persisted payload after handoff to avoid duplicates
          await _removeBackgroundCallData(lastBackgroundCall);
        } else {
          // Clean up expired call data
          await _removeBackgroundCallData(lastBackgroundCall);
        }
      }
    }
  } catch (e) {
    log('Error checking for pending background calls: $e');
  }
}

/// Check if a call is still active in Firebase
Future<bool> _isCallStillActive(
    String callId, Map<String, dynamic> callData) async {
  try {
    final isGroupCall = callData['type'] == 'group_call';

    if (isGroupCall) {
      final snapshot = await DatabaseService.instance.database
          .ref('groupCalls/active/$callId')
          .get();
      return snapshot.exists;
    } else {
      final snapshot = await DatabaseService.instance.database
          .ref('calls/active/$callId')
          .get();
      return snapshot.exists;
    }
  } catch (e) {
    log('Error checking call status: $e');
    return false;
  }
}

void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Perform immediate network preflight BEFORE other initializations
  final initialNetworkStatus = await performInitialNetworkCheck();
  // Preserve splash screen until initializations are complete
  binding.deferFirstFrame();

  // Parallelize non-dependent initializations
  await Future.wait([
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
    AppLogger.initialize(),
    dotenv.load(fileName: ".env"),
  ]);

  final logger = AppLogger.instance;
  logger.i('Environment variables loaded successfully');

  // Firebase and local DB init must be sequential
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // CRITICAL: Set Firebase Database persistence IMMEDIATELY after initialization
  // and BEFORE any other code that might access Firebase Database
  try {
    await DatabaseService.instance
        .initialize(databaseURL: AppStrings().rtdbUrl);
    logger.i('Firebase Database persistence enabled successfully');
  } catch (e) {
    logger.w('Failed to enable Firebase Database persistence: $e');
  }

  // Initialize local database with error handling
  try {
    await LocalDatabaseHelper.init();
    logger.i('Local database initialized successfully');
  } catch (e) {
    logger.e('Failed to initialize local database: $e');
    rethrow;
  }

  // Parallelize other service initializations
  final initializations = <Future>[
    // Storage cleanup
    JanitorService.instance.initialize(),
    JanitorBackgroundManager.instance.initialize(),

    // Sync service (now includes contact/group sync)
    SyncInitializer.instance.initialize(),
  ];

  // Initialize message deletion services (no Future to await)
  DeleteSeenMessagesService().initialize();
  DeleteUnseenMessagesService.instance.initialize();
  MessageDisappearingService.instance.initialize();
  WipeMessagesAfterService.instance.initialize();

  // Set background message handler
  FirebaseMessaging.onBackgroundMessage(enhancedBackgroundMessageHandler);

  // Await all parallel initializations with safe error handling
  try {
    await Future.wait(initializations);
  } catch (e, st) {
    logger.e('One or more initializations failed', e);
    if (kDebugMode) {
      debugPrint(st.toString());
    }
  }

  if (kDebugMode) {
    final permissionHelper = NotificationPermissionHelper.instance;
    final status = await permissionHelper.checkNotificationStatus();
    final guidance = permissionHelper.getPermissionGuidanceMessage(status);
    logger.d('Notification status: $guidance');
  }

  // Set up foreground and background message handlers
  _setupMessageHandlers(logger);

  // Load saved language preference
  final savedLanguage = await LocalizationService.instance.getCurrentLanguage();
  final initialLocale = Locale(savedLanguage.code);

  // All initializations complete, remove splash screen
  binding.allowFirstFrame();

  runApp(
    ProviderScope(
      overrides: [
        NetworkStatusProvider.overrideWith(
            (ref) => NetworkStatusNotifier(initialNetworkStatus)),
        localizationProvider.overrideWith((ref) =>
            LocalizationNotifier(LocalizationService.instance, initialLocale)),
      ],
      child: const MyApp(),
    ),
  );
}

Future<void> _initializeAnalytics(AppLogger logger) async {
  try {
    await AnalyticsService.instance.initialize(enableAnalytics: true);
    logger.i('Analytics service initialized');
  } catch (e) {
    logger.e('Failed to initialize analytics service', {'error': e.toString()});
  }
}

Future<void> _initializeRevenueCat(AppLogger logger, WidgetRef ref) async {
  try {
    final apiKey = Platform.isAndroid
        ? dotenv.env['REVENUECAT_ANDROID_API_KEY']
        : dotenv.env['REVENUECAT_IOS_API_KEY'];

    if (apiKey == null || apiKey.isEmpty) {
      logger.w('RevenueCat API key missing in .env');
      return;
    }

    if (kDebugMode) {
      await Purchases.setLogLevel(LogLevel.debug);
    }
    await Purchases.configure(PurchasesConfiguration(apiKey));
    // Mark configured for other modules that may be waiting for SDK
    markRevenueCatConfigured();
    logger.i('RevenueCat configured');

    final existingUser = FirebaseAuth.instance.currentUser;
    if (existingUser != null) {
      await Purchases.logIn(existingUser.uid);
      logger.d('RevenueCat linked to existing user on app start');
    }

    // Set up RevenueCat listener after configuration is complete
    // CRITICAL FIX: Use provided CustomerInfo instead of ignoring it and fetching again
    Purchases.addCustomerInfoUpdateListener((customerInfo) {
      logger.d('💰 [REVENUECAT_LISTENER] CustomerInfo update received');
      ref
          .read(revenueCatProvider.notifier)
          .processCustomerInfoUpdate(customerInfo);
    });
    // Trigger initial refresh
    unawaited(ref.read(revenueCatProvider.notifier).refresh());
    logger.d('RevenueCat listener configured');
  } catch (e) {
    logger.e('Failed to configure RevenueCat', e);
  }
}

Future<void> _initializeAppCheck(AppLogger logger) async {
  try {
    // Use debug provider for:
    // - Debug builds (kDebugMode)
    // - iOS simulators (can't use AppAttest/DeviceCheck)
    // - Android emulators (can't use Play Integrity reliably)
    bool useDebugProvider = kDebugMode;

    // Detect iOS simulator by checking if we're on iOS and running on x86_64 architecture
    // Simulators don't support AppAttest or DeviceCheck
    if (Platform.isIOS) {
      try {
        // Check environment variables that indicate simulator
        final isSimulator =
            Platform.environment.containsKey('SIMULATOR_DEVICE_NAME') ||
                Platform.environment.containsKey('SIMULATOR_RUNTIME_VERSION');
        if (isSimulator) {
          useDebugProvider = true;
          logger.i('Detected iOS simulator, using debug App Check provider');
        }
      } catch (e) {
        logger.w('Could not detect simulator status: $e');
      }
    }

    await FirebaseAppCheck.instance.activate(
      androidProvider: useDebugProvider
          ? AndroidProvider.debug
          : AndroidProvider.playIntegrity,
      appleProvider:
          useDebugProvider ? AppleProvider.debug : AppleProvider.appAttest,
    );

    logger.i(
        'App Check activated with ${useDebugProvider ? 'debug' : 'production'} provider');
  } catch (e) {
    logger.e('Firebase App Check activation failed', e);
    // Fallback to debug provider on any error
    try {
      await FirebaseAppCheck.instance.activate(
        androidProvider: AndroidProvider.debug,
        appleProvider: AppleProvider.debug,
      );
      logger.w('App Check: using debug provider as fallback.');
    } catch (e2) {
      logger.e('App Check fallback failed', e2);
    }
  }
}

void _setupMessageHandlers(AppLogger logger) {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (kDebugMode) {
      logger.d('Foreground message: ${message.notification?.title}');
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    if (kDebugMode) {
      logger.d('Message clicked from background: ${message.data}');
    }
    if (message.data['type'] == 'call' ||
        message.data['type'] == 'group_call') {
      return; // Handled by CallCoordinator
    }
    FirestoreNotificationNavigationService.instance
        .handleNotificationTap(message.data);
  });
}

class BgTaskMethodBridge {
  static Future<void> register(
      WidgetRef ref, GlobalKey<NavigatorState> navKey) async {
    // Bridge iOS BGTaskScheduler to Dart sync code
    const channelName = 'chattick/workmanager_bridge';
    final channel = const MethodChannel(channelName);
    channel.setMethodCallHandler((call) async {
      if (call.method == 'runTask') {
        final args = Map<String, dynamic>.from(call.arguments as Map);
        final name = args['name'] as String?;

        // Handle sync tasks
        if (name == 'periodic_sync' || name == 'media_upload_retry') {
          await SyncInitializer.instance
              .triggerProcessQueue(reason: 'ios_bg_$name');
          return {'success': true};
        }

        // Handle message deletion tasks
        if (name == 'delete_seen_messages') {
          DeleteSeenMessagesService().initialize();
          await DeleteSeenMessagesService().triggerCleanup();
          return {'success': true};
        }

        if (name == 'delete_unseen_messages') {
          DeleteUnseenMessagesService.instance.initialize();
          await DeleteUnseenMessagesService.instance.triggerCleanup();
          return {'success': true};
        }

        if (name == 'message_disappearing') {
          MessageDisappearingService.instance.initialize();
          await MessageDisappearingService.instance.triggerCleanup();
          return {'success': true};
        }

        if (name == 'wipe_messages_after') {
          await WipeMessagesAfterService.instance.initialize();
          await WipeMessagesAfterService.instance.triggerCleanup();
          return {'success': true};
        }

        return {'success': false};
      }
      return null;
    });
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  // Single instance of the analytics route observer
  final AnalyticsRouteObserver _analyticsRouteObserver =
      AnalyticsRouteObserver();

  // Session tracking for lifecycle events
  DateTime? _sessionStartTime;
  String? _currentSessionId;
  String? _previousLifecycleState;

  // Session quality metrics
  int _sessionScreenViewsCount = 0;
  int _sessionInteractionsCount = 0;
  final Set<String> _sessionUniqueScreens = {};
  int _sessionErrorCount = 0;
  String? _lastDauPingDate; // Format: YYYY-MM-DD

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    // Register network-dependent deferred startup tasks
    final queue = ref.read(deferredInitQueueProvider);
    queue.addOrUpdateTask(
      id: 'analytics_init',
      description: 'Initialize Analytics Service',
      timeout: const Duration(seconds: 3),
      run: () => _initializeAnalytics(AppLogger.instance),
    );
    queue.addOrUpdateTask(
      id: 'revenuecat_init',
      description: 'Initialize RevenueCat SDK',
      timeout: const Duration(seconds: 5),
      run: () => _initializeRevenueCat(AppLogger.instance, ref),
    );
    queue.addOrUpdateTask(
      id: 'firebase_app_check',
      description: 'Activate Firebase App Check',
      timeout: const Duration(seconds: 5),
      run: () => _initializeAppCheck(AppLogger.instance),
    );
    queue.addOrUpdateTask(
      id: 'fcm_initialize',
      description: 'Initialize FCM service & token refresh',
      timeout: const Duration(seconds: 4),
      run: () => FCMService.instance.initialize(),
    );
    queue.addOrUpdateTask(
      id: 'active_call_check',
      description: 'Check for pending background calls',
      timeout: const Duration(seconds: 3),
      run: () => _checkForPendingBackgroundCalls(_navigatorKey),
    );
    queue.addOrUpdateTask(
      id: 'referral_install_check',
      description: 'Check Android Install Referrer for referral code',
      timeout: const Duration(seconds: 3),
      run: () => _checkInstallReferrer(),
    );
    queue.addOrUpdateTask(
      id: 'subscription_catalog_sync',
      description: 'Sync subscription catalog (Firestore -> local)',
      timeout: const Duration(seconds: 6),
      run: () async {
        try {
          await ref.read(subscriptionCatalogSyncProvider.future);
        } catch (_) {}
      },
    );

    // Parallelize non-dependent initializations (network agnostic)
    final initializations = <Future>[
      if (Platform.isIOS) _requestEssentialPermissions(),
      BgTaskMethodBridge.register(ref, _navigatorKey),
      _initializeDeepLinks(),
    ];

    try {
      await Future.wait(initializations);
    } catch (e, st) {
      if (kDebugMode) {
        AppLogger.instance.e('One or more services failed to initialize', e);
        debugPrint(st.toString());
      }
    }

    // CallCoordinator requires navigator; safe to initialize regardless of network
    await CallCoordinator.instance.initialize(
      ref: ref,
      navigatorKey: _navigatorKey,
    );

    // RevenueCat listener is now set up within the deferred initialization task
    // to ensure SDK is configured before any calls are made

    // Handle cold-start notification tap AFTER FCM init may run; if FCM deferred this is still safe
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      if (initialMessage.data['type'] == 'call' ||
          initialMessage.data['type'] == 'group_call') {
        CallCoordinator.instance.handleIncomingCallPayload(initialMessage.data);
      } else {
        FirestoreNotificationNavigationService.instance
            .handleNotificationTap(initialMessage.data);
      }
    }
  }

  Future<void> _initializeDeepLinks() async {
    try {
      final appLinks = AppLinks();

      // Handle cold start
      final initial = await appLinks.getInitialLink();
      if (initial != null) {
        _handleIncomingLink(initial);
      }

      // Handle in-app links
      appLinks.uriLinkStream.listen(
        (uri) => _handleIncomingLink(uri),
        onError: (e) {
          if (kDebugMode) {
            AppLogger.instance.w('Deep link error: $e');
          }
        },
      );
    } catch (e) {
      AppLogger.instance.w('Failed to initialize deep links: $e');
    }
  }

  void _handleIncomingLink(Uri uri) {
    try {
      // Handle referral links (https://YOUR_DOMAIN/i?r=CODE)
      if ((uri.scheme == 'https' || uri.scheme == 'http') && uri.path == '/i') {
        final referralCode = uri.queryParameters['r'];
        if (referralCode != null && referralCode.isNotEmpty) {
          ReferralService().processUniversalLink(uri);
          AppLogger.instance.i('Referral link processed: $referralCode');
          return;
        }
      }

      // Handle app-specific deep links
      if (uri.scheme != 'chattick') return;
      if (uri.host == 'stripe' &&
          (uri.path == '/return' || uri.path == '/refresh')) {
        final ctx = _navigatorKey.currentContext;
        if (ctx != null) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.returnedFromStripe),
              duration: Duration(seconds: 2),
            ),
          );
        }
        // Notify listeners to refresh Stripe status
        StripeConnectEvents.instance.notifyReturned();
      }
    } catch (e) {
      AppLogger.instance.w('Deep link handling failed: $e');
    }
  }

  /// Check Android Install Referrer for referral code (one-time on first launch)
  Future<void> _checkInstallReferrer() async {
    if (!Platform.isAndroid) return;

    try {
      // Use the InstallReferrerService to get the referral code from Play Store
      final referrerCode = await InstallReferrerService.getInstallReferrer();

      if (referrerCode != null && referrerCode.isNotEmpty) {
        final referralService = ReferralService();
        await referralService.capturePendingReferral(
          referrerCode,
          'install_referrer',
        );
        AppLogger.instance
            .i('Referral code captured from Install Referrer: $referrerCode');
      } else {
        AppLogger.instance.d('No referral code found in Install Referrer');
      }
    } catch (e) {
      AppLogger.instance.e('Failed to check Install Referrer', e);
    }
  }

  /// Request essential permissions on iOS early
  Future<void> _requestEssentialPermissions() async {
    try {
      AppLogger.instance.i('Requesting essential permissions for iOS');
      final notificationResult =
          await MediaPermissions.instance.requestNotificationPermission();
      AppLogger.instance
          .i('Notification permission result: $notificationResult');
    } catch (e) {
      AppLogger.instance.e('Error requesting essential permissions', e);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';

    switch (state) {
      case AppLifecycleState.resumed:
        // Track app opened
        _sessionStartTime = DateTime.now();
        _currentSessionId = const Uuid().v4();

        // Reset session quality metrics for new session
        _sessionScreenViewsCount = 0;
        _sessionInteractionsCount = 0;
        _sessionUniqueScreens.clear();
        _sessionErrorCount = 0;

        try {
          AnalyticsIntegrationHelper.trackAppOpened(
            userId: userId,
            sessionId: _currentSessionId!,
            previousState: _previousLifecycleState,
          );

          // Track DAU ping (once per day)
          _trackDauPing(userId);
        } catch (e) {
          AppLogger.instance.w('Failed to track app_opened: $e');
        }

        _previousLifecycleState = 'resumed';

        // Existing logic: check for background calls
        _checkForPendingBackgroundCalls(_navigatorKey);

        // CRITICAL FIX: Handle call state restoration on app resume
        try {
          CallCoordinator.instance.handleAppLifecycleStateChange(
            AppLifecycleState.resumed,
          );
        } catch (e) {
          AppLogger.instance.w('Failed to handle call state on resume: $e');
        }

        // Trigger contact sync when app resumes
        SyncInitializer.instance.triggerContactSync(reason: 'app_resumed');
        break;

      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        // Track app backgrounded
        final sessionDuration = _sessionStartTime != null
            ? DateTime.now().difference(_sessionStartTime!).inSeconds
            : null;

        try {
          AnalyticsIntegrationHelper.trackAppBackgrounded(
            userId: userId,
            sessionId: _currentSessionId,
            sessionDurationSeconds: sessionDuration,
          );

          // Track session quality metrics
          if (_currentSessionId != null && sessionDuration != null) {
            _trackSessionQuality(sessionDuration);
          }
        } catch (e) {
          AppLogger.instance.w('Failed to track app_backgrounded: $e');
        }

        _previousLifecycleState = 'background';

        // CRITICAL FIX: Handle call state persistence on app background
        try {
          CallCoordinator.instance.handleAppLifecycleStateChange(state);
        } catch (e) {
          AppLogger.instance.w('Failed to handle call state on background: $e');
        }
        break;

      case AppLifecycleState.detached:
        // Track app closed
        try {
          AnalyticsIntegrationHelper.trackAppClosed(
            userId: userId,
            sessionId: _currentSessionId,
          );
        } catch (e) {
          AppLogger.instance.w('Failed to track app_closed: $e');
        }

        _previousLifecycleState = 'closed';

        // CRITICAL FIX: Handle call state persistence on app termination
        try {
          CallCoordinator.instance.handleAppLifecycleStateChange(
            AppLifecycleState.detached,
          );
        } catch (e) {
          AppLogger.instance
              .w('Failed to handle call state on termination: $e');
        }
        break;

      case AppLifecycleState.hidden:
        // iOS 17+ specific state - treat similar to inactive
        _previousLifecycleState = 'hidden';
        break;
    }
  }

  /// Track daily active user (one ping per user per day)
  Future<void> _trackDauPing(String userId) async {
    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);

      // Only ping once per day
      if (_lastDauPingDate != today) {
        await AnalyticsIntegrationHelper.trackDauPing(
          date: today,
          firstSessionToday: _lastDauPingDate != today,
          platform: Platform.isIOS ? 'ios' : 'android',
        );
        _lastDauPingDate = today;
      }
    } catch (e) {
      AppLogger.instance.w('Failed to track DAU ping: $e');
    }
  }

  /// Track session quality metrics
  Future<void> _trackSessionQuality(int durationSeconds) async {
    try {
      if (_currentSessionId == null) return;

      // Calculate quality score (0-100)
      final qualityScore = _calculateSessionQualityScore(
        durationSeconds: durationSeconds,
        screenViewsCount: _sessionScreenViewsCount,
        interactionsCount: _sessionInteractionsCount,
        errorCount: _sessionErrorCount,
      );

      await AnalyticsIntegrationHelper.trackSessionQuality(
        sessionId: _currentSessionId!,
        durationSeconds: durationSeconds,
        screenViewsCount: _sessionScreenViewsCount,
        interactionsCount: _sessionInteractionsCount,
        uniqueScreensCount: _sessionUniqueScreens.length,
        errorCount: _sessionErrorCount,
        crashOccurred: false,
        qualityScore: qualityScore,
      );
    } catch (e) {
      AppLogger.instance.w('Failed to track session quality: $e');
    }
  }

  /// Calculate session quality score (0-100)
  double _calculateSessionQualityScore({
    required int durationSeconds,
    required int screenViewsCount,
    required int interactionsCount,
    required int errorCount,
  }) {
    // Quality factors:
    // - Duration: 0-30s = 0-20 points, 30-300s = 20-40 points, >300s = 40 points
    // - Screen views: 0-5 = 0-20 points, 5-15 = 20-40 points, >15 = 40 points
    // - Interactions: 0-5 = 0-10 points, 5-20 = 10-20 points, >20 = 20 points
    // - Errors: -5 points per error (max -20)

    double score = 0;

    // Duration score (max 40 points)
    if (durationSeconds < 30) {
      score += (durationSeconds / 30) * 20;
    } else if (durationSeconds < 300) {
      score += 20 + ((durationSeconds - 30) / 270) * 20;
    } else {
      score += 40;
    }

    // Screen views score (max 40 points)
    if (screenViewsCount < 5) {
      score += (screenViewsCount / 5) * 20;
    } else if (screenViewsCount < 15) {
      score += 20 + ((screenViewsCount - 5) / 10) * 20;
    } else {
      score += 40;
    }

    // Interactions score (max 20 points)
    if (interactionsCount < 5) {
      score += (interactionsCount / 5) * 10;
    } else if (interactionsCount < 20) {
      score += 10 + ((interactionsCount - 5) / 15) * 10;
    } else {
      score += 20;
    }

    // Error penalty (max -20 points)
    score -= (errorCount * 5).clamp(0, 20);

    return score.clamp(0, 100);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Dispose call coordinator and related services
    CallCoordinator.instance.dispose();
    // Dispose janitor services
    JanitorBackgroundManager.instance.dispose();
    JanitorService.instance.dispose();
    // Dispose sync initializer
    SyncInitializer.instance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    /// RecordAllEvents.run(includeLocation: true);
    final currentTheme = ref.watch(themeProvider);
//    seedDefaultSubscriptionCatalog(force: true);
    // Install global reconnection handler
    ref.listen<NetworkStatus>(NetworkStatusProvider, (previous, current) async {
      final wasOnline = previous?.hasInternet ?? false;
      final connectionUnchanged = current.hasInternet &&
          wasOnline &&
          previous?.connectionType == current.connectionType;
      if (connectionUnchanged) {
        return; // Ignore periodic probes when already online to avoid redundant syncs
      }

      if (current.hasInternet) {
        AppLogger.instance.i('Reconnected: online (${current.connectionType})');
        // 1) Run deferred initializations
        try {
          final queue = ref.read(deferredInitQueueProvider);
          unawaited(queue.runDeferred());
        } catch (e) {
          AppLogger.instance.w('DeferredInitQueue run error', {
            'error': e.toString(),
          });
        }

        // 2) Process sync queue (push/pull)
        try {
          unawaited(SyncInitializer.instance
              .triggerProcessQueue(reason: 'reconnected'));
        } catch (e) {
          AppLogger.instance.w('Sync processQueue error', {
            'error': e.toString(),
          });
        }

        // 2b) Drain outbox to push local changes
        try {
          unawaited(
              OutboxProcessor.instance.processOnce(reason: 'reconnected'));
        } catch (e) {
          AppLogger.instance.w('Outbox processing error', {
            'error': e.toString(),
          });
        }

        // 2c) Trigger contact sync on reconnection (integrated into SyncInitializer)
        try {
          unawaited(SyncInitializer.instance
              .triggerContactSync(reason: 'reconnected'));
        } catch (e) {
          AppLogger.instance.w('Contact sync on reconnection failed', {
            'error': e.toString(),
          });
        }

        // 3) Refresh tokens for App Check and FCM
        try {
          unawaited(FirebaseAppCheck.instance.getToken(true));
        } catch (e) {
          AppLogger.instance.w('App Check token refresh failed', {
            'error': e.toString(),
          });
        }
        try {
          unawaited(FirebaseMessaging.instance.getToken());
        } catch (e) {
          AppLogger.instance.w('FCM token fetch failed', {
            'error': e.toString(),
          });
        }

        // 4) Dismiss any offline banners if present
        try {
          final ctx = _navigatorKey.currentContext;
          if (ctx != null) {
            ScaffoldMessenger.of(ctx).clearMaterialBanners();
          }
        } catch (e) {
          AppLogger.instance.w('Clearing offline banner failed', {
            'error': e.toString(),
          });
        }
      } else {
        AppLogger.instance.i('Went offline');
      }
    });

    return ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        // Get the screenshot protection route observer from Riverpod
        final screenshotProtectionObserver =
            ref.watch(screenshotProtectionRouteObserverProvider);

        return MaterialApp(
          navigatorKey: _navigatorKey,
          navigatorObservers: [
            _analyticsRouteObserver,
            screenshotProtectionObserver,
          ],
          title: 'Chattick',
          debugShowCheckedModeBanner: false,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: ref.watch(localizationProvider),
          theme: currentTheme,
          home: SplashScreen(),
          onGenerateRoute: routes,
          builder: (context, child) {
            final net = ref.watch(NetworkStatusProvider);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final messenger = ScaffoldMessenger.maybeOf(context);
              if (messenger == null) return;
              if (!net.hasInternet) {
                // Show a single offline banner
                messenger.clearMaterialBanners();
                messenger.showMaterialBanner(
                  MaterialBanner(
                    backgroundColor:
                        Theme.of(context).colorScheme.errorContainer,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    leading: Icon(
                      Icons.wifi_off_rounded,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                      size: 28,
                    ),
                    content: Text(
                      AppLocalizations.of(context)!
                          .experiencingNetworkIssuesSomeFeaturesMayBeUnavailable,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(context).colorScheme.onErrorContainer,
                          ),
                    ),
                    actions: [
                      FilledButton.tonal(
                        onPressed: () {
                          ScaffoldMessenger.of(context).clearMaterialBanners();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(AppLocalizations.of(context)!.dismiss),
                      ),
                    ],
                  ),
                );
              } else {
                // Clear when back online (also handled in reconnection handler)
                messenger.clearMaterialBanners();
              }
            });
            return child ?? Container();
          },
        );
      },
    );
  }
}
