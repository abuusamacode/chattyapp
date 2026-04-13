import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/network_status_provider.dart';

enum DeferredTaskState {
  pending,
  running,
  deferredOffline,
  success,
  failed,
  timedOut
}

class DeferredInitTask {
  final String id;
  final String description;
  final Future<void> Function() run;
  final Duration timeout;
  DeferredTaskState state;
  Object? error;
  StackTrace? stackTrace;
  DateTime? startedAt;
  DateTime? finishedAt;

  DeferredInitTask({
    required this.id,
    required this.description,
    required this.run,
    required this.timeout,
    this.state = DeferredTaskState.pending,
  });

  bool get isTerminal => switch (state) {
        DeferredTaskState.success ||
        DeferredTaskState.failed ||
        DeferredTaskState.timedOut =>
          true,
        _ => false,
      };
}

/// Singleton queue
class DeferredInitQueue extends ChangeNotifier {
  DeferredInitQueue._internal();
  static final DeferredInitQueue instance = DeferredInitQueue._internal();

  final Map<String, DeferredInitTask> _tasks = {};
  bool? _lastKnownOnline; // null = unknown yet
  bool _isRunningBatch = false;

  List<DeferredInitTask> get tasks => _tasks.values.toList(growable: false);

  void updateOnlineStatus(bool online) {
    _lastKnownOnline = online;
    if (online) {
      runDeferred();
    }
  }

  void addOrUpdateTask({
    required String id,
    required String description,
    required Future<void> Function() run,
    Duration timeout = const Duration(seconds: 5),
    bool runIfOnline = true,
  }) {
    final existing = _tasks[id];
    if (existing != null && existing.isTerminal) {
      // Idempotent: do not re-run successful/completed task
      if (kDebugMode) {
        debugPrint(
            '[DeferredInit] Task "$id" already completed (${existing.state}), skipping re-register.');
      }
      return;
    }
    final task = DeferredInitTask(
      id: id,
      description: description,
      run: run,
      timeout: timeout,
      state: DeferredTaskState.pending,
    );
    _tasks[id] = task;
    if (_lastKnownOnline == true && runIfOnline) {
      _attemptRun(task);
    } else {
      task.state = DeferredTaskState.deferredOffline;
      notifyListeners();
    }
  }

  Future<void> runDeferred() async {
    if (_isRunningBatch) return;
    _isRunningBatch = true;
    try {
      for (final task in _tasks.values) {
        if (task.state == DeferredTaskState.pending ||
            task.state == DeferredTaskState.deferredOffline) {
          if (_lastKnownOnline == true) {
            await _attemptRun(task);
          } else {
            task.state = DeferredTaskState.deferredOffline;
          }
        }
      }
    } finally {
      _isRunningBatch = false;
    }
  }

  Future<void> _attemptRun(DeferredInitTask task) async {
    if (task.isTerminal || task.state == DeferredTaskState.running) return;
    task.state = DeferredTaskState.running;
    task.startedAt = DateTime.now();
    notifyListeners();
    try {
      await task.run().timeout(task.timeout, onTimeout: () {
        throw _DeferredTimeoutException(
            'Task ${task.id} timed out after ${task.timeout.inSeconds}s');
      });
      task.state = DeferredTaskState.success;
    } catch (e, st) {
      if (e is _DeferredTimeoutException) {
        task.state = DeferredTaskState.timedOut;
      } else {
        // If we lost connectivity mid-run mark deferred if offline known false, else failed
        if (_lastKnownOnline == false) {
          task.state = DeferredTaskState.deferredOffline;
        } else {
          task.state = DeferredTaskState.failed;
        }
      }
      task.error = e;
      task.stackTrace = st;
      if (kDebugMode) {
        debugPrint('[DeferredInit] Task ${task.id} error: $e');
      }
    } finally {
      task.finishedAt = DateTime.now();
      notifyListeners();
    }
  }
}

class _DeferredTimeoutException implements Exception {
  final String message;
  _DeferredTimeoutException(this.message);
  @override
  String toString() => message;
}

/// Riverpod provider tying the queue to network status changes
final deferredInitQueueProvider = Provider<DeferredInitQueue>((ref) {
  final queue = DeferredInitQueue.instance;
  ref.listen<NetworkStatus>(NetworkStatusProvider, (prev, next) {
    queue.updateOnlineStatus(next.hasInternet);
  });
  return queue;
});
