import 'package:flutter/material.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';

/// A RouteObserver that logs screen_view events and tracks screen duration
/// whenever a PageRoute is pushed, popped, or replaced.
class AnalyticsRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  // Track screen entry times and interaction counts
  final Map<Route<dynamic>, _ScreenState> _screenStates = {};

  void _sendScreenView(Route<dynamic>? route) {
    try {
      if (route is PageRoute) {
        final screenName = route.settings.name ?? route.runtimeType.toString();
        AnalyticsIntegrationHelper.trackScreenView(
          screenName,
          screenClass: route.runtimeType.toString(),
        );
      }
    } catch (e, st) {
      AppLogger.instance
          .w('AnalyticsRouteObserver failed to send screen view', {
        'error': e.toString(),
        'stack': st.toString(),
      });
    }
  }

  void _trackScreenStart(Route<dynamic>? route, Route<dynamic>? previousRoute) {
    try {
      if (route is PageRoute) {
        final screenName = route.settings.name ?? route.runtimeType.toString();
        final previousScreenName = previousRoute is PageRoute
            ? (previousRoute.settings.name ??
                previousRoute.runtimeType.toString())
            : null;

        // Track screen view started
        AnalyticsIntegrationHelper.trackScreenViewStarted(
          screenName: screenName,
          screenClass: route.runtimeType.toString(),
          previousScreen: previousScreenName,
        );

        // Store screen state for duration tracking
        _screenStates[route] = _ScreenState(
          screenName: screenName,
          startTime: DateTime.now(),
        );
      }
    } catch (e, st) {
      AppLogger.instance.w('Failed to track screen start', {
        'error': e.toString(),
        'stack': st.toString(),
      });
    }
  }

  void _trackScreenEnd(Route<dynamic>? route, Route<dynamic>? nextRoute) {
    try {
      if (route is PageRoute && _screenStates.containsKey(route)) {
        final state = _screenStates[route]!;
        final endTime = DateTime.now();
        final duration = endTime.difference(state.startTime).inSeconds;
        final nextScreenName = nextRoute is PageRoute
            ? (nextRoute.settings.name ?? nextRoute.runtimeType.toString())
            : null;

        // Track screen view ended with duration
        AnalyticsIntegrationHelper.trackScreenViewEnded(
          screenName: state.screenName,
          durationSeconds: duration,
          screenClass: route.runtimeType.toString(),
          nextScreen: nextScreenName,
          interactionCount: state.interactionCount,
        );

        // Clean up state
        _screenStates.remove(route);
      }
    } catch (e, st) {
      AppLogger.instance.w('Failed to track screen end', {
        'error': e.toString(),
        'stack': st.toString(),
      });
    }
  }

  /// Increment interaction count for a screen (called by UI widgets)
  void recordInteraction(Route<dynamic> route) {
    if (_screenStates.containsKey(route)) {
      _screenStates[route]!.interactionCount++;
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _sendScreenView(route);
    _trackScreenStart(route, previousRoute);
    if (previousRoute != null) {
      _trackScreenEnd(previousRoute, route);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _sendScreenView(newRoute);
    if (oldRoute != null) {
      _trackScreenEnd(oldRoute, newRoute);
    }
    _trackScreenStart(newRoute, oldRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _trackScreenEnd(route, previousRoute);
    _sendScreenView(previousRoute);
  }
}

/// Internal state for tracking screen metrics
class _ScreenState {
  final String screenName;
  final DateTime startTime;
  int interactionCount = 0;

  _ScreenState({
    required this.screenName,
    required this.startTime,
  });
}
