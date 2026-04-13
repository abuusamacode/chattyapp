import 'package:flutter/material.dart';
import 'package:chattik/core/logging/app_logger.dart';

/// Enum mapping route names/types to protected screen contexts
enum ProtectedScreenType {
  chatRoom,
  conversationLogs,
  callLogs,
  other;

  /// Detect protected screen type from route name or widget type
  static ProtectedScreenType detect(Route<dynamic>? route) {
    if (route == null) return ProtectedScreenType.other;

    final routeName = route.settings.name ?? '';
    final runtimeType = route.runtimeType.toString();

    // Map route names and widget types to protected screens
    if (routeName.contains('chat') && routeName.contains('ChatScreen')) {
      return ProtectedScreenType.chatRoom;
    }
    if (routeName.contains('conversation') ||
        runtimeType.contains('ConversationScreen')) {
      return ProtectedScreenType.conversationLogs;
    }
    if (routeName.contains('call') || runtimeType.contains('CallsScreen')) {
      return ProtectedScreenType.callLogs;
    }

    return ProtectedScreenType.other;
  }

  /// Check if this screen type requires screenshot protection
  bool get isProtected {
    return this != ProtectedScreenType.other;
  }
}

/// A RouteObserver that automatically manages screenshot protection state
/// when navigating to/from protected screens (ChatScreen, ConversationLogs, CallLogs).
///
/// Requires a callback to update the Riverpod provider state.
class ScreenshotProtectionRouteObserver
    extends RouteObserver<PageRoute<dynamic>> {
  final Function(ProtectedScreenType, Route<dynamic>)? onScreenEntered;
  final Function(ProtectedScreenType)? onScreenExited;
  final AppLogger logger = AppLogger.instance;

  ProtectedScreenType _currentScreenType = ProtectedScreenType.other;

  ScreenshotProtectionRouteObserver({
    this.onScreenEntered,
    this.onScreenExited,
  });

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _handleScreenTransition(route, previousRoute, 'push');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _handleScreenTransition(newRoute, oldRoute, 'replace');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _handleScreenTransition(previousRoute, route, 'pop');
  }

  /// Handle transitions between screens and update protection state
  void _handleScreenTransition(
    Route<dynamic>? newRoute,
    Route<dynamic>? previousRoute,
    String action,
  ) {
    try {
      final newScreenType = ProtectedScreenType.detect(newRoute);
      final previousScreenType = ProtectedScreenType.detect(previousRoute);

      logger.d(
        '📱 ScreenProtection navigation: $action '
        '(${previousScreenType.name} → ${newScreenType.name})',
      );

      // Exiting a protected screen
      if (previousScreenType.isProtected && !newScreenType.isProtected) {
        logger.i(
          '🔓 Exiting protected screen: ${previousScreenType.name}',
        );
        onScreenExited?.call(previousScreenType);
        _currentScreenType = ProtectedScreenType.other;
      }

      // Entering a protected screen
      if (newScreenType.isProtected && !previousScreenType.isProtected) {
        logger.i(
          '🔒 Entering protected screen: ${newScreenType.name}',
        );
        onScreenEntered?.call(newScreenType, newRoute!);
        _currentScreenType = newScreenType;
      }

      // Transitioning between two protected screens
      if (newScreenType.isProtected && previousScreenType.isProtected) {
        if (newScreenType != previousScreenType) {
          logger.i(
            '🔄 Protected screen transition: ${previousScreenType.name} → ${newScreenType.name}',
          );
          // Exit old screen, enter new one
          onScreenExited?.call(previousScreenType);
          onScreenEntered?.call(newScreenType, newRoute!);
          _currentScreenType = newScreenType;
        }
      }
    } catch (e, st) {
      logger.e(
        '❌ Error in ScreenshotProtectionRouteObserver',
        e,
        st,
      );
    }
  }

  /// Get the current protected screen type
  ProtectedScreenType getCurrentScreenType() => _currentScreenType;

  /// Check if currently on a protected screen
  bool isOnProtectedScreen() => _currentScreenType.isProtected;
}
