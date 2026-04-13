import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// High-level normalized connection type for app logic.
enum NetworkConnectionType { none, wifi, mobile, ethernet, vpn, other }

/// Immutable snapshot of current network state.
class NetworkStatus {
  final NetworkConnectionType connectionType; // Best-effort primary type
  final bool hasInternet; // Result of active reachability probe
  final DateTime lastUpdated;

  const NetworkStatus({
    required this.connectionType,
    required this.hasInternet,
    required this.lastUpdated,
  });

  NetworkStatus copyWith({
    NetworkConnectionType? connectionType,
    bool? hasInternet,
    DateTime? lastUpdated,
  }) =>
      NetworkStatus(
        connectionType: connectionType ?? this.connectionType,
        hasInternet: hasInternet ?? this.hasInternet,
        lastUpdated: lastUpdated ?? this.lastUpdated,
      );

  @override
  String toString() =>
      'NetworkStatus(type=$connectionType, hasInternet=$hasInternet, at=$lastUpdated)';
}

/// Safe default used on failures: treated as offline.
NetworkStatus offlineDefault = NetworkStatus(
  connectionType: NetworkConnectionType.none,
  hasInternet: false,
  lastUpdated: DateTime.now(),
);

/// Public provider (as requested: name = NetworkStatusProvider) that emits current
/// [NetworkStatus] and updates on connectivity changes or periodic probes.
final NetworkStatusProvider =
    StateNotifierProvider<NetworkStatusNotifier, NetworkStatus>((ref) {
  return NetworkStatusNotifier();
});

class NetworkStatusNotifier extends StateNotifier<NetworkStatus> {
  // Default constructor: starts listeners/timers.
  NetworkStatusNotifier([NetworkStatus? initial])
      : _connectivity = Connectivity(),
        super(initial ?? offlineDefault) {
    _initialize();
  }

  // Private constructor: does NOT start listeners/timers. Used for preflight checks.
  NetworkStatusNotifier._noStart([NetworkStatus? initial])
      : _connectivity = Connectivity(),
        super(initial ?? offlineDefault);

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _periodicProbe; // fallback probe in case connectivity stream misses

  Future<void> _initialize() async {
    // Perform an immediate probe (do not await inside constructor synchronously)
    unawaited(_refresh(reason: 'init'));

    // Listen to connectivity changes
    _sub = _connectivity.onConnectivityChanged.listen(
      (results) {
        _refresh(resultsOverride: results, reason: 'connectivity_change');
      },
      onError: (e) {
        if (kDebugMode) {
          debugPrint('[NetworkStatus] connectivity listener error: $e');
        }
      },
    );

    // Periodic resilience probe every 30s (cheap HEAD/GET ~0 bytes) to catch captive portal / wifi w/o internet
    _periodicProbe = Timer.periodic(const Duration(seconds: 30), (_) {
      _refresh(reason: 'periodic_probe');
    });
  }

  /// Force an immediate status refresh.
  Future<void> checkNow() => _refresh(reason: 'manual');

  Future<void> _refresh({
    List<ConnectivityResult>? resultsOverride,
    required String reason,
  }) async {
    try {
      if (!mounted) return; // avoid work if already disposed
      final results =
          resultsOverride ?? await _connectivity.checkConnectivity();
      final type = _mapResultsToType(results);
      final hasInternet = await _probeInternet();
      if (!mounted) return; // guard against dispose during awaits
      state = NetworkStatus(
        connectionType: type,
        hasInternet: hasInternet,
        lastUpdated: DateTime.now(),
      );
      if (kDebugMode) {
        debugPrint('[NetworkStatus] updated ($reason): $state');
      }
    } catch (e) {
      // On failure, keep previous but mark lastUpdated
      if (!mounted) return;
      state = state.copyWith(lastUpdated: DateTime.now());
      if (kDebugMode) {
        debugPrint('[NetworkStatus] refresh failed ($reason): $e');
      }
    }
  }

  NetworkConnectionType _mapResultsToType(List<ConnectivityResult> results) {
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      return NetworkConnectionType.none;
    }
    if (results.contains(ConnectivityResult.wifi)) {
      return NetworkConnectionType.wifi;
    }
    if (results.contains(ConnectivityResult.mobile)) {
      return NetworkConnectionType.mobile;
    }
    if (results.contains(ConnectivityResult.ethernet)) {
      return NetworkConnectionType.ethernet;
    }
    if (results.contains(ConnectivityResult.vpn)) {
      return NetworkConnectionType.vpn;
    }
    return NetworkConnectionType.other;
  }

  /// Lightweight reachability probe. Returns true only if an HTTP 204/200 is received.
  Future<bool> _probeInternet() async {
    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 3);
      // Widely used zero-content endpoint that returns HTTP 204 when reachable.
      final uri = Uri.parse('https://clients3.google.com/generate_204');
      final req = await client.getUrl(uri).timeout(const Duration(seconds: 3));
      req.followRedirects = false;
      req.headers.set(HttpHeaders.userAgentHeader, 'chattick-network-check');
      final resp = await req.close().timeout(const Duration(seconds: 3));
      return resp.statusCode == 204 || resp.statusCode == 200;
    } catch (_) {
      return false; // Treat any error as no internet
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _periodicProbe?.cancel();
    super.dispose();
  }

  /// Static helper used by main() to perform an initial synchronous-like probe before runApp.
  static Future<NetworkStatus> performInitialCheck() async {
    try {
      final connectivity = Connectivity();
      final results = await connectivity.checkConnectivity();
      final notifier = NetworkStatusNotifier._noStart();
      // We reuse internal mapping & probe without starting listeners/timers.
      await notifier._refresh(
          resultsOverride: results, reason: 'preflight_initial');
      final snapshot = notifier.state;
      notifier.dispose();
      return snapshot;
    } catch (_) {
      return offlineDefault.copyWith(lastUpdated: DateTime.now());
    }
  }
}

/// Convenience function for main() to obtain initial status.
Future<NetworkStatus> performInitialNetworkCheck() =>
    NetworkStatusNotifier.performInitialCheck();
