// imports trimmed
import 'package:chattik/app_data/service/call/core/call_coordinator.dart';
import 'package:chattik/app_data/service/network/network_status_provider.dart';
import 'package:chattik/global_widgets/empty_flow/empty_icon_text.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/calls/provider/production_call_provider.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
// unused import removed
import 'package:firebase_database/firebase_database.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:flutter/material.dart';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/providers/call_log_providers.dart';
import 'package:chattik/core/logging/app_logger.dart';
import '../../../app_data/service/call/core/call_types.dart';
import 'widgets/call_log_tile.dart';
import 'package:chattik/screens/dashboard/chats/chat/provider/screenshot_protection_provider.dart';

class CallsScreen extends ConsumerStatefulWidget {
  const CallsScreen({super.key});

  @override
  ConsumerState<CallsScreen> createState() => _CallsScreenState();
}

class _CallsScreenState extends ConsumerState<CallsScreen> {
  // Store reference to screenshot protection notifier for cleanup in dispose
  late ScreenshotProtectionNotifier _screenshotProtectionNotifier;
  // selection state for call logs
  final Set<String> _selectedCallIds = <String>{};

  bool get _isSelectionMode => _selectedCallIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    // Capture screenshot protection notifier for use in dispose
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _screenshotProtectionNotifier =
            ref.read(screenshotProtectionProvider.notifier);
      }
    });

    // Enable scoped screenshot protection for call logs
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(screenshotProtectionProvider.notifier).enterProtectedScreen(
              context: ScreenContext.callLogs,
              chatRoomId: '',
              isGroup: false,
            );
      }
    });
  }

  @override
  void dispose() {
    // Disable protection when leaving call logs
    // Use stored notifier instead of ref to avoid "Cannot use ref after disposed" error
    _screenshotProtectionNotifier.exitProtectedScreen(
      ScreenContext.callLogs,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final textTheme = Theme.of(context).textTheme;
    final callLogsAsync = ref.watch(productionCallLogsStreamProvider);
    final localLogsAsync =
        ref.watch(offlineCallLogsStreamProvider); // to compute unsynced
    final logger = AppLogger.instance;
    final callCoordinator = CallCoordinator.instance;
    // Log stream lengths for verification
    callLogsAsync.whenData((value) =>
        logger.i('📞 UI call_logs received mapped_count=${value.length}'));
    localLogsAsync.whenData((locals) {
      final unsynced = locals.where((e) => !e.synced).length;
      logger.i(
          '📞 UI local_call_logs raw_count=${locals.length} unsynced=$unsynced');
    });

    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode
            ? Text(
                '${_selectedCallIds.length} selected',
                style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
              )
            : Text(
                'Calls',
                style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
              ),
        actions: _isSelectionMode
            ? [
                IconButton(
                  tooltip: 'Cancel',
                  icon: Icon(Icons.close,
                      color: Theme.of(context).colorScheme.tertiary),
                  onPressed: () {
                    setState(() => _selectedCallIds.clear());
                  },
                ),
                IconButton(
                  tooltip: 'Delete selected',
                  icon: Icon(Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error),
                  onPressed: () async {
                    await _deleteSelected(ref, logger);
                  },
                ),
              ]
            : [
                PopupMenuButton<String>(
                  iconColor: Theme.of(context).colorScheme.tertiary,
                  icon: Icon(Icons.more_vert),
                  onSelected: (value) async {
                    switch (value) {
                      case 'clear_all':
                        // Show confirmation dialog
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(
                                AppLocalizations.of(context)!.clearCallLog,
                                style: textTheme.bodyLarge
                                    ?.copyWith(fontSize: 16.sp)),
                            content: Text(AppLocalizations.of(context)!
                                .areYouSureYouWantToClearAllCallLogsThisActionCannotBeUndone),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child:
                                    Text(AppLocalizations.of(context)!.cancel),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                child: Text(AppLocalizations.of(context)!.clear,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error)),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true) {
                          await ref
                              .read(offlineCallLogRepositoryProvider)
                              .clearAllCallLogs();
                          await _clearRemoteCallLogs();
                          logger.w('📞 UI requested clearAllCallLogs');

                          // Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(AppLocalizations.of(context)!
                                    .callLogsClearedSuccessfully)),
                          );
                        }
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'clear_all',
                      child: Row(
                        children: [
                          Icon(
                            Icons.clear_all,
                            size: 20.sp,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          SizedBox(width: 12.w),
                          Text(AppLocalizations.of(context)!.clearAllLogs,
                              style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.recentLog,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16.sp,
              ),
            ),
            SizedBox(height: 15.h),
            Expanded(
              child: callLogsAsync.when(
                data: (callLogs) {
                  if (callLogs.isEmpty) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        EmptyIconText(
                          icon: R.images.emptyCallsIcon,
                          text: AppLocalizations.of(context)!.noHistoryFound,
                        )
                      ],
                    );
                  }

                  // Unsynced banner
                  Widget? banner;
                  localLogsAsync.when(
                    data: (locals) {
                      final unsynced = locals.where((e) => !e.synced).length;
                      if (unsynced > 0) {
                        banner = Container(
                          padding:
                              EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                          margin: EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .secondary
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Syncing $unsynced log${unsynced == 1 ? '' : 's'}…',
                            style: textTheme.bodySmall,
                          ),
                        );
                      }
                    },
                    error: (_, __) {},
                    loading: () {},
                  );

                  return ListView.builder(
                    itemCount: callLogs.length,
                    itemBuilder: (context, index) {
                      final callLog = callLogs[index];
                      final isSelected =
                          _selectedCallIds.contains(callLog.callId);
                      return Column(
                        children: [
                          if (index == 0 && banner != null) banner!,
                          // Row with checkbox and tile; long-press toggles selection
                          InkWell(
                            onTap: () {
                              // if in selection mode, toggle selection
                              if (_isSelectionMode) {
                                setState(() {
                                  if (isSelected) {
                                    _selectedCallIds.remove(callLog.callId);
                                  } else {
                                    _selectedCallIds.add(callLog.callId);
                                  }
                                });
                              }
                            },
                            onLongPress: () {
                              // Only start selection mode with a long-press when
                              // no items are currently selected. After selection
                              // mode is active, use taps to toggle selection.
                              if (!_isSelectionMode) {
                                setState(() {
                                  _selectedCallIds.add(callLog.callId);
                                });
                              }
                            },
                            child: CallLogTile(
                              isSelected: isSelected,
                              callLogsModel: callLog,
                              onCallPressed: () async {
                                // Check network status before initiating call
                                final networkStatus =
                                    ref.read(NetworkStatusProvider);
                                if (!networkStatus.hasInternet) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(AppLocalizations.of(
                                              context)!
                                          .cannotStartVideoCallNoInternetConnection),
                                      backgroundColor:
                                          Theme.of(context).colorScheme.error,
                                    ),
                                  );
                                  return;
                                }

                                if (!callLog.isGroupCall) {
                                  // fetch group / contact details for the caller photo using callLog.contactId
                                  final contact = callLog.isGroupCall
                                      ? null
                                      : await AuthService()
                                          .getContactDetails(callLog.contactId);
                                  final profileImage = contact?.profileImage;
                                  await callCoordinator.initiateCall(
                                    callerPhotoUrl: profileImage,
                                    contactId: callLog.contactId,
                                    contactName: callLog.contactName,
                                    //  participants: callLog.,
                                    callType:
                                        callLog.callType.toString() == 'video'
                                            ? CallType.video
                                            : CallType.voice,
                                    isGroupCall: callLog.isGroupCall,
                                  );
                                } else if (callLog.isGroupCall) {
                                  final groupModel = await GroupChatService()
                                      .getGroupById(callLog.contactId);
                                  if (groupModel == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            AppLocalizations.of(context)!
                                                .cannotStartCallGroupNotFound),
                                        backgroundColor:
                                            Theme.of(context).colorScheme.error,
                                      ),
                                    );
                                    return;
                                  }
                                  await ref
                                      .read(unifiedCallStateNotifierProvider
                                          .notifier)
                                      .initiateGroupCall(
                                        groupModel: groupModel,
                                        callType: callLog.callType,
                                      );
                                }
                              },
                              onDeletePressed: () async {
                                await ref
                                    .read(offlineCallLogRepositoryProvider)
                                    .deleteCallLog(callLog.callId);
                                logger.i(
                                    '📞 UI deleted call log id=${callLog.callId}');
                                // if it was selected, remove from selection
                                setState(() {
                                  _selectedCallIds.remove(callLog.callId);
                                });
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(),
                ),
                error: (error, stackTrace) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48.sp,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        AppLocalizations.of(context)!.failedToLoadCallLogs,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        error.toString(),
                        style: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Confirm and delete selected call logs
  Future<void> _deleteSelected(WidgetRef ref, AppLogger logger) async {
    if (_selectedCallIds.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.clearCallLog,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(fontSize: 16.sp)),
        content: Text(
            'Delete ${_selectedCallIds.length} selected call log${_selectedCallIds.length == 1 ? '' : 's'}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context)!.clear,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final idsToDelete = List<String>.from(_selectedCallIds);
    var deleted = 0;
    for (final id in idsToDelete) {
      try {
        await ref.read(offlineCallLogRepositoryProvider).deleteCallLog(id);
        deleted++;
        logger.i('📞 UI deleted call log id=$id (bulk)');
      } catch (e) {
        logger.e('Error deleting call log id=$id: $e');
      }
    }

    setState(() {
      _selectedCallIds.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('$deleted call log${deleted == 1 ? '' : 's'} deleted')),
    );
  }

  // clear call logs from RTDB
  Future<void> _clearRemoteCallLogs() async {
    final phone = AuthService().getCurrentUser()?.phoneNumber;
    if (phone == null || phone.isEmpty) return;
    final FirebaseDatabase realTimeDb = DatabaseService.instance.database;
    try {
      final ref = realTimeDb.ref().child('callLogs').child(phone);
      await ref.remove();
    } catch (e) {
      // Silently ignore; RTDB mirror may not exist.
      logger.e('Error clearing remote call logs: $e');
    }
  }
}
