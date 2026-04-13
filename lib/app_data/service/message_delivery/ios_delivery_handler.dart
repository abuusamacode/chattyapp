import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:chattik/app_data/service/message_delivery/message_delivery_service.dart';
import 'package:chattik/app_data/service/message_delivery/background_message_handler.dart';
import 'dart:developer';

/// iOS-specific delivery status handler
/// Handles delivery marking for different iOS app lifecycle states
class IOSDeliveryHandler {
  static final IOSDeliveryHandler _instance = IOSDeliveryHandler._internal();
  factory IOSDeliveryHandler() => _instance;
  IOSDeliveryHandler._internal();

  static IOSDeliveryHandler get instance => _instance;

  final MessageDeliveryService _deliveryService = MessageDeliveryService.instance;
  bool _isInitialized = false;
  
  // Queue for processing messages when app becomes active
  final List<Map<String, dynamic>> _pendingMessages = [];

  /// Initialize iOS delivery handler
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Set up app lifecycle listeners
      _setupAppLifecycleHandlers();
      
      // Set up method channel for native iOS integration
      _setupNativeMethodChannel();

      _isInitialized = true;
      log('IOSDeliveryHandler initialized');
    } catch (e) {
      log('Error initializing IOSDeliveryHandler: $e');
    }
  }

  /// Set up app lifecycle handlers for iOS
  void _setupAppLifecycleHandlers() {
    // Listen for app lifecycle changes
    WidgetsBinding.instance.addObserver(_IOSLifecycleObserver(this));
    log('iOS app lifecycle handlers set up');
  }

  /// Set up method channel for native iOS communication
  void _setupNativeMethodChannel() {
    const platform = MethodChannel('com.chattick.delivery');
    
    platform.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'processSilentNotification':
          await _handleSilentNotification(call.arguments);
          break;
        case 'processBackgroundNotification':
          await _handleBackgroundNotification(call.arguments);
          break;
        case 'appWillTerminate':
          await _handleAppTermination();
          break;
        default:
          log('Unknown method call from iOS: ${call.method}');
      }
    });
    
    log('Native method channel set up for iOS delivery handling');
  }

  /// Handle silent notification from iOS
  Future<void> _handleSilentNotification(dynamic arguments) async {
    try {
      final data = Map<String, dynamic>.from(arguments as Map);
      log('Processing silent notification: ${data['messageId']}');
      
      // Process immediately for silent notifications
      await processSilentNotificationDelivery(data);
      
    } catch (e) {
      log('Error handling silent notification: $e');
    }
  }

  /// Handle background notification processing
  Future<void> _handleBackgroundNotification(dynamic arguments) async {
    try {
      final data = Map<String, dynamic>.from(arguments as Map);
      log('Processing background notification: ${data['messageId']}');
      
      // Add to pending queue for processing when app becomes active
      _pendingMessages.add({
        ...data,
        'receivedAt': DateTime.now().toIso8601String(),
        'processedInBackground': false,
      });
      
      // Try to process immediately if delivery service is available
      if (_deliveryService.isInitialized) {
        await _processPendingMessages();
      }
      
    } catch (e) {
      log('Error handling background notification: $e');
    }
  }

  /// Handle app termination
  Future<void> _handleAppTermination() async {
    try {
      await _deliveryService.markDeviceSessionInactive();
      log('App termination handled, device session marked inactive');
    } catch (e) {
      log('Error handling app termination: $e');
    }
  }

  /// Process pending messages when app becomes active
  Future<void> _processPendingMessages() async {
    if (_pendingMessages.isEmpty) return;

    try {
      log('Processing ${_pendingMessages.length} pending messages');
      
      for (final messageData in List.from(_pendingMessages)) {
        await _processMessageDelivery(messageData);
        _pendingMessages.remove(messageData);
      }
      
      log('All pending messages processed');
    } catch (e) {
      log('Error processing pending messages: $e');
    }
  }

  /// Process individual message delivery
  Future<void> _processMessageDelivery(Map<String, dynamic> messageData) async {
    try {
      final messageId = messageData['messageId'] as String?;
      final chatId = messageData['chatId'] as String? ?? messageData['groupId'] as String?;
      final senderId = messageData['senderId'] as String?;
      
      if (messageId == null || chatId == null || senderId == null) {
        log('Missing required fields for message delivery processing');
        return;
      }

      await _deliveryService.markMessageDelivered(
        messageId: messageId,
        chatId: chatId,
        senderId: senderId,
        metadata: {
          'processedOnIOS': true,
          'appState': messageData['appState'] ?? 'unknown',
          'receivedAt': messageData['receivedAt'],
          'processedAt': DateTime.now().toIso8601String(),
        },
      );
      
      log('Message delivery processed: $messageId');
    } catch (e) {
      log('Error processing message delivery: $e');
    }
  }

  /// Handle app becoming active (foreground)
  Future<void> onAppResumed() async {
    try {
      log('App resumed, processing pending messages');
      
      // Update device session
      await _deliveryService.updateDeviceSession();
      
      // Process any pending messages
      await _processPendingMessages();
      
    } catch (e) {
      log('Error handling app resume: $e');
    }
  }

  /// Handle app going to background
  Future<void> onAppPaused() async {
    try {
      log('App paused, marking device session');
      
      // Don't mark as inactive immediately - iOS might still process notifications
      // Just update the last seen timestamp
      await _deliveryService.updateDeviceSession();
      
    } catch (e) {
      log('Error handling app pause: $e');
    }
  }

  /// Handle app being detached (terminated)
  Future<void> onAppDetached() async {
    try {
      log('App detached, marking device session inactive');
      await _deliveryService.markDeviceSessionInactive();
    } catch (e) {
      log('Error handling app detach: $e');
    }
  }

  /// Get pending message count
  int get pendingMessageCount => _pendingMessages.length;

  /// Check if handler is initialized
  bool get isInitialized => _isInitialized;
}

/// App lifecycle observer for iOS delivery handling
class _IOSLifecycleObserver with WidgetsBindingObserver {
  final IOSDeliveryHandler _handler;
  
  _IOSLifecycleObserver(this._handler);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    switch (state) {
      case AppLifecycleState.resumed:
        _handler.onAppResumed();
        break;
      case AppLifecycleState.paused:
        _handler.onAppPaused();
        break;
      case AppLifecycleState.detached:
        _handler.onAppDetached();
        break;
      case AppLifecycleState.inactive:
        // iOS specific - app is transitioning between states
        log('App state: inactive');
        break;
      case AppLifecycleState.hidden:
        // App is hidden but still running
        log('App state: hidden');
        break;
    }
  }
}

/// Utility functions for iOS delivery handling
class IOSDeliveryUtils {
  /// Check if running on iOS
  static bool get isIOS => defaultTargetPlatform == TargetPlatform.iOS;
  
  /// Check if app is in background
  static bool get isInBackground {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == AppLifecycleState.paused || 
           state == AppLifecycleState.detached ||
           state == AppLifecycleState.hidden;
  }
  
  /// Check if app can process notifications
  static bool get canProcessNotifications {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == AppLifecycleState.resumed || 
           state == AppLifecycleState.inactive;
  }
  
  /// Get current app state string
  static String get currentAppState {
    final state = WidgetsBinding.instance.lifecycleState;
    switch (state) {
      case AppLifecycleState.resumed:
        return 'foreground';
      case AppLifecycleState.paused:
        return 'background';
      case AppLifecycleState.detached:
        return 'terminated';
      case AppLifecycleState.inactive:
        return 'inactive';
      case AppLifecycleState.hidden:
        return 'hidden';
      default:
        return 'unknown';
    }
  }
}
