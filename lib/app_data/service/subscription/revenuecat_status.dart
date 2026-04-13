import 'dart:async';

/// Lightweight coordination for RevenueCat configuration status.
///
/// This avoids circular imports between `main.dart` and the
/// RevenueCat provider by exposing a single shared completer.
final Completer<void> _revenueCatConfiguredCompleter = Completer<void>();

/// True when RevenueCat has been configured in the app startup sequence.
bool get revenueCatConfigured => _revenueCatConfiguredCompleter.isCompleted;

/// Future that completes when RevenueCat is configured. Await this to
/// delay actions until configuration finishes.
Future<void> get revenueCatConfiguredFuture =>
    _revenueCatConfiguredCompleter.future;

/// Mark RevenueCat as configured. Safe to call multiple times.
void markRevenueCatConfigured() {
  if (!_revenueCatConfiguredCompleter.isCompleted) {
    _revenueCatConfiguredCompleter.complete();
  }
}
