/// Utility functions for handling scheduled message times consistently
/// across different timezones and devices
library;

class ScheduledMessageTimeHelper {
  /// Convert a local DateTime to UTC for scheduling
  /// This ensures the message is scheduled in UTC on the server
  /// and will be sent at the correct time regardless of device timezone
  static DateTime toUtcForScheduling(DateTime localDateTime) {
    // The DateTime object from the picker is already in local time
    // We convert it to UTC so the server interprets it consistently
    return localDateTime.toUtc();
  }

  /// Convert UTC time from server to local time for display
  /// This ensures scheduled times are displayed correctly to the user
  static DateTime fromUtcForDisplay(DateTime utcDateTime) {
    // Convert UTC back to local timezone for display
    return utcDateTime.toLocal();
  }

  /// Validate that scheduled time is reasonable (future, not too far)
  static Map<String, dynamic> validateScheduledTime(DateTime scheduledTime) {
    final now = DateTime.now();
    final nowUtc = now.toUtc();
    final scheduledUtc = scheduledTime.toUtc();

    // Check if time is in the past
    if (scheduledUtc.isBefore(nowUtc.add(const Duration(seconds: 1)))) {
      return {
        'isValid': false,
        'error': 'Scheduled time must be in the future',
      };
    }

    // Check if time is too far in the future (7 days)
    final maxFuture = nowUtc.add(const Duration(days: 7));
    if (scheduledUtc.isAfter(maxFuture)) {
      return {
        'isValid': false,
        'error': 'Cannot schedule messages more than 7 days in advance',
      };
    }

    return {'isValid': true};
  }

  /// Get the offset between local time and UTC in seconds
  /// Useful for debugging timezone issues
  static int getTimezoneOffsetSeconds() {
    final now = DateTime.now();
    final offset = now.timeZoneOffset;
    return offset.inSeconds;
  }

  /// Get a human-readable timezone offset
  /// e.g., "UTC+05:30" or "UTC-08:00"
  static String getTimezoneOffsetString() {
    final now = DateTime.now();
    final offset = now.timeZoneOffset;
    final hours = offset.inHours;
    final minutes = offset.inMinutes % 60;

    final sign = offset.isNegative ? '-' : '+';
    return 'UTC$sign${hours.abs().toString().padLeft(2, '0')}:${minutes.abs().toString().padLeft(2, '0')}';
  }
}
