import 'package:flutter/foundation.dart';

/// Lightweight perf timer for development logging only
class PerfTimer {
  final String label;
  late final DateTime _start;

  PerfTimer(this.label) {
    _start = DateTime.now();
  }

  void end({String extra = ''}) {
    final ms = DateTime.now().difference(_start).inMilliseconds;
    if (kDebugMode) {
      debugPrint(
          '[PERF] $label took ${ms}ms${extra.isNotEmpty ? ' ($extra)' : ''}');
    }
  }
}
