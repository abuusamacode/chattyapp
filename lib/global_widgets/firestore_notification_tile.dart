import 'package:chattik/core/cache/custom_cache_manager.dart';
import 'package:chattik/l10n/app_localizations.dart' show AppLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../app_data/model/firestore_notification_model.dart';
import '../app_data/provider/firestore_notification_provider.dart';
import '../app_data/service/notification_navigation_service.dart';

class FirestoreNotificationTile extends ConsumerWidget {
  final FirestoreNotificationModel notification;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showDivider;

  const FirestoreNotificationTile({
    super.key,
    required this.notification,
    this.onTap,
    this.onLongPress,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return InkWell(
      onTap: () {
        // Mark as read first
        ref
            .read(firestoreNotificationActionsProvider)
            .markAsRead(notification.id);

        // Navigate based on notification
        if (onTap != null) {
          onTap!();
        } else {
          NotificationNavigationService.instance.navigateFromNotification(
            context,
            notification,
          );
        }
      },
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: notification.isRead
              ? Colors.transparent
              : colorScheme.primary.withOpacity(0.05),
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: colorScheme.outline.withOpacity(0.2),
                    width: 0.5,
                  ),
                )
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: NotificationNavigationService.instance
                    .getNotificationColor(notification.type)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                NotificationNavigationService.instance
                    .getNotificationIcon(notification.type),
                color: NotificationNavigationService.instance
                    .getNotificationColor(notification.type),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // Notification content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and time
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: notification.isRead
                                ? FontWeight.normal
                                : FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        notification.getDisplayTime(),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.primaryContainer
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Body text
                  Text(
                    notification.body,
                    style: textTheme.bodySmall
                        ?.copyWith(color: colorScheme.secondaryFixed),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Sender info (if available)
                  if (notification.senderName != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (notification.senderImageUrl != null &&
                            notification.senderImageUrl!.trim().isNotEmpty &&
                            (notification.senderImageUrl!
                                    .startsWith('http://') ||
                                notification.senderImageUrl!
                                    .startsWith('https://'))) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              cacheManager: CustomCacheManager.instance,
                              imageUrl: notification.senderImageUrl!,
                              width: 16,
                              height: 16,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                width: 16,
                                height: 16,
                                color: colorScheme.outline.withOpacity(0.2),
                              ),
                              errorWidget: (context, url, error) => Container(
                                width: 16,
                                height: 16,
                                color: colorScheme.outline.withOpacity(0.2),
                                child: Icon(
                                  Icons.person,
                                  size: 10,
                                  color: colorScheme.outline,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          notification.senderName!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.secondaryFixed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Unread indicator
            if (!notification.isRead) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Notification list widget with pull-to-refresh and pagination
class FirestoreNotificationList extends ConsumerStatefulWidget {
  final FirestoreNotificationCategory? category;
  final int pageSize;
  final bool showEmptyState;
  final Widget? emptyStateWidget;

  const FirestoreNotificationList({
    super.key,
    this.category,
    this.pageSize = 20,
    this.showEmptyState = true,
    this.emptyStateWidget,
  });

  @override
  ConsumerState<FirestoreNotificationList> createState() =>
      _FirestoreNotificationListState();
}

class _FirestoreNotificationListState
    extends ConsumerState<FirestoreNotificationList> {
  final ScrollController _scrollController = ScrollController();
  List<FirestoreNotificationModel> _notifications = [];
  bool _isLoading = false;
  bool _hasMore = true;
  DocumentSnapshot? _lastDocument;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadNotifications();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreNotifications();
    }
  }

  void _loadNotifications() {
    setState(() {
      _isLoading = true;
    });

    final stream =
        ref.read(firestoreNotificationServiceProvider).getNotificationsStream(
              category: widget.category,
              limit: widget.pageSize,
            );

    stream.listen((notifications) {
      setState(() {
        _notifications = notifications;
        _isLoading = false;
        _hasMore = notifications.length >= widget.pageSize;
        if (notifications.isNotEmpty) {
          // Get the last document for pagination
          // This would need to be implemented in the service
        }
      });
    });
  }

  void _loadMoreNotifications() {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    // Load more notifications
    // This would need to be implemented with pagination
  }

  Future<void> _refreshNotifications() async {
    _lastDocument = null;
    _hasMore = true;
    _loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(
      widget.category != null
          ? firestoreNotificationsByCategoryProvider(widget.category!)
          : firestoreNotificationsStreamProvider,
    );

    return RefreshIndicator(
      onRefresh: _refreshNotifications,
      child: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty && widget.showEmptyState) {
            return widget.emptyStateWidget ?? _buildEmptyState();
          }

          return ListView.builder(
            controller: _scrollController,
            itemCount: notifications.length + (_hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == notifications.length) {
                return _buildLoadingIndicator();
              }

              final notification = notifications[index];
              return FirestoreNotificationTile(
                notification: notification,
                showDivider: index < notifications.length - 1,
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.errorLoadingNotifications,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.pleaseTryAgainLater,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noNotificationsYet,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.youWillSeeNotificationsHereWhenYouReceiveThem,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
