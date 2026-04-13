import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../sync_initializer.dart';

class SyncMetricsOverlay extends ConsumerWidget {
  const SyncMetricsOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kDebugMode) return const SizedBox.shrink();
    final metricsAsync = ref.watch(syncMetricsProvider);
    return metricsAsync.when(
      data: (m) {
        final durationMs = m.endedAt.difference(m.startedAt).inMilliseconds;
        return Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Sync planned=${m.planned} exec=${m.executed} fail=${m.failures} size=${m.batchSize} ${durationMs}ms',
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
