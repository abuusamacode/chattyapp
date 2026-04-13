// ignore_for_file: unused_element

import 'package:flutter/widgets.dart';
import 'analytics_integration_helper.dart';

/// Mixin to easily track feature interactions from widgets
///
/// Usage:
/// ```dart
/// class MyWidget extends StatefulWidget with InteractionTracker {
///   void _handleButtonTap() {
///     trackInteraction('send_message_button', 'tap');
///     // ... rest of logic
///   }
/// }
/// ```
mixin InteractionTracker {
  /// Track a user interaction with a feature
  ///
  /// [featureName] should be a descriptive name like 'send_message_button', 'profile_edit', etc.
  /// [interactionType] should be one of: tap, long_press, swipe, scroll, double_tap, pinch, rotate, drag
  /// [screenName] optional screen name (auto-filled if using RouteObserver)
  /// [sessionId] optional session identifier
  /// [featureContext] optional context for the feature
  /// [interactionValue] optional value of the interaction
  void trackInteraction(
    String featureName,
    String interactionType, {
    String? screenName,
    String? sessionId,
    String? featureContext,
    String? interactionValue,
  }) {
    try {
      AnalyticsIntegrationHelper.trackFeatureInteraction(
        featureName: featureName,
        interactionType: interactionType,
        screenName: screenName,
        sessionId: sessionId,
        featureContext: featureContext,
        interactionValue: interactionValue,
      );
    } catch (e) {
      // Fail silently - analytics should not break functionality
    }
  }

  /// Track a tap interaction
  void trackTap(String featureName,
      {String? screenName, String? featureContext}) {
    trackInteraction(featureName, 'tap',
        screenName: screenName, featureContext: featureContext);
  }

  /// Track a long press interaction
  void trackLongPress(String featureName,
      {String? screenName, String? featureContext}) {
    trackInteraction(featureName, 'long_press',
        screenName: screenName, featureContext: featureContext);
  }

  /// Track a swipe interaction
  void trackSwipe(String featureName, {String? screenName, String? direction}) {
    trackInteraction(
      featureName,
      'swipe',
      screenName: screenName,
      interactionValue: direction,
    );
  }

  /// Track a scroll interaction
  void trackScroll(String featureName, {String? screenName}) {
    trackInteraction(featureName, 'scroll', screenName: screenName);
  }
}

/// Extension on StatefulWidget to provide interaction tracking
extension InteractionTrackingWidget on StatefulWidget {
  /// Helper to track button taps
  void Function()? wrapTapHandler(
    String featureName,
    void Function()? onTap, {
    String? screenName,
    String? featureContext,
  }) {
    if (onTap == null) return null;
    return () {
      try {
        AnalyticsIntegrationHelper.trackFeatureInteraction(
          featureName: featureName,
          interactionType: 'tap',
          screenName: screenName,
          featureContext: featureContext,
        );
      } catch (_) {}
      onTap();
    };
  }
}

/// Standalone helper functions for tracking interactions without mixins
class InteractionTrackerHelper {
  /// Track a feature interaction
  static void track(
    String featureName,
    String interactionType, {
    String? screenName,
    String? sessionId,
    String? featureContext,
    String? interactionValue,
  }) {
    try {
      AnalyticsIntegrationHelper.trackFeatureInteraction(
        featureName: featureName,
        interactionType: interactionType,
        screenName: screenName,
        sessionId: sessionId,
        featureContext: featureContext,
        interactionValue: interactionValue,
      );
    } catch (_) {
      // Fail silently
    }
  }

  /// Track a tap
  static void trackTap(String featureName,
      {String? screenName, String? featureContext}) {
    track(featureName, 'tap',
        screenName: screenName, featureContext: featureContext);
  }

  /// Track a long press
  static void trackLongPress(String featureName,
      {String? screenName, String? featureContext}) {
    track(featureName, 'long_press',
        screenName: screenName, featureContext: featureContext);
  }

  /// Track a swipe
  static void trackSwipe(
    String featureName, {
    String? screenName,
    String? direction,
  }) {
    track(
      featureName,
      'swipe',
      screenName: screenName,
      interactionValue: direction,
    );
  }

  /// Track a scroll
  static void trackScroll(String featureName, {String? screenName}) {
    track(featureName, 'scroll', screenName: screenName);
  }

  /// Track a double tap
  static void trackDoubleTap(String featureName,
      {String? screenName, String? featureContext}) {
    track(featureName, 'double_tap',
        screenName: screenName, featureContext: featureContext);
  }
}
