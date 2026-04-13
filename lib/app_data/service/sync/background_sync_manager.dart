import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';

import '../../../screens/auth/service/auth_service.dart';
import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';
import '../../../local_database/drift/daos/local_app_settings_dao.dart';
import 'contact_sync_service.dart';
import 'group_member_sync_service.dart';

/// Background Sync Manager - Orchestrates offline-first synchronization
///
/// Responsibilities:
/// - Coordinate contact and group member syncing
/// - Handle background sync tasks
/// - Manage sync scheduling and priorities
/// - Integrate with app lifecycle events
/// - Provide unified sync status and progress
class BackgroundSyncManager {
  static final AuthService _authService = AuthService();
  static AppDriftDatabase get _db => LocalDatabaseHelper.database;
  static LocalAppSettingsDao get _settingsDao => _db.localAppSettingsDao;

  // Sync status tracking
  static final StreamController<SyncStatus> _syncStatusController =
      StreamController<SyncStatus>.broadcast();
  static Stream<SyncStatus> get syncStatusStream =>
      _syncStatusController.stream;

  static SyncStatus _currentStatus = SyncStatus.idle();
  static DateTime? _lastFullSync;
  static Timer? _connectivityTimer;

  /// Initialize the background sync manager

  /// Check if device is online
  static Future<bool> _isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  /// Perform full sync (contacts + group members)
  static Future<SyncResult> performFullSync() async {
    if (!await _isOnline()) {
      _updateSyncStatus(SyncStatus.offline());
      return SyncResult.failure('Device is offline');
    }

    try {
      debugPrint('🔄 Starting full sync');
      _updateSyncStatus(SyncStatus.syncing(0, 'Starting full sync...'));

      final stopwatch = Stopwatch()..start();
      int totalSynced = 0;
      int totalFailed = 0;
      List<String> errors = [];

      // Step 1: Sync all contacts
      _updateSyncStatus(SyncStatus.syncing(25, 'Syncing contacts...'));
      final contactResult = await ContactSyncService.syncAllMyContactsToLocal();

      if (contactResult.isSuccess) {
        totalSynced += contactResult.syncedCount;
        totalFailed += contactResult.failedCount;
        debugPrint(
            '🔄 Contact sync completed: ${contactResult.syncedCount} synced, ${contactResult.failedCount} failed');
      } else {
        errors.add('Contact sync failed: ${contactResult.error}');
        debugPrint('🔄 Contact sync failed: ${contactResult.error}');
      }

      // Step 2: Sync group members
      _updateSyncStatus(SyncStatus.syncing(75, 'Syncing group members...'));
      final groupResult =
          await GroupMemberSyncService.syncAllGroupMembersToLocal();

      if (groupResult.isSuccess) {
        totalSynced += groupResult.syncedCount;
        totalFailed += groupResult.failedCount;
        debugPrint(
            '🔄 Group member sync completed: ${groupResult.syncedCount} synced, ${groupResult.failedCount} failed');
      } else {
        errors.add('Group member sync failed: ${groupResult.error}');
        debugPrint('🔄 Group member sync failed: ${groupResult.error}');
      }

      stopwatch.stop();
      _lastFullSync = DateTime.now();

      // Update sync timestamp in local settings
      await _updateLastSyncTimestamp();

      final result = SyncResult.success(
        syncedCount: totalSynced,
        failedCount: totalFailed,
        duration: stopwatch.elapsed,
        errors: errors,
      );

      _updateSyncStatus(
          SyncStatus.completed(totalSynced, totalFailed, stopwatch.elapsed));
      debugPrint(
          '🔄 Full sync completed in ${stopwatch.elapsed}: $totalSynced synced, $totalFailed failed');

      return result;
    } catch (e) {
      debugPrint('🔄 Full sync failed: $e');
      _updateSyncStatus(SyncStatus.error('Full sync failed: $e'));
      return SyncResult.failure(e.toString());
    }
  }

  /// Perform incremental sync (only outdated data)
  static Future<SyncResult> performIncrementalSync() async {
    if (!await _isOnline()) {
      _updateSyncStatus(SyncStatus.offline());
      return SyncResult.failure('Device is offline');
    }

    try {
      debugPrint('🔄 Starting incremental sync');
      _updateSyncStatus(SyncStatus.syncing(0, 'Starting incremental sync...'));

      final stopwatch = Stopwatch()..start();
      int totalSynced = 0;
      int totalFailed = 0;

      // Sync only outdated contacts
      _updateSyncStatus(
          SyncStatus.syncing(50, 'Updating outdated contacts...'));
      final contactResult = await ContactSyncService.syncOutdatedContacts();

      if (contactResult.isSuccess) {
        totalSynced += contactResult.syncedCount;
        totalFailed += contactResult.failedCount;
      }

      stopwatch.stop();

      final result = SyncResult.success(
        syncedCount: totalSynced,
        failedCount: totalFailed,
        duration: stopwatch.elapsed,
      );

      _updateSyncStatus(
          SyncStatus.completed(totalSynced, totalFailed, stopwatch.elapsed));
      debugPrint(
          '🔄 Incremental sync completed: $totalSynced synced, $totalFailed failed');

      return result;
    } catch (e) {
      debugPrint('🔄 Incremental sync failed: $e');
      _updateSyncStatus(SyncStatus.error('Incremental sync failed: $e'));
      return SyncResult.failure(e.toString());
    }
  }

  /// Sync when connectivity changes (device comes online)
  static Future<void> syncOnConnectivityChange() async {
    try {
      if (await _shouldPerformFullSync()) {
        await performFullSync();
      } else {
        await performIncrementalSync();
      }
    } catch (e) {
      debugPrint('🔄 Connectivity sync failed: $e');
    }
  }

  /// Sync specific contact by ID
  static Future<bool> syncContact(String contactId) async {
    if (!await _isOnline()) return false;

    try {
      _updateSyncStatus(SyncStatus.syncing(0, 'Syncing contact...'));
      final success = await ContactSyncService.syncContactToLocal(contactId);

      if (success) {
        _updateSyncStatus(SyncStatus.completed(1, 0, Duration.zero));
      } else {
        _updateSyncStatus(SyncStatus.error('Failed to sync contact'));
      }

      return success;
    } catch (e) {
      _updateSyncStatus(SyncStatus.error('Contact sync failed: $e'));
      return false;
    }
  }

  /// Sync specific group members
  static Future<bool> syncGroupMembers(String groupId) async {
    if (!await _isOnline()) return false;

    try {
      _updateSyncStatus(SyncStatus.syncing(0, 'Syncing group members...'));
      final result =
          await GroupMemberSyncService.syncGroupMembersToLocal(groupId);

      if (result.isSuccess) {
        _updateSyncStatus(SyncStatus.completed(
            result.syncedCount, result.failedCount, Duration.zero));
        return true;
      } else {
        _updateSyncStatus(SyncStatus.error('Failed to sync group members'));
        return false;
      }
    } catch (e) {
      _updateSyncStatus(SyncStatus.error('Group sync failed: $e'));
      return false;
    }
  }

  /// Check if full sync should be performed
  static Future<bool> _shouldPerformFullSync() async {
    try {
      // If never synced, perform full sync
      if (_lastFullSync == null) {
        final settings = await _getUserSettings();
        if (settings?.lastSyncedAt == null) {
          return true;
        }
        _lastFullSync = settings?.lastSyncedAt;
      }

      // Perform full sync if last sync was more than 24 hours ago
      if (_lastFullSync != null) {
        final timeSinceLastSync = DateTime.now().difference(_lastFullSync!);
        return timeSinceLastSync > const Duration(hours: 24);
      }

      return true;
    } catch (e) {
      debugPrint('🔄 Error checking sync need: $e');
      return true; // Default to full sync on error
    }
  }

  /// Update last sync timestamp in local settings
  static Future<void> _updateLastSyncTimestamp() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return;
      final now = DateTime.now();
      final existing = await _settingsDao.getSettingsByUserId(myId);

      if (existing == null) {
        await _settingsDao.insertSettings(
          LocalAppSettingsTablesCompanion.insert(
            userId: myId,
            lastSyncedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
      } else {
        await (_db.update(_db.localAppSettingsTables)
              ..where((tbl) => tbl.userId.equals(myId)))
            .write(
          LocalAppSettingsTablesCompanion(
            lastSyncedAt: Value(now),
            updatedAt: Value(now),
            version: Value(existing.version + 1),
          ),
        );
      }
    } catch (e) {
      debugPrint('🔄 Failed to update sync timestamp: $e');
    }
  }

  /// Get user settings from local database
  static Future<LocalAppSettingsTable?> _getUserSettings() async {
    try {
      final myId = _authService.getCurrentUser()?.phoneNumber;
      if (myId == null) return null;

      return await _settingsDao.getSettingsByUserId(myId);
    } catch (e) {
      debugPrint('🔄 Failed to get user settings: $e');
      return null;
    }
  }

  /// Update sync status and notify listeners
  static void _updateSyncStatus(SyncStatus status) {
    _currentStatus = status;
    _syncStatusController.add(status);
  }

  /// Get current sync status
  static SyncStatus get currentStatus => _currentStatus;

  /// Handle app lifecycle changes
  static Future<void> onAppResumed() async {
    debugPrint('🔄 App resumed, checking for sync');
    if (await _isOnline()) {
      unawaited(performIncrementalSync());
    }
  }

  static Future<void> onAppPaused() async {
    debugPrint('🔄 App paused');
    _connectivityTimer?.cancel();
  }

  /// Clean up resources
  static Future<void> dispose() async {
    _connectivityTimer?.cancel();
    await _syncStatusController.close();
    await Workmanager().cancelAll();
    debugPrint('🔄 Background Sync Manager disposed');
  }
}

/// Sync status representation
class SyncStatus {
  final SyncState state;
  final int progress; // 0-100
  final String? message;
  final int? syncedCount;
  final int? failedCount;
  final Duration? duration;
  final String? error;

  SyncStatus._({
    required this.state,
    this.progress = 0,
    this.message,
    this.syncedCount,
    this.failedCount,
    this.duration,
    this.error,
  });

  factory SyncStatus.idle() => SyncStatus._(state: SyncState.idle);

  factory SyncStatus.syncing(int progress, String message) => SyncStatus._(
        state: SyncState.syncing,
        progress: progress,
        message: message,
      );

  factory SyncStatus.completed(int synced, int failed, Duration duration) =>
      SyncStatus._(
        state: SyncState.completed,
        progress: 100,
        syncedCount: synced,
        failedCount: failed,
        duration: duration,
      );

  factory SyncStatus.error(String error) => SyncStatus._(
        state: SyncState.error,
        error: error,
      );

  factory SyncStatus.offline() => SyncStatus._(
        state: SyncState.offline,
        message: 'Device is offline',
      );
}

enum SyncState { idle, syncing, completed, error, offline }

/// Sync result representation
class SyncResult {
  final bool isSuccess;
  final String? error;
  final int syncedCount;
  final int failedCount;
  final Duration? duration;
  final List<String> errors;

  SyncResult._({
    required this.isSuccess,
    this.error,
    this.syncedCount = 0,
    this.failedCount = 0,
    this.duration,
    this.errors = const [],
  });

  factory SyncResult.success({
    int syncedCount = 0,
    int failedCount = 0,
    Duration? duration,
    List<String> errors = const [],
  }) {
    return SyncResult._(
      isSuccess: true,
      syncedCount: syncedCount,
      failedCount: failedCount,
      duration: duration,
      errors: errors,
    );
  }

  factory SyncResult.failure(String error) {
    return SyncResult._(
      isSuccess: false,
      error: error,
    );
  }

  @override
  String toString() {
    if (isSuccess) {
      return 'SyncResult(success: synced=$syncedCount, failed=$failedCount, duration=$duration)';
    } else {
      return 'SyncResult(failure: $error)';
    }
  }
}
