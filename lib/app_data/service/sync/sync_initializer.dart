import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'sync_service.dart';
import 'failure_metrics.dart';
import 'workmanager_dispatcher.dart';
import 'package:workmanager/workmanager.dart';
// NEW: Import contact and group sync services
import 'contact_sync_service.dart';
import 'group_member_sync_service.dart';
import 'profile_image_sync_service.dart'; // NEW: Profile image sync
// NEW: Import referral sync service
import '../referral/referral_sync_service.dart';
// NEW: Import required services for enhanced sync logic
import '../../../screens/auth/service/auth_service.dart';
import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart';
import '../../../local_database/drift/daos/local_app_settings_dao.dart';

final syncMetricsProvider = StreamProvider<SyncMetrics>((ref) {
  return SyncService.metricsStream();
});

/// Initializes background sync for offline-first outbox processing.
/// - Triggers an initial sync on startup
/// - Listens to connectivity changes and re-triggers sync when network is back
/// - Optionally runs periodic sync to drain backlog
/// - NEW: Handles contact and group member sync integration
class SyncInitializer {
  SyncInitializer._();
  static final SyncInitializer instance = SyncInitializer._();

  final Connectivity _connectivity = Connectivity();
  AppDriftDatabase get _db => LocalDatabaseHelper.database;
  LocalAppSettingsDao get _settingsDao => _db.localAppSettingsDao;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _periodicTimer;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Kick off an initial attempt to drain any pending outbox items
    _safeProcessQueue(reason: 'app_start');

    // NEW: Perform initial contact sync if needed
    _safeContactSync(reason: 'app_start');

    // NEW: Perform initial profile image sync (progressive loading)
    _safeProfileImageSync(reason: 'app_start');

    // NEW: Perform initial referral sync
    _safeReferralSync(reason: 'app_start');

    // Initialize WorkManager (Android only)
    if (Platform.isAndroid) {
      try {
        await Workmanager()
            .initialize(callbackDispatcher, isInDebugMode: kDebugMode);

        // Schedule periodic tasks with adaptive backoff
        final syncFail = await TaskFailureMetricsProvider.get(taskPeriodicSync);
        final mediaFail = await TaskFailureMetricsProvider.get(taskMediaRetry);

        await Workmanager().registerPeriodicTask(
          taskPeriodicSync,
          taskPeriodicSync,
          frequency: const Duration(minutes: 15),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          initialDelay: syncFail.backoffDuration(
              base: const Duration(minutes: 15), max: const Duration(hours: 1)),
          constraints: Constraints(networkType: NetworkType.connected),
        );

        await Workmanager().registerPeriodicTask(
          taskMediaRetry,
          taskMediaRetry,
          frequency: const Duration(minutes: 30),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          initialDelay: mediaFail.backoffDuration(
              base: const Duration(minutes: 30), max: const Duration(hours: 2)),
          constraints: Constraints(networkType: NetworkType.connected),
        );

        // NEW: Register contact sync task
        await Workmanager().registerPeriodicTask(
          taskContactSync,
          taskContactSync,
          frequency: const Duration(hours: 6),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.connected),
        );

        // Register call log sync task (every 4 hours)
        await Workmanager().registerPeriodicTask(
          taskCallLogSync,
          taskCallLogSync,
          frequency: const Duration(hours: 4),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.connected),
        );

        // NEW: Register profile image sync task (every 12 hours)
        await Workmanager().registerPeriodicTask(
          taskProfileImageSync,
          taskProfileImageSync,
          frequency: const Duration(hours: 12),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.connected),
        );

        await Workmanager().registerPeriodicTask(
          taskJanitorCleanup,
          taskJanitorCleanup,
          frequency: const Duration(hours: 24),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.notRequired),
        );

        // Register message deletion tasks (every 15 minutes)
        await Workmanager().registerPeriodicTask(
          taskDeleteSeenMessages,
          taskDeleteSeenMessages,
          frequency: const Duration(minutes: 15),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.connected),
        );

        await Workmanager().registerPeriodicTask(
          taskDeleteUnseenMessages,
          taskDeleteUnseenMessages,
          frequency: const Duration(minutes: 15),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.connected),
        );

        await Workmanager().registerPeriodicTask(
          taskMessageDisappearing,
          taskMessageDisappearing,
          frequency: const Duration(minutes: 15),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.connected),
        );

        await Workmanager().registerPeriodicTask(
          taskWipeMessagesAfter,
          taskWipeMessagesAfter,
          frequency: const Duration(minutes: 15),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
          constraints: Constraints(networkType: NetworkType.connected),
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[SyncInitializer] WorkManager init failed: $e');
        }
      }
    }

    // Listen for connectivity changes
    _connectivitySub = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        final hasConnection = results.any((r) => r != ConnectivityResult.none);
        if (hasConnection) {
          final names = results.map((r) => r.name).join(',');
          _safeProcessQueue(reason: 'connectivity_restored([$names])');
          // NEW: Also trigger contact sync on connectivity restore
          _safeContactSync(reason: 'connectivity_restored');
          // NEW: Also trigger profile image sync on connectivity restore
          _safeProfileImageSync(reason: 'connectivity_restored');
          // NEW: Trigger referral sync on connectivity restore
          _safeReferralSync(reason: 'connectivity_restored');
        } else {
          if (kDebugMode) {
            print('[SyncInitializer] Connectivity lost');
          }
        }
      },
      onError: (e) {
        if (kDebugMode) {
          print('[SyncInitializer] Connectivity listener error: $e');
        }
      },
    );

    // Periodic sync safeguard (lightweight)
    _periodicTimer ??= Timer.periodic(const Duration(minutes: 5), (_) {
      _safeProcessQueue(reason: 'periodic');
    });
  }

  Future<void> dispose() async {
    await _connectivitySub?.cancel();
    _connectivitySub = null;
    _periodicTimer?.cancel();
    _periodicTimer = null;
    _initialized = false;
  }

  void _safeProcessQueue({required String reason}) async {
    try {
      if (kDebugMode) {
        print(
            '[SyncInitializer] Triggering SyncService.processQueue (reason=$reason)');
      }
      await SyncService().processQueue();
    } catch (e) {
      if (kDebugMode) {
        print('[SyncInitializer] processQueue error: $e');
      }
    }
  }

  // NEW: Safe contact sync method
  void _safeContactSync({required String reason}) async {
    try {
      if (kDebugMode) {
        print('[SyncInitializer] Triggering contact sync (reason=$reason)');
      }

      // Check if we need a full sync or incremental
      final shouldFullSync = await _shouldPerformFullContactSync();

      if (shouldFullSync) {
        final contactResult =
            await ContactSyncService.syncAllMyContactsToLocal();
        final groupResult =
            await GroupMemberSyncService.syncAllGroupMembersToLocal();

        // Update sync timestamp if both operations were successful
        if (contactResult.isSuccess && groupResult.isSuccess) {
          await _updateLastSyncTimestamp();
          if (kDebugMode) {
            print(
                '[SyncInitializer] Full sync completed: ${contactResult.syncedCount} contacts, ${groupResult.syncedCount} group members');
          }
        }
      } else {
        final contactResult = await ContactSyncService.syncOutdatedContacts();
        if (kDebugMode && contactResult.isSuccess) {
          print(
              '[SyncInitializer] Incremental sync completed: ${contactResult.syncedCount} contacts updated');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SyncInitializer] contact sync error: $e');
      }
    }
  }

  // NEW: Safe profile image sync method
  void _safeProfileImageSync({required String reason}) async {
    try {
      if (kDebugMode) {
        print(
            '[SyncInitializer] Triggering profile image sync (reason=$reason)');
      }

      // Fire and forget - don't block app start
      ProfileImageSyncService.syncAllProfileImages().catchError((e) {
        if (kDebugMode) {
          print('[SyncInitializer] profile image sync error: $e');
        }
        return ProfileImageSyncResult.failure(e.toString());
      });
    } catch (e) {
      if (kDebugMode) {
        print('[SyncInitializer] profile image sync error: $e');
      }
    }
  }

  // NEW: Safe referral sync method
  void _safeReferralSync({required String reason}) async {
    try {
      if (kDebugMode) {
        print('[SyncInitializer] Triggering referral sync (reason=$reason)');
      }

      // Fire and forget - don't block app start
      ReferralSyncService().syncNow().catchError((e) {
        if (kDebugMode) {
          print('[SyncInitializer] referral sync error: $e');
        }
        return false;
      });
    } catch (e) {
      if (kDebugMode) {
        print('[SyncInitializer] referral sync error: $e');
      }
    }
  }

  // NEW: Check if full contact sync is needed
  Future<bool> _shouldPerformFullContactSync() async {
    try {
      final myId = AuthService().getCurrentUser()?.phoneNumber;
      if (myId == null) return true;

      // Check app settings for last sync timestamp
      final settings = await _settingsDao.getSettingsByUserId(myId);

      if (settings?.lastSyncedAt == null) {
        return true; // Never synced
      }

      // Full sync if last sync was more than 24 hours ago
      final timeSinceLastSync =
          DateTime.now().difference(settings!.lastSyncedAt!);
      if (timeSinceLastSync > const Duration(hours: 24)) {
        return true;
      }

      // Check if we have any local contacts
      final localContacts = await ContactSyncService.getAllLocalContacts();
      return localContacts.isEmpty;
    } catch (e) {
      if (kDebugMode) {
        print('[SyncInitializer] Error checking sync need: $e');
      }
      return true; // Default to full sync on error
    }
  }

  // NEW: Update last sync timestamp in local settings
  Future<void> _updateLastSyncTimestamp() async {
    try {
      final myId = AuthService().getCurrentUser()?.phoneNumber;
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

      if (kDebugMode) {
        print('[SyncInitializer] Updated sync timestamp');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SyncInitializer] Failed to update sync timestamp: $e');
      }
    }
  }

  Future<void> triggerProcessQueue({required String reason}) async {
    return _safeProcessQueue(reason: reason);
  }

  // NEW: Manual contact sync trigger
  Future<void> triggerContactSync({required String reason}) async {
    return _safeContactSync(reason: reason);
  }

  // NEW: Group member sync when joining a group
  Future<void> onGroupJoined(String groupId) async {
    try {
      if (kDebugMode) {
        print('[SyncInitializer] Syncing members for new group: $groupId');
      }
      await GroupMemberSyncService.onGroupJoined(groupId);
    } catch (e) {
      if (kDebugMode) {
        print('[SyncInitializer] group member sync error: $e');
      }
    }
  }
}
