import 'package:workmanager/workmanager.dart';
import 'package:flutter/foundation.dart';
import 'sync_service.dart';
import 'sync_lock.dart';
import 'failure_metrics.dart';
import 'package:flutter/widgets.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:chattik/firebase_options.dart';
import 'package:chattik/local_database/local_database_helper.dart';
// NEW: Import contact sync services
import 'contact_sync_service.dart';
import 'group_member_sync_service.dart';
import 'call_log_sync_service.dart';
import 'profile_image_sync_service.dart'; // NEW: Profile image sync
// Message deletion services
import 'package:chattik/screens/dashboard/chats/chat/service/delete_seen_messages_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/delete_unseen_messages_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/message_disappearing_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/wipe_messages_after_service.dart';

const String taskPeriodicSync = 'periodic_sync';
const String taskMediaRetry = 'media_upload_retry';
const String taskJanitorCleanup = 'janitor_cleanup';
// NEW: Contact sync task
const String taskContactSync = 'contact_sync';
const String taskCallLogSync = 'call_log_sync';
const String taskProfileImageSync =
    'profile_image_sync'; // NEW: Profile image sync task

// Message deletion tasks
const String taskDeleteSeenMessages = 'delete_seen_messages';
const String taskDeleteUnseenMessages = 'delete_unseen_messages';
const String taskMessageDisappearing = 'message_disappearing';
const String taskWipeMessagesAfter = 'wipe_messages_after';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // Bootstrap background isolate
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform);
      await LocalDatabaseHelper.init();
    } catch (e) {
      if (kDebugMode) debugPrint('[WM] Bootstrap init failed: $e');
    }
    final lock = SyncLock('bg_sync');
    final acquired = await lock.tryAcquire(timeout: const Duration(seconds: 3));
    if (!acquired) {
      if (kDebugMode) debugPrint('[WM] Could not acquire lock for $task');
      return false;
    }
    try {
      switch (task) {
        case taskPeriodicSync:
          await SyncService().processQueue();
          await TaskFailureMetricsProvider.reset(taskPeriodicSync);
          return true;
        case taskMediaRetry:
          await SyncService().processQueue();
          await TaskFailureMetricsProvider.reset(taskMediaRetry);
          return true;
        case taskJanitorCleanup:
          // Leverage existing janitor background if any; no-op placeholder
          await TaskFailureMetricsProvider.reset(taskJanitorCleanup);
          return true;
        // NEW: Handle contact sync background task
        case taskContactSync:
          if (kDebugMode) debugPrint('[WM] Running background contact sync');
          final contactResult =
              await ContactSyncService.syncAllMyContactsToLocal();
          final groupResult =
              await GroupMemberSyncService.syncAllGroupMembersToLocal();

          if (contactResult.isSuccess && groupResult.isSuccess) {
            await TaskFailureMetricsProvider.reset(taskContactSync);
            if (kDebugMode) {
              debugPrint(
                  '[WM] Contact sync completed: ${contactResult.syncedCount} contacts, ${groupResult.syncedCount} group members');
            }
            return true;
          } else {
            if (kDebugMode) {
              debugPrint(
                  '[WM] Contact sync failed: ${contactResult.error}, ${groupResult.error}');
            }
            return false;
          }
        case taskCallLogSync:
          if (kDebugMode) debugPrint('[WM] Running background call log sync');
          try {
            await CallLogSyncService.syncNow();
            await TaskFailureMetricsProvider.reset(taskCallLogSync);
            if (kDebugMode) debugPrint('[WM] Call log sync completed');
            return true;
          } catch (e) {
            if (kDebugMode) debugPrint('[WM] Call log sync failed: $e');
            return false;
          }
        // NEW: Handle profile image sync background task
        case taskProfileImageSync:
          if (kDebugMode) {
            debugPrint('[WM] Running background profile image sync');
          }
          try {
            final result = await ProfileImageSyncService.syncAllProfileImages();
            if (result.isSuccess) {
              await TaskFailureMetricsProvider.reset(taskProfileImageSync);
              if (kDebugMode) {
                debugPrint(
                    '[WM] Profile image sync completed: ${result.syncedCount} images synced');
              }
              return true;
            } else {
              if (kDebugMode) {
                debugPrint('[WM] Profile image sync failed: ${result.error}');
              }
              return false;
            }
          } catch (e) {
            if (kDebugMode) debugPrint('[WM] Profile image sync failed: $e');
            return false;
          }
        // Message deletion tasks
        case taskDeleteSeenMessages:
          if (kDebugMode) {
            debugPrint('[WM] Running delete seen messages cleanup');
          }
          try {
            DeleteSeenMessagesService().initialize();
            await DeleteSeenMessagesService().triggerCleanup();
            await TaskFailureMetricsProvider.reset(taskDeleteSeenMessages);
            if (kDebugMode) debugPrint('[WM] Delete seen messages completed');
            return true;
          } catch (e) {
            if (kDebugMode) debugPrint('[WM] Delete seen messages failed: $e');
            return false;
          }
        case taskDeleteUnseenMessages:
          if (kDebugMode) {
            debugPrint('[WM] Running delete unseen messages cleanup');
          }
          try {
            DeleteUnseenMessagesService.instance.initialize();
            await DeleteUnseenMessagesService.instance.triggerCleanup();
            await TaskFailureMetricsProvider.reset(taskDeleteUnseenMessages);
            if (kDebugMode) debugPrint('[WM] Delete unseen messages completed');
            return true;
          } catch (e) {
            if (kDebugMode) {
              debugPrint('[WM] Delete unseen messages failed: $e');
            }
            return false;
          }
        case taskMessageDisappearing:
          if (kDebugMode) {
            debugPrint('[WM] Running message disappearing cleanup');
          }
          try {
            MessageDisappearingService.instance.initialize();
            await MessageDisappearingService.instance.triggerCleanup();
            await TaskFailureMetricsProvider.reset(taskMessageDisappearing);
            if (kDebugMode) debugPrint('[WM] Message disappearing completed');
            return true;
          } catch (e) {
            if (kDebugMode) debugPrint('[WM] Message disappearing failed: $e');
            return false;
          }
        case taskWipeMessagesAfter:
          if (kDebugMode) {
            debugPrint('[WM] Running wipe messages after cleanup');
          }
          try {
            await WipeMessagesAfterService.instance.initialize();
            await WipeMessagesAfterService.instance.triggerCleanup();
            await TaskFailureMetricsProvider.reset(taskWipeMessagesAfter);
            if (kDebugMode) debugPrint('[WM] Wipe messages after completed');
            return true;
          } catch (e) {
            if (kDebugMode) debugPrint('[WM] Wipe messages after failed: $e');
            return false;
          }
        default:
          return true;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[WM] Task $task failed: $e');
      // Persist failure for backoff
      try {
        await TaskFailureMetricsProvider.increment(task);
      } catch (_) {}
      return false;
    } finally {
      await lock.release();
    }
  });
}
