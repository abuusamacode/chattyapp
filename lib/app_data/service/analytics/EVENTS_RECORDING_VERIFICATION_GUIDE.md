# Analytics Events Recording Verification Guide

**Quick Reference for Verifying Event Recording Success**

---

## Part 1: Automated Verification Tests

### Test Suite Location
`test/app_data/service/analytics/`

### Run All Analytics Tests
```bash
# Run all analytics verification tests
flutter test test/app_data/service/analytics/

# Run specific test file
flutter test test/app_data/service/analytics/event_schema_registry_test.dart

# Run with verbose output
flutter test test/app_data/service/analytics/ -v

# Run specific test group
flutter test test/app_data/service/analytics/ -k "Auth Domain"
```

### Test Coverage Areas

| Test Area | Status | Coverage |
|-----------|--------|----------|
| Schema Validation | ✅ | Parameter types, required fields, allowed values |
| Event Registration | ✅ | All 79+ events in registry |
| Parameter Validation | ✅ | Type checking, enum validation |
| Backward Compatibility | ✅ | Optional parameter handling |

---

## Part 2: Runtime Verification

### Enable Debug Logging

#### 1. AnalyticsService Debug Logging
The `AnalyticsService` already logs event recording in debug mode:

```dart
// In analytics_service.dart - logEvent() method
if (kDebugMode) {
  AppLogger.instance.d(
      'Event logged: $eventName with ${sanitizedParams?.length ?? 0} parameters');
}
```

**Check for:** Messages like `Event logged: login_success with 5 parameters`

#### 2. Enable Firebase Analytics Debug Mode

**iOS:**
```bash
# Launch with debug flag
flutter run -d <device_id> -- -com.firebase.analytics.DebugEnabled
```

**Android:**
```bash
# Run on connected Android device
adb shell setprop debug.firebase.analytics.app com.astuteTech.chattick
```

**macOS:**
```bash
# Check logs for Firebase Analytics events
log stream --predicate 'process == "FIRAnalytics"'
```

### 3. Monitor AppLogger Output

Add a filter to see only analytics logs:

```dart
// In main.dart, you can filter logs:
// Search for "Event logged:" in your IDE's debug console
```

---

## Part 3: Firebase Analytics Dashboard Verification

### Access Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your Chattick project
3. Navigate to **Analytics** → **Events**

### Verification Checklist

- [ ] Events appear in the **Events** tab within 24 hours
- [ ] Event parameters are visible in event details
- [ ] No validation errors in Firebase logs
- [ ] Timestamps are accurate
- [ ] User count matches expected activity

### Check Specific Events

```
Events → Search for event name (e.g., "login_success")
         ↓
Select event → View parameters → Verify all parameters present
```

### Monitor Validation Warnings

Firebase Analytics shows validation warnings for:
- Missing required parameters
- Invalid data types
- Events exceeding size limits

**Location:** Analytics → Event validation

---

## Part 4: Programmatic Verification at Runtime

### Add Verification Logging

Create a verification helper:

```dart
import 'package:chattik/app_data/service/analytics/event_schema_registry.dart';
import 'package:chattik/app_data/service/analytics/analytics_service.dart';

class AnalyticsVerification {
  static Future<void> verifyEventRecording(String eventName, Map<String, Object?> parameters) async {
    final registry = EventSchemaRegistry.instance;
    final validation = registry.validateEvent(eventName, parameters);

    if (!validation.isValid) {
      print('❌ Event Validation FAILED for $eventName');
      for (final error in validation.errors) {
        print('   - $error');
      }
    } else {
      print('✅ Event Validation PASSED for $eventName');
    }

    // Log the event
    await AnalyticsService.instance.logEvent(
      eventName,
      parameters: parameters,
    );
  }
}
```

### Test in Dart Code

```dart
// In a widget or function
await AnalyticsVerification.verifyEventRecording('login_success', {
  'user_id': 'test_user_123',
  'method': 'email',
  'user_type': 'free',
  'logged_in_at': DateTime.now().millisecondsSinceEpoch,
});
```

---

## Part 5: Check for Recording Errors

### Common Issues & Solutions

| Issue | Symptoms | Solution |
|-------|----------|----------|
| Events not appearing | No events in Firebase after 24h | Check `enableAnalytics` flag, verify Firebase initialization |
| Validation failures | AppLogger warnings | Review parameter types against schema |
| PII detected | Parameters stripped from logs | Check for email, phone in parameter names |
| Invalid values | Events rejected | Verify enum values match `allowedValues` |
| Missing parameters | Validation warnings | Ensure all required params included |

### Debug Commands

```bash
# Check if Firebase is initialized
flutter logs | grep -i "firebase.*initialized"

# Check for analytics warnings
flutter logs | grep -i "analytics.*warn"

# Check for validation errors
flutter logs | grep -i "validation.*fail"

# Check for PII warnings
flutter logs | grep -i "PII"
```

---

## Part 6: Verification Checklist by Domain

### ✅ Complete (All Events Recording)

- [x] **Messaging** - 5/5 events
- [x] **Tutorial** - 4/4 events
- [x] **Support** - 2/2 events
- [x] **Contest** - 5/5 events
- [x] **Referral** - 2/2 events
- [x] **Points** - 3/3 events
- [x] **Session** - 2/2 events
- [x] **App Lifecycle** - 3/3 events
- [x] **Engagement** - 5/5 events
- [x] **Group** - 4/4 events

### ⚠️ Partial (Some Events Missing)

- [ ] **Auth** - 4/10 events (*See ACTION ITEM #4*)
- [ ] **Payment** - 4/7 events (*Schema mismatch - See ACTION ITEM #1*)
- [ ] **Subscription** - 5/7 events (*See ACTION ITEM #2*)
- [ ] **Call** - 2/5 events (*Schema mismatch - See ACTION ITEM #3*)
- [ ] **Notification** - 2/4 events (Server-side events)
- [ ] **Finance** - 2/4 events (*See ACTION ITEM #8*)

### ❌ Not Implemented

- [ ] **Bug** - 0/2 events (*See ACTION ITEM #5*)
- [ ] **Feature Suggestion** - 0/2 events (*See ACTION ITEM #6*)
- [ ] **Gifts** - 0/2 events (*See ACTION ITEM #7*)

---

## Part 7: Performance Impact Monitoring

### Check Event Recording Performance

```dart
// Measure event logging time
final stopwatch = Stopwatch()..start();

await AnalyticsService.instance.logEvent('test_event', parameters: {
  'test': 'value',
});

stopwatch.stop();
print('Event logging took ${stopwatch.elapsedMilliseconds}ms');
```

**Expected Performance:**
- Single event logging: < 50ms
- Batch events: < 100ms total
- Should not block UI thread (runs async)

### Monitor Network Usage

Events are queued and batched by Firebase Analytics:
- Typical batch sent: Every 5 minutes or every 100 events
- Data size: ~1-2 KB per event
- Network impact: Minimal (batched, compressed)

---

## Part 8: Event Recording Success Metrics

### Key Metrics to Track

1. **Event Delivery Rate**
   - Track: Events sent / Events logged
   - Target: > 95%

2. **Validation Success Rate**
   - Track: Valid events / Total events
   - Target: > 99%

3. **Parameter Accuracy**
   - Track: Complete parameters / Total events
   - Target: 100%

4. **Recording Latency**
   - Track: Time from log() call to Firebase
   - Target: < 1 second for user-facing events

### Create Verification Report

```bash
# Generate event coverage report
grep -r "logEvent(" lib/app_data/service/analytics/instrumenters/*.dart \
  | wc -l
# Shows: Total number of event calls

# Check for unregistered events
grep -r "logEvent('.*'" lib/app_data/service/analytics/instrumenters/*.dart \
  | sed "s/.*logEvent('\([^']*\).*/\1/" \
  | sort -u
# Compare against EventSchemaRegistry._eventDefinitions
```

---

## Part 9: Continuous Monitoring Setup

### Add Health Check Function

```dart
Future<Map<String, dynamic>> getAnalyticsHealth() async {
  final registry = EventSchemaRegistry.instance;

  return {
    'initialized': AnalyticsService.instance._isInitialized,
    'analyticsEnabled': AnalyticsService.instance._analyticsEnabled,
    'providersCount': AnalyticsService.instance._providers.length,
    'eventsRegistered': registry._eventDefinitions.length,
    'timestamp': DateTime.now().toIso8601String(),
  };
}
```

### Call Periodically

```dart
// In app startup or settings
if (kDebugMode) {
  final health = await getAnalyticsHealth();
  AppLogger.instance.d('Analytics Health: $health');
}
```

---

## Part 10: Quick Verification Workflow

### For Development

```bash
# 1. Run all tests
flutter test test/app_data/service/analytics/

# 2. Start app in debug mode
flutter run

# 3. Monitor logs for "Event logged:" messages
# Look in Debug Console → search for "Event logged:"

# 4. Trigger test events
# - Login/Logout
# - Make a call
# - Send a message
# - Navigate screens

# 5. Check Firebase within 24 hours
# Console → Project → Analytics → Events
```

### For Production

```bash
# 1. Enable Firebase Analytics debug
# (Contact DevOps for production settings)

# 2. Monitor Firebase Analytics Dashboard
# - Check event volume daily
# - Look for validation errors
# - Review parameter values

# 3. Set up alerts for:
# - Event volume drops > 50%
# - Validation error rate > 1%
# - New unregistered events

# 4. Weekly review of:
# - Event coverage percentage
# - Most/least used events
# - Parameter completeness
```

---

## Summary

**Quick Status:** ~75% of events are successfully recording

**To Verify All Events Are Recording:**

1. ✅ Run unit tests: `flutter test test/app_data/service/analytics/`
2. ✅ Enable debug logging and check AppLogger output
3. ✅ Access Firebase Console → Analytics → Events after 24 hours
4. ✅ Verify no validation errors in Firebase
5. ✅ Check specific domains from verification matrix above

**Next Action:** Address the ACTION ITEMS in priority order for complete coverage.
