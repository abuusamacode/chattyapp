import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/empty_flow/empty_icon_text.dart';
import 'package:chattik/app_data/provider/firestore_notification_provider.dart';
import 'package:chattik/app_data/model/firestore_notification_model.dart';
import 'package:chattik/app_data/service/notification/test_notification_service.dart';
import 'package:chattik/global_widgets/firestore_notification_tile.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../app_data/resources/resource.dart';
import 'package:chattik/core/logging/app_logger.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  final FirestoreNotificationCategory? initialCategory;

  const NotificationsScreen({
    super.key,
    this.initialCategory,
  });

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  FirestoreNotificationCategory selectedCategory =
      FirestoreNotificationCategory.all;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      selectedCategory = widget.initialCategory!;
      ref.read(selectedFirestoreNotificationCategoryProvider.notifier).state =
          selectedCategory;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final categories = ref.watch(firestoreNotificationCategoriesProvider);

    // Use Firestore notifications stream
    final notificationsStream =
        ref.watch(firestoreNotificationsByCategoryProvider(selectedCategory));

    final unreadCount = ref.watch(firestoreUnreadNotificationsCountProvider);

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.notifications,
          style: textTheme.bodyMedium?.copyWith(fontSize: 20.sp),
        ),
        actions: [
          PopupMenuButton<String>(
            iconColor: colorScheme.secondaryFixed,
            color: colorScheme.surface,
            onSelected: (value) async {
              switch (value) {
                case 'mark_all_read':
                  await ref
                      .read(firestoreNotificationActionsProvider)
                      .markAllAsRead();
                  break;
                case 'clear_all':
                  await ref
                      .read(firestoreNotificationActionsProvider)
                      .deleteAllNotifications();
                  break;
                case 'add_test':
                  await TestNotificationService.instance.addTestNotifications();
                  break;
                case 'clear_test':
                  await TestNotificationService.instance
                      .clearTestNotifications();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'mark_all_read',
                child: Text(AppLocalizations.of(context)!.markAllAsRead,
                    style: textTheme.bodyMedium),
              ),
              PopupMenuItem(
                value: 'clear_all',
                child: Text(AppLocalizations.of(context)!.clearAll,
                    style: textTheme.bodyMedium),
              ),
              // PopupMenuItem(
              //   value: 'add_test',
              //   child:
              //       Text('Add Test Notifications', style: textTheme.bodyMedium),
              // ),
              // PopupMenuItem(
              //   value: 'clear_test',
              //   child: Text('Clear Test Notifications',
              //       style: textTheme.bodyMedium),
              // ),
            ],
            icon: Icon(
              Icons.more_vert,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            SizedBox(height: 15.h),
            // Category filters
            SizedBox(
              height: 35.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final category = categories[index];

                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedCategory = category.category;
                      });
                      ref
                          .read(selectedFirestoreNotificationCategoryProvider
                              .notifier)
                          .state = selectedCategory;
                    },
                    child: Container(
                      margin: EdgeInsets.only(right: 15.w),
                      padding:
                          EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: selectedCategory == category.category
                            ? colorScheme.primary
                            : colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            category.title,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 14.sp,
                              color: selectedCategory == category.category
                                  ? colorScheme.onPrimary
                                  : colorScheme.tertiary,
                            ),
                          ),
                          if (unreadCount.value != null &&
                              unreadCount.value! > 0 &&
                              category.category ==
                                  FirestoreNotificationCategory.all) ...[
                            SizedBox(width: 5.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: selectedCategory == category.category
                                    ? colorScheme.onPrimary
                                    : colorScheme.primary,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                unreadCount.value.toString(),
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 10.sp,
                                  color: selectedCategory == category.category
                                      ? colorScheme.primary
                                      : colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
                itemCount: categories.length,
              ),
            ),
            SizedBox(height: 24.h),
            // Notifications list
            Expanded(
              child: notificationsStream.when(
                  data: (notifications) {
                    if (notifications.isEmpty) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          EmptyIconText(
                            icon: R.images.emptyNotificationIcon,
                            text: AppLocalizations.of(context)!.youAreAllSet,
                          ),
                        ],
                      );
                    }

                    return ListView.builder(
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final notification = notifications[index];
                        return FirestoreNotificationTile(
                            notification: notification);
                      },
                    );
                  },
                  loading: () => Center(child: CircularProgressIndicator()),
                  error: (error, stack) {
                    AppLogger.instance
                        .e('Error loading notifications', error, stack);
                    return Center(
                      child: Text(AppLocalizations.of(context)!
                          .errorLoadingNotifications),
                    );
                  }),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildFirestoreNotificationTile(
  //     FirestoreNotificationModel notification) {
  //   final textTheme = Theme.of(context).textTheme;
  //   final colorScheme = Theme.of(context).colorScheme;

  //   return Container(
  //     margin: EdgeInsets.only(bottom: 10.h),
  //     padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 18.h),
  //     decoration: BoxDecoration(
  //       color: colorScheme.surface,
  //       border: Border.all(
  //         color:
  //             notification.isRead ? colorScheme.outline : colorScheme.primary,
  //         width: notification.isRead ? 1 : 2,
  //       ),
  //       borderRadius: BorderRadius.circular(10.r),
  //     ),
  //     child: InkWell(
  //       onTap: () async {
  //         // Mark as read using Firestore service
  //         await ref
  //             .read(firestoreNotificationActionsProvider)
  //             .markAsRead(notification.id);

  //         // Navigate to appropriate screen using Firestore navigation service
  //         await FirestoreNotificationNavigationService.instance
  //             .navigateFromNotification(notification);
  //       },
  //       child: Row(
  //         children: [
  //           // Notification icon/avatar
  //           Container(
  //             width: 40.w,
  //             height: 40.h,
  //             decoration: BoxDecoration(
  //               color: colorScheme.primaryContainer,
  //               shape: BoxShape.circle,
  //             ),
  //             child: notification.senderImageUrl != null
  //                 ? ClipOval(
  //                     child: Image.network(
  //                       notification.senderImageUrl!,
  //                       fit: BoxFit.cover,
  //                       errorBuilder: (context, error, stackTrace) => Icon(
  //                         _getFirestoreNotificationIcon(notification.type),
  //                         color: colorScheme.primary,
  //                         size: 20.sp,
  //                       ),
  //                     ),
  //                   )
  //                 : Icon(
  //                     _getFirestoreNotificationIcon(notification.type),
  //                     color: colorScheme.primary,
  //                     size: 20.sp,
  //                   ),
  //           ),
  //           SizedBox(width: 15.w),
  //           // Notification content
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Row(
  //                   children: [
  //                     Expanded(
  //                       child: Text(
  //                         notification.title,
  //                         style: textTheme.bodyMedium?.copyWith(
  //                           fontSize: 14.sp,
  //                           fontWeight: notification.isRead
  //                               ? FontWeight.normal
  //                               : FontWeight.bold,
  //                         ),
  //                       ),
  //                     ),
  //                     Text(
  //                       notification.getDisplayTime(),
  //                       style: textTheme.bodySmall?.copyWith(
  //                         fontSize: 12.sp,
  //                         color: colorScheme.tertiary,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 SizedBox(height: 5.h),
  //                 Text(
  //                   notification.body,
  //                   style: textTheme.bodyMedium?.copyWith(
  //                     fontSize: 13.sp,
  //                     color: colorScheme.tertiary,
  //                   ),
  //                   maxLines: 2,
  //                   overflow: TextOverflow.ellipsis,
  //                 ),
  //                 // Show sender name if available
  //                 if (notification.senderName != null) ...[
  //                   SizedBox(height: 4.h),
  //                   Text(
  //                     'From: ${notification.senderName}',
  //                     style: textTheme.bodySmall?.copyWith(
  //                       fontSize: 11.sp,
  //                       color: colorScheme.primary,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                 ],
  //               ],
  //             ),
  //           ),
  //           // Action buttons
  //           if (!notification.isRead)
  //             Container(
  //               width: 8.w,
  //               height: 8.h,
  //               decoration: BoxDecoration(
  //                 color: colorScheme.primary,
  //                 shape: BoxShape.circle,
  //               ),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // IconData _getFirestoreNotificationIcon(FirestoreNotificationType type) {
  //   switch (type) {
  //     case FirestoreNotificationType.reward:
  //       return Icons.card_giftcard;
  //     case FirestoreNotificationType.contactRequest:
  //       return Icons.person_add;
  //     case FirestoreNotificationType.groupInvitation:
  //       return Icons.group_add;
  //     case FirestoreNotificationType.payment:
  //       return Icons.payment;
  //     case FirestoreNotificationType.withdrawal:
  //       return Icons.account_balance_wallet;
  //     case FirestoreNotificationType.systemRecommendation:
  //       return Icons.info;
  //     case FirestoreNotificationType.message:
  //       return Icons.message;
  //     case FirestoreNotificationType.call:
  //       return Icons.call;
  //     case FirestoreNotificationType.groupMessage:
  //       return Icons.group;
  //     case FirestoreNotificationType.groupCall:
  //       return Icons.video_call;
  //   }
  // }
}
