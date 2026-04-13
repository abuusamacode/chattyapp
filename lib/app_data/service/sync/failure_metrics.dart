import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TaskFailureMetrics {
  final String taskKey;
  final int failureCount;
  final DateTime? lastFailureAt;

  TaskFailureMetrics(
      {required this.taskKey, required this.failureCount, this.lastFailureAt});

  Duration backoffDuration(
      {Duration base = const Duration(minutes: 15),
      Duration max = const Duration(hours: 6)}) {
    final factor = failureCount.clamp(0, 10);
    final ms = base.inMilliseconds * (1 << factor);
    final dur = Duration(milliseconds: ms);
    if (dur > max) return max;
    return dur;
  }
}

class TaskFailureMetricsProvider {
  static const _prefix = 'task_failures_';

  static Future<TaskFailureMetrics> get(String taskKey) async {
    final prefs = await SharedPreferences.getInstance();
    final count = prefs.getInt('$_prefix${taskKey}_count') ?? 0;
    final lastMs = prefs.getInt('$_prefix${taskKey}_lastMs');
    return TaskFailureMetrics(
      taskKey: taskKey,
      failureCount: count,
      lastFailureAt:
          lastMs != null ? DateTime.fromMillisecondsSinceEpoch(lastMs) : null,
    );
  }

  static Future<void> increment(String taskKey) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt('$_prefix${taskKey}_count') ?? 0;
    await prefs.setInt('$_prefix${taskKey}_count', current + 1);
    await prefs.setInt(
        '$_prefix${taskKey}_lastMs', DateTime.now().millisecondsSinceEpoch);
    if (kDebugMode) debugPrint('[FailureMetrics] $taskKey -> ${current + 1}');
  }

  static Future<void> reset(String taskKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix${taskKey}_count');
    await prefs.remove('$_prefix${taskKey}_lastMs');
  }
}

final performanceMetricsSnapshotProvider =
    StreamProvider<PerformanceMetricsSnapshot>((ref) async* {
  // Combine sync metrics (batches) with failure metrics snapshot on demand
  // Lightweight: poll failures occasionally when sync emits
  await for (final m in SyncMetricsStreamBridge.stream) {
    final sync = m;
    final failureSync = await TaskFailureMetricsProvider.get('periodic_sync');
    final failureMedia =
        await TaskFailureMetricsProvider.get('media_upload_retry');
    yield PerformanceMetricsSnapshot(
      sync: sync,
      failureSync: failureSync,
      failureMedia: failureMedia,
    );
  }
});

class PerformanceMetricsSnapshot {
  final dynamic sync; // SyncMetrics
  final TaskFailureMetrics failureSync;
  final TaskFailureMetrics failureMedia;
  PerformanceMetricsSnapshot(
      {required this.sync,
      required this.failureSync,
      required this.failureMedia});
}

/// Bridge to expose SyncService metrics in a way we can await inside providers.
class SyncMetricsStreamBridge {
  static final _controller = StreamController.broadcast();
  static Stream get stream => _controller.stream;
  static void add(dynamic metrics) => _controller.add(metrics);
}
