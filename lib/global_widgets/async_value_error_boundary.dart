import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Error boundary widget that safely handles AsyncError and null states
/// from Riverpod providers.
///
/// Wraps provider consumers to prevent crashes when:
/// - Providers are invalidated during logout
/// - Network errors occur
/// - Data loading fails
///
/// Shows appropriate UI based on the async state.
class AsyncValueErrorBoundary extends StatelessWidget {
  final AsyncValue<dynamic> asyncValue;
  final Widget Function(BuildContext) loadingBuilder;
  final Widget Function(BuildContext, Object, StackTrace) errorBuilder;
  final Widget child;

  const AsyncValueErrorBoundary({
    super.key,
    required this.asyncValue,
    required this.child,
    Widget Function(BuildContext)? loadingBuilder,
    Widget Function(BuildContext, Object, StackTrace)? errorBuilder,
  })  : loadingBuilder = loadingBuilder ?? _defaultLoadingBuilder,
        errorBuilder = errorBuilder ?? _defaultErrorBuilder;

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      data: (_) => child,
      loading: () => loadingBuilder(context),
      error: (error, stackTrace) => errorBuilder(context, error, stackTrace),
    );
  }

  static Widget _defaultLoadingBuilder(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  static Widget _defaultErrorBuilder(
      BuildContext context, Object error, StackTrace stackTrace) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Extension helper to safely wrap widgets with error boundaries
extension AsyncValueErrorHandling on AsyncValue<dynamic> {
  Widget withErrorBoundary(
    Widget child, {
    Widget Function(BuildContext)? loadingBuilder,
    Widget Function(BuildContext, Object, StackTrace)? errorBuilder,
  }) {
    return AsyncValueErrorBoundary(
      asyncValue: this,
      loadingBuilder: loadingBuilder,
      errorBuilder: errorBuilder,
      child: child,
    );
  }
}
