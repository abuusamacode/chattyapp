# Phase 5: User Engagement Tracking Guide

This guide explains how to use the Phase 5 engagement tracking features in Chattick.

## Overview

Phase 5 adds comprehensive user engagement tracking with:
1. **Screen View Duration** - Automatic tracking via RouteObserver
2. **Feature Interactions** - Manual tracking via InteractionTracker mixin/helper
3. **Session Quality Metrics** - Automatic tracking in app lifecycle
4. **Daily Active Users (DAU)** - Automatic tracking once per day

## 1. Screen View Duration Tracking

### Automatic Tracking (Recommended)

Screen view duration is tracked **automatically** by the enhanced `AnalyticsRouteObserver` in `route_observer.dart`. No manual instrumentation needed!

**Events fired:**
- `screen_view_started` - When user enters a screen
- `screen_view_ended` - When user exits a screen (includes duration and interaction count)

**What's tracked:**
- Screen name (route name)
- Start timestamp
- End timestamp
- Duration in milliseconds
- Interaction count during screen visit
- Previous/next screen navigation

### Manual Interaction Counting (Optional)

If you want to track specific interactions on a screen:

```dart
import 'package:chattik/app_data/service/analytics/route_observer.dart';

class MyScreen extends StatefulWidget {
  @override
  _MyScreenState createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  void _handleButtonTap() {
    // Increment interaction count for this screen
    AnalyticsRouteObserver.instance.recordInteraction(context);

    // ... rest of your logic
  }
}
```

## 2. Feature Interaction Tracking

### Using InteractionTracker Mixin

Best for stateful widgets that need interaction tracking:

```dart
import 'package:chattik/app_data/service/analytics/interaction_tracker.dart';

class ChatScreen extends StatefulWidget with InteractionTracker {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  void _sendMessage() {
    // Track the interaction
    widget.trackTap('send_message_button', screenName: 'ChatScreen');

    // ... send message logic
  }

  void _attachFile() {
    widget.trackTap('attach_file_button',
      screenName: 'ChatScreen',
      featureContext: 'message_composition'
    );

    // ... attach file logic
  }
}
```

### Using InteractionTrackerHelper (Standalone)

Best for simple functions or stateless widgets:

```dart
import 'package:chattik/app_data/service/analytics/interaction_tracker.dart';

void _handleLikeButton() {
  InteractionTrackerHelper.trackTap('like_button',
    screenName: 'PostScreen',
    featureContext: 'social_feed'
  );

  // ... like logic
}

void _handleSwipeGesture(String direction) {
  InteractionTrackerHelper.trackSwipe('story_swipe',
    screenName: 'StoriesScreen',
    direction: direction, // 'left', 'right', 'up', 'down'
  );

  // ... swipe logic
}
```

### Supported Interaction Types

All tracking methods support these interaction types:
- `tap` - Single tap/click
- `long_press` - Long press gesture
- `swipe` - Swipe gesture (provide direction in interactionValue)
- `scroll` - Scroll interaction
- `double_tap` - Double tap gesture
- `pinch` - Pinch gesture (zoom)
- `rotate` - Rotation gesture
- `drag` - Drag gesture

### Example: Track Various Interactions

```dart
// Simple tap
InteractionTrackerHelper.trackTap('profile_edit_button');

// Long press with context
InteractionTrackerHelper.trackLongPress('message_bubble',
  featureContext: 'message_menu'
);

// Swipe with direction
InteractionTrackerHelper.trackSwipe('photo_gallery',
  direction: 'left'
);

// Scroll
InteractionTrackerHelper.trackScroll('chat_list');

// Double tap to like
InteractionTrackerHelper.trackDoubleTap('post_image',
  featureContext: 'social_feed'
);
```

## 3. Session Quality Metrics

Session quality is tracked **automatically** in `main.dart`'s lifecycle handler. No manual instrumentation needed!

**Metrics tracked:**
- Session duration (seconds)
- Screen views count
- Interaction count
- Unique screens visited
- Error count
- Quality score (0-100)

**Quality Score Calculation:**
- Duration contribution: 0-40 points (0-30s = 0-20, 30-300s = 20-40, >300s = 40)
- Screen views: 0-40 points (0-5 = 0-20, 5-15 = 20-40, >15 = 40)
- Interactions: 0-20 points (0-5 = 0-10, 5-20 = 10-20, >20 = 20)
- Error penalty: -5 points per error (max -20)

**When tracked:**
- Fires `session_quality` event when app goes to background
- Resets counters when app resumes

## 4. Daily Active User (DAU) Tracking

DAU tracking is **automatic** in `main.dart`. Fires once per user per day.

**Event fired:**
- `dau_ping` - Once per unique date per user

**What's tracked:**
- Date (YYYY-MM-DD format)
- First session today flag
- Platform (ios/android)

**Deduplication:**
- Uses `_lastDauPingDate` field to ensure only one ping per day
- Persisted in memory during app session
- Checks date on every app resume

## Event Schema Reference

### screen_view_started
```dart
{
  'screen_name': String,        // Route/screen name
  'entry_timestamp': int,       // Milliseconds since epoch
  'previous_screen': String?,   // Previous route name
}
```

### screen_view_ended
```dart
{
  'screen_name': String,        // Route/screen name
  'exit_timestamp': int,        // Milliseconds since epoch
  'duration_ms': int,           // Time spent on screen
  'interaction_count': int,     // Number of interactions
  'next_screen': String?,       // Next route name
}
```

### feature_interaction
```dart
{
  'feature_name': String,       // Feature identifier
  'interaction_type': String,   // tap, swipe, long_press, etc.
  'interacted_at': int,         // Milliseconds since epoch
  'screen_name': String?,       // Current screen
  'session_id': String?,        // Session identifier
  'feature_context': String?,   // Additional context
  'interaction_value': String?, // Interaction-specific value
}
```

### session_quality
```dart
{
  'session_id': String,         // Unique session ID
  'duration_seconds': int,      // Total session duration
  'screen_views_count': int,    // Number of screens visited
  'interactions_count': int,    // Total interactions
  'unique_screens_count': int,  // Unique screens visited
  'error_count': int,           // Errors during session
  'crash_occurred': bool,       // Whether session crashed
  'quality_score': double,      // Calculated quality (0-100)
  'recorded_at': int,           // When metric was recorded
}
```

### dau_ping
```dart
{
  'date': String,               // YYYY-MM-DD format
  'first_session_today': bool,  // First session of the day
  'platform': String,           // ios/android
  'pinged_at': int,             // Milliseconds since epoch
}
```

## Integration Checklist

- [x] Screen duration tracking (automatic via RouteObserver)
- [x] Feature interaction tracking (use InteractionTracker mixin or helper)
- [x] Session quality tracking (automatic in app lifecycle)
- [x] DAU tracking (automatic once per day)

## Best Practices

1. **Screen Duration**: No action needed - already tracked automatically
2. **Feature Interactions**:
   - Track only important user actions (buttons, gestures)
   - Use descriptive feature names (`send_message_button` not `button1`)
   - Include screen name and context when available
3. **Session Quality**: No action needed - tracked automatically
4. **DAU**: No action needed - tracked automatically once per day

## Testing Guide

### Test Screen Duration
1. Navigate between screens in the app
2. Check BigQuery for `screen_view_started` and `screen_view_ended` events
3. Verify duration is calculated correctly (end_timestamp - entry_timestamp)

### Test Feature Interactions
1. Add interaction tracking to a button: `InteractionTrackerHelper.trackTap('test_button')`
2. Tap the button
3. Check BigQuery for `feature_interaction` event with correct feature_name

### Test Session Quality
1. Use app for 5+ minutes, visit multiple screens, perform interactions
2. Background the app
3. Check BigQuery for `session_quality` event with:
   - Correct duration, screen_views_count, interactions_count
   - Quality score between 0-100

### Test DAU Tracking
1. Launch app (logged in)
2. Check BigQuery for `dau_ping` event with today's date
3. Background and resume app multiple times
4. Verify only ONE `dau_ping` event for today
5. Change device date to tomorrow
6. Launch app again
7. Verify NEW `dau_ping` event fires

## Troubleshooting

### Screen duration not tracked
- Ensure RouteObserver is registered in MaterialApp: `navigatorObservers: [AnalyticsRouteObserver.instance]`
- Check that routes use named routes or have proper route settings

### Feature interactions not firing
- Verify `InteractionTracker` mixin or `InteractionTrackerHelper` is imported
- Check that method is called before the actual business logic
- Look for errors in app logs

### Session quality always 0
- Ensure app is actively used (navigate screens, perform interactions)
- Verify lifecycle handler is firing (check `trackAppBackgrounded` calls)
- Check that counters are being incremented

### Multiple DAU pings per day
- Check `_lastDauPingDate` is persisting correctly
- Verify date comparison uses ISO 8601 format (YYYY-MM-DD)
- Ensure user is logged in (uses user ID for tracking)

## Migration Notes

No migration needed! All Phase 5 tracking is:
- Backward compatible with existing analytics
- Automatic for screen duration, session quality, and DAU
- Opt-in for feature interactions (add where needed)

Ready to use immediately after deployment! 🎉
