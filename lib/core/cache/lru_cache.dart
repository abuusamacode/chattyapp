import 'dart:collection';
import 'package:flutter/foundation.dart';

/// Simple LRU Cache with fixed capacity and hit/miss logging
class LruCache<K, V> {
  final int capacity;
  final LinkedHashMap<K, V> _map = LinkedHashMap<K, V>();

  int _hits = 0;
  int _misses = 0;

  LruCache({required this.capacity}) : assert(capacity > 0);

  V? get(K key) {
    if (_map.containsKey(key)) {
      final value = _map.remove(key);
      if (value != null) {
        _map[key] = value; // move to end (most-recent)
      }
      _hits++;
      _logStatsIfNeeded();
      return value;
    }
    _misses++;
    _logStatsIfNeeded();
    return null;
  }

  void set(K key, V value) {
    if (_map.containsKey(key)) {
      _map.remove(key);
    } else if (_map.length >= capacity) {
      _map.remove(_map.keys.first);
      if (kDebugMode) {
        debugPrint('[LRU] evict key=${_map.keys.first}');
      }
    }
    _map[key] = value;
  }

  void clear() {
    _map.clear();
    _hits = 0;
    _misses = 0;
  }

  void _logStatsIfNeeded() {
    // Log occasionally to reduce noise
    final total = _hits + _misses;
    if (kDebugMode && total % 200 == 0) {
      final ratio = total == 0 ? 0.0 : (_hits / total) * 100;
      debugPrint(
          '[LRU] hits=$_hits misses=$_misses ratio=${ratio.toStringAsFixed(1)}%');
    }
  }
}
