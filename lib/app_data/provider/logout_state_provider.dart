import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks whether a logout is in progress.
/// User-scoped providers should check this gate to avoid returning
/// data when the user is logging out.
///
/// This prevents null errors by allowing providers to gracefully
/// transition to an error state during logout, before navigation occurs.
final isLoggingOutProvider = StateProvider<bool>((ref) {
  return false;
});

/// Called when logout begins. This signals all user-scoped providers
/// that they should no longer be accessed or should return null/error.
void setLogoutInProgress(WidgetRef ref) {
  ref.read(isLoggingOutProvider.notifier).state = true;
}

/// Called after navigation completes to reset the logout state.
/// This allows new user data to flow freely after login.
void resetLogoutState(WidgetRef ref) {
  ref.read(isLoggingOutProvider.notifier).state = false;
}
