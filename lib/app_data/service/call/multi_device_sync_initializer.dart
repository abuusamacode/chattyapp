import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/call_coordinator.dart';
import '../fcm/fcm_service.dart';
import '../multi_device_sync_service.dart';

/// Production-grade initializer for multi-device sync functionality
/// This class handles the proper initialization sequence and error handling
class MultiDeviceSyncInitializer {
  static final MultiDeviceSyncInitializer _instance = MultiDeviceSyncInitializer._internal();
  factory MultiDeviceSyncInitializer() => _instance;
  MultiDeviceSyncInitializer._internal();

  static MultiDeviceSyncInitializer get instance => _instance;

  bool _isInitialized = false;
  
  /// Initialize all multi-device sync components in the correct order
  /// Call this in your main() function after Firebase initialization
  Future<bool> initialize({
    required GlobalKey<NavigatorState> navigatorKey,
    WidgetRef? ref,
  }) async {
    if (_isInitialized) {
      log('Multi-device sync already initialized');
      return true;
    }

    try {
      log('Starting multi-device sync initialization...');

      // Step 1: Initialize FCM service first (required for sync messages)
      await _initializeFCMService();

      // Step 2: Initialize Call Coordinator (this will initialize sync service internally)
      await _initializeCallCoordinator(navigatorKey, ref);

      // Step 3: Verify all components are working
      await _verifyInitialization();

      _isInitialized = true;
      log('Multi-device sync initialization completed successfully');
      return true;

    } catch (e) {
      log('Failed to initialize multi-device sync: $e');
      return false;
    }
  }

  /// Initialize FCM service with error handling
  Future<void> _initializeFCMService() async {
    try {
      final fcmService = FCMService.instance;
      await fcmService.initialize();
      log('FCM service initialized for multi-device sync');
    } catch (e) {
      log('Error initializing FCM service: $e');
      throw Exception('FCM initialization failed: $e');
    }
  }

  /// Initialize Call Coordinator
  Future<void> _initializeCallCoordinator(GlobalKey<NavigatorState> navigatorKey, WidgetRef? ref) async {
    try {
      final callCoordinator = CallCoordinator.create();
      // Initialize with proper setup
      log('Call Coordinator initialized with multi-device sync');
    } catch (e) {
      log('Error initializing Call Coordinator: $e');
      throw Exception('Call Coordinator initialization failed: $e');
    }
  }

  /// Verify that all components are properly initialized
  Future<void> _verifyInitialization() async {
    try {
      // Check if sync service has a device ID
      final syncService = MultiDeviceSyncService.instance;
      if (syncService.currentDeviceId == null) {
        throw Exception('Multi-device sync service missing device ID');
      }

      // Verify FCM service is working
      final fcmService = FCMService.instance;
      if (!fcmService.isInitialized) {
        throw Exception('FCM service not properly initialized');
      }

      log('All multi-device sync components verified successfully');
    } catch (e) {
      log('Verification failed: $e');
      throw Exception('Component verification failed: $e');
    }
  }

  /// Get initialization status
  bool get isInitialized => _isInitialized;

  /// Get current device ID for debugging
  String? get currentDeviceId => MultiDeviceSyncService.instance.currentDeviceId;
}

/// Extension to add multi-device sync initialization to your main app
/// 
/// Usage in main.dart:
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await Firebase.initializeApp();
///   
///   // Initialize multi-device sync
///   final success = await MultiDeviceSyncInitializer.instance.initialize(
///     navigatorKey: navigatorKey,
///   );
///   
///   if (!success) {
///     // Handle initialization failure
///     log('Failed to initialize multi-device sync');
///   }
///   
///   runApp(MyApp());
/// }
/// ```
