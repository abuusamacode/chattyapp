import 'dart:io';
import 'package:flutter/services.dart';
import '../call/monitoring/call_logger.dart';
import 'janitor_service.dart';
// NEW: Import contact sync services
import '../sync/contact_sync_service.dart';
import '../sync/group_member_sync_service.dart';
import '../sync/sync_service.dart';

/// Background task manager for automated storage cleanup
///
/// Handles platform-specific background processing:
/// - Android: Uses WorkManager for periodic tasks
/// - iOS: Uses background fetch for opportunistic cleanup AND contact sync
class JanitorBackgroundManager {
  static JanitorBackgroundManager? _instance;
  static JanitorBackgroundManager get instance =>
      _instance ??= JanitorBackgroundManager._();
  JanitorBackgroundManager._();

  final _logger = CallLogger.instance;
  static const MethodChannel _channel =
      MethodChannel('chattick/janitor_background');

  bool _isInitialized = false;

  /// Initialize background task scheduling
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _logger.info('Initializing JanitorBackgroundManager');

      // Set up method call handler for background tasks
      _channel.setMethodCallHandler(_handleBackgroundCall);

      if (Platform.isAndroid) {
        await _setupAndroidWorkManager();
      } else if (Platform.isIOS) {
        await _setupIOSBackgroundFetch();
      }

      _isInitialized = true;
      _logger.info('JanitorBackgroundManager initialized successfully');
    } catch (e, stackTrace) {
      _logger.error(
          'Failed to initialize JanitorBackgroundManager', e, stackTrace);
    }
  }

  /// Handle background method calls from native platform
  Future<dynamic> _handleBackgroundCall(MethodCall call) async {
    try {
      _logger.info('Background method call received: ${call.method}');

      switch (call.method) {
        case 'performCleanup':
          return await _performBackgroundCleanup();
        case 'estimateCleanup':
          return await _performCleanupEstimate();
        // NEW: Handle iOS background sync tasks
        case 'performContactSync':
          return await _performBackgroundContactSync();
        case 'performOutboxSync':
          return await _performBackgroundOutboxSync();
        default:
          _logger.warning('Unknown background method: ${call.method}');
          return false;
      }
    } catch (e, stackTrace) {
      _logger.error(
          'Error handling background call: ${call.method}', e, stackTrace);
      return false;
    }
  }

  /// Perform cleanup in background
  Future<Map<String, dynamic>> _performBackgroundCleanup() async {
    try {
      _logger.info('Starting background cleanup');

      final result =
          await JanitorService.instance.runCleanup(isAutomatic: true);

      _logger.info('Background cleanup completed', {
        'success': !result.hasErrors,
        'filesDeleted': result.totalFilesDeleted,
        'spaceFreed': result.totalSpaceFreed,
      });

      return {
        'success': !result.hasErrors,
        'result': result.toJson(),
      };
    } catch (e, stackTrace) {
      _logger.error('Background cleanup failed', e, stackTrace);
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Perform cleanup estimate in background
  Future<Map<String, dynamic>> _performCleanupEstimate() async {
    try {
      final estimate = await JanitorService.instance.estimateCleanup();
      return {
        'success': true,
        'estimate': estimate.toJson(),
      };
    } catch (e, stackTrace) {
      _logger.error('Background estimate failed', e, stackTrace);
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Setup Android WorkManager for periodic cleanup
  Future<void> _setupAndroidWorkManager() async {
    try {
      await _channel.invokeMethod('setupWorkManager', {
        'intervalHours': 24, // Daily cleanup
        'requiresCharging': false,
        'requiresWifi': false,
        'requiredNetworkType': 'none',
      });

      _logger.info('Android WorkManager setup completed');
    } catch (e, stackTrace) {
      _logger.error('Failed to setup Android WorkManager', e, stackTrace);
    }
  }

  /// Setup iOS background fetch
  Future<void> _setupIOSBackgroundFetch() async {
    try {
      await _channel.invokeMethod('setupBackgroundFetch', {
        'minimumInterval': 24 * 60 * 60, // 24 hours in seconds
      });

      _logger.info('iOS background fetch setup completed');
    } catch (e, stackTrace) {
      _logger.error('Failed to setup iOS background fetch', e, stackTrace);
    }
  }

  /// Manually trigger cleanup (for settings button)
  Future<CleanupResult> triggerManualCleanup() async {
    try {
      _logger.info('Manual cleanup triggered');
      return await JanitorService.instance.runCleanup(isAutomatic: false);
    } catch (e, stackTrace) {
      _logger.error('Manual cleanup failed', e, stackTrace);
      rethrow;
    }
  }

  /// Get cleanup estimate (for settings display)
  Future<CleanupEstimate> getCleanupEstimate() async {
    try {
      return await JanitorService.instance.estimateCleanup();
    } catch (e, stackTrace) {
      _logger.error('Failed to get cleanup estimate', e, stackTrace);
      rethrow;
    }
  }

  /// Cancel all background tasks
  Future<void> cancelBackgroundTasks() async {
    try {
      await _channel.invokeMethod('cancelBackgroundTasks');
      _logger.info('Background tasks cancelled');
    } catch (e, stackTrace) {
      _logger.error('Failed to cancel background tasks', e, stackTrace);
    }
  }

  /// Check if background tasks are enabled
  Future<bool> isBackgroundTasksEnabled() async {
    try {
      final result = await _channel.invokeMethod('isBackgroundTasksEnabled');
      return result as bool? ?? false;
    } catch (e, stackTrace) {
      _logger.error('Failed to check background tasks status', e, stackTrace);
      return false;
    }
  }

  /// Dispose and cleanup
  void dispose() {
    _logger.info('JanitorBackgroundManager disposed');
    _isInitialized = false;
  }

  // NEW: Perform contact sync in background
  Future<Map<String, dynamic>> _performBackgroundContactSync() async {
    try {
      _logger.info('Starting background contact sync');

      // Use the actual ContactSyncService API found in the codebase
      final contactResult = await ContactSyncService.syncAllMyContactsToLocal();
      final groupResult =
          await GroupMemberSyncService.syncAllGroupMembersToLocal();

      _logger.info('Background contact sync completed', {
        'success': contactResult.isSuccess && groupResult.isSuccess,
        'contactsSynced': contactResult.syncedCount,
        'groupMembersSynced': groupResult.syncedCount,
      });

      return {
        'success': contactResult.isSuccess && groupResult.isSuccess,
        'contactsSynced': contactResult.syncedCount,
        'groupMembersSynced': groupResult.syncedCount,
        'contactErrors': contactResult.error,
        'groupErrors': groupResult.error,
      };
    } catch (e, stackTrace) {
      _logger.error('Background contact sync failed', e, stackTrace);
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // NEW: Perform outbox sync in background
  Future<Map<String, dynamic>> _performBackgroundOutboxSync() async {
    try {
      _logger.info('Starting background outbox sync');

      // Use the actual SyncService processQueue method
      await SyncService().processQueue();

      _logger.info('Background outbox sync completed successfully');

      return {
        'success': true,
        'message': 'Outbox sync completed',
      };
    } catch (e, stackTrace) {
      _logger.error('Background outbox sync failed', e, stackTrace);
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}

/// Background entry point for cleanup tasks
/// This function is called by the background service
@pragma('vm:entry-point')
Future<void> janitorBackgroundEntry() async {
  try {
    // Initialize minimal required services for background operation
    await JanitorService.instance.initialize();

    // Perform cleanup
    final result = await JanitorService.instance.runCleanup(isAutomatic: true);

    print(
        'Background janitor cleanup completed: ${result.totalFilesDeleted} files, ${result.totalSpaceFreed} bytes');
  } catch (e) {
    print('Background janitor cleanup failed: $e');
  }
}
