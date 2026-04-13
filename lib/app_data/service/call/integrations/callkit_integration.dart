// filepath: /Users/mac/astuteTech/Chattick/lib/app_data/service/call/integrations/callkit_integration.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/call_event.dart' as fci;
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart' as fci;
import 'package:flutter_callkit_incoming/entities/notification_params.dart'
    as fci;
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart' as fci;
import 'package:uuid/uuid.dart';
import '../core/call_types.dart';
import '../monitoring/call_logger.dart';

/// Thin wrapper around flutter_callkit_incoming to unify iOS CallKit and
/// Android ConnectionService behaviors.
class CallKitIntegration {
  static CallKitIntegration? _instance;
  static CallKitIntegration get instance =>
      _instance ??= CallKitIntegration._();
  CallKitIntegration._();

  final CallLogger _logger = CallLogger.instance;
  bool _initialized = false;

  // Map original call IDs -> CallKit-safe UUIDs (and reverse)
  final Map<String, String> _idAlias = <String, String>{};
  final Map<String, String> _reverseAlias = <String, String>{};
  // Track Kit IDs created by this integration instance
  final Set<String> _knownKitIds = <String>{};
  final Map<String, DateTime> _kitCreatedAt = <String, DateTime>{};

  String _ensureKitId(String id) {
    final uuidRegex = RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$');
    if (uuidRegex.hasMatch(id)) return id;
    final existing = _idAlias[id];
    if (existing != null) return existing;
    final generated = const Uuid().v4();
    _idAlias[id] = generated;
    _reverseAlias[generated] = id;
    _logger.info('Aliased non-UUID callId to CallKit UUID', {
      'original': id,
      'kitId': generated,
    });
    return generated;
  }

  String _toOriginalId(String maybeKitId) =>
      _reverseAlias[maybeKitId] ?? maybeKitId;

  // Public callbacks set by coordinator
  void Function(String callId)? onAccept;
  void Function(String callId)? onDecline;
  void Function(String callId)? onEnd;
  void Function(String callId)? onTimeout;
  void Function(Map<String, dynamic> data)? onCustomEvent;

  StreamSubscription? _eventSub;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      _logger.info('Initializing CallKitIntegration');

      // Listen to CallKit/ConnectionService actions
      _eventSub = fci.FlutterCallkitIncoming.onEvent.listen(_handleCallkitEvent,
          onError: (e, [stack]) {
        _logger.error('CallKit event stream error', e, stack);
      });

      _initialized = true;
      _logger.info('CallKitIntegration initialized');
    } catch (e, stack) {
      _logger.error('Failed to initialize CallKitIntegration', e, stack);
    }
  }

  Future<bool> _adoptExistingIncomingIfMatches(String originalId) async {
    try {
      final active = await fci.FlutterCallkitIncoming.activeCalls();
      if (active is! List) return false;
      for (final c in active) {
        if (c is! Map) continue;
        final id = c['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        Map<String, dynamic> extra = const {};
        try {
          final rawExtra = c['extra'];
          if (rawExtra is Map) extra = Map<String, dynamic>.from(rawExtra);
        } catch (_) {}

        final orig = extra['originalCallId']?.toString();
        if ((orig != null && orig == originalId) || id == originalId) {
          // Map and adopt this system call
          _idAlias[originalId] = id;
          _reverseAlias[id] = originalId;
          _knownKitIds.add(id);
          _kitCreatedAt.putIfAbsent(id, () => DateTime.now());
          _logger.info('Adopted existing CallKit call', {
            'original': originalId,
            'kitId': id,
          });
          return true;
        }
      }
      return false;
    } catch (e) {
      _logger.warning('Failed to query/adopt active calls: $e');
      return false;
    }
  }

  Future<void> showIncoming({
    required String callId,
    required String callerName,
    required CallType callType,
    String? avatar,
    Map<String, dynamic>? extra,
  }) async {
    try {
      // First try to adopt an already-present incoming call (e.g., from background FCM)
      final adopted = await _adoptExistingIncomingIfMatches(callId);
      if (adopted) {
        _logger.info('Skipping showIncoming; adopted existing system UI', {
          'callId': callId,
        });
        return;
      }

      // Compute kit UUID first and use it for conflict checks
      final kitId = _ensureKitId(callId);
      _knownKitIds.add(kitId);
      _kitCreatedAt[kitId] = DateTime.now();

      // Ensure we don't have stale active calls lingering (race from quick cancel)
      await _ensureNoConflictingActiveCalls(kitId, originalId: callId);

      final params = fci.CallKitParams(
        id: kitId,
        nameCaller: callerName,
        appName: 'Chattick',
        avatar: avatar ?? '',
        type: callType == CallType.video ? 1 : 0, // 0 audio, 1 video
        duration: 90, // ring timeout in seconds
        textAccept: 'Accept',
        textDecline: 'Decline',
        missedCallNotification: fci.NotificationParams(
          showNotification: false,
          isShowCallback: false,
          subtitle: 'Missed call',
          callbackText: 'Call back',
        ),
        extra: {
          ...?extra,
          'originalCallId': callId,
        },
        headers: <String, dynamic>{},
        // android / ios specific params are optional; omitted for compatibility
      );
      await fci.FlutterCallkitIncoming.showCallkitIncoming(params);
      _logger.info('Displayed system incoming call UI: $callId');
    } catch (e, stack) {
      _logger.error('Failed to show incoming call', e, stack);
    }
  }

  Future<void> startOutgoing({
    required String callId,
    required String calleeName,
    required CallType callType,
    String? avatar,
    Map<String, dynamic>? extra,
  }) async {
    try {
      // Compute kit UUID first and use it for conflict checks
      final kitId = _ensureKitId(callId);
      _knownKitIds.add(kitId);
      _kitCreatedAt[kitId] = DateTime.now();

      // Ensure we don't have stale active calls lingering
      await _ensureNoConflictingActiveCalls(kitId);

      final params = fci.CallKitParams(
        id: kitId,
        nameCaller: calleeName,
        appName: 'Chattick',
        avatar: avatar ?? '',
        type: callType == CallType.video ? 1 : 0,
        extra: extra ?? <String, dynamic>{},
        // ios/android params optional
      );
      await fci.FlutterCallkitIncoming.startCall(params);
      _logger.info('Started system outgoing call UI: $callId');
    } catch (e, stack) {
      _logger.error('Failed to start outgoing call', e, stack);
    }
  }

  Future<void> setConnected(String callId) async {
    try {
      final kitId = _ensureKitId(callId);
      await fci.FlutterCallkitIncoming.setCallConnected(kitId);
    } catch (e, stack) {
      _logger.error('Failed to set call connected', e, stack);
    }
  }

  Future<void> endCall(String callId) async {
    try {
      final kitId = _ensureKitId(callId);
      await fci.FlutterCallkitIncoming.endCall(kitId);
      _knownKitIds.remove(kitId);
      _kitCreatedAt.remove(kitId);
      _logger.info('Ended system call UI: $callId');
    } catch (e, stack) {
      _logger.error('Failed to end system call', e, stack);
    }
  }

  Future<void> endAllCalls() async {
    try {
      await fci.FlutterCallkitIncoming.endAllCalls();
      _knownKitIds.clear();
      _kitCreatedAt.clear();
    } catch (e, stack) {
      _logger.error('Failed to end all calls', e, stack);
    }
  }

  Future<void> _ensureNoConflictingActiveCalls(String newCallId,
      {String? originalId}) async {
    try {
      // If there is an existing incoming with matching originalId, adopt instead of ending
      if (originalId != null) {
        final adopted = await _adoptExistingIncomingIfMatches(originalId);
        if (adopted) return;
      }

      final active = await fci.FlutterCallkitIncoming.activeCalls();
      if (active is List) {
        for (final c in active) {
          final id = (c is Map && c['id'] != null) ? c['id'].toString() : '';
          if (id.isNotEmpty && id != newCallId) {
            try {
              await fci.FlutterCallkitIncoming.endCall(id);
              _logger.info('Ended conflicting active call: $id');
            } catch (e) {
              _logger.warning('Failed to end conflicting call $id: $e');
            }
          }
        }
      }
    } catch (e) {
      _logger.warning('Failed to query active calls: $e');
    }
  }

  void _handleCallkitEvent(fci.CallEvent? event) {
    if (event == null) return;
    try {
      final name = describeEnum(event.event);
      final rawId = event.body['id']?.toString() ?? '';

      // If this is an end event for a kitId we did not create, ignore it.
      if (event.event == fci.Event.actionCallEnded &&
          rawId.isNotEmpty &&
          !_knownKitIds.contains(rawId)) {
        _logger.info('Ignoring CallKit end for unknown kitId', {'id': rawId});
        return;
      }

      // Guard against plugin emitting end right after we created UI
      if (event.event == fci.Event.actionCallEnded && rawId.isNotEmpty) {
        final createdAt = _kitCreatedAt[rawId];
        if (createdAt != null) {
          final age = DateTime.now().difference(createdAt);
          if (age < const Duration(milliseconds: 800)) {
            _logger.info('Ignoring early CallKit end (race)', {
              'id': rawId,
              'ageMs': age.inMilliseconds,
            });
            return;
          }
        }
      }

      // Prefer originalCallId from extra if provided (e.g., PushKit-created call)
      String callId = _toOriginalId(rawId);
      Map<String, dynamic>? extraMap;
      try {
        final extra = event.body['extra'];
        if (extra is Map) {
          extraMap = Map<String, dynamic>.from(extra);
          if (extraMap['originalCallId'] != null) {
            final original = extraMap['originalCallId'].toString();
            callId = original;
            // Persist mapping so subsequent operations (setConnected/end) use the real kit UUID
            if (rawId.isNotEmpty) {
              _idAlias[original] = rawId;
              _reverseAlias[rawId] = original;
              _knownKitIds.add(rawId);
              _kitCreatedAt.putIfAbsent(rawId, () => DateTime.now());
              _logger.info('Mapped originalCallId to CallKit id', {
                'original': original,
                'kitId': rawId,
              });
            }
          }
        }
      } catch (_) {}

      _logger.info('CallKit event: $name for $callId');

      switch (event.event) {
        case fci.Event.actionCallAccept:
          onAccept?.call(callId);
          break;
        case fci.Event.actionCallDecline:
          onDecline?.call(callId);
          break;
        case fci.Event.actionCallEnded:
          onEnd?.call(callId);
          break;
        case fci.Event.actionCallTimeout:
          onTimeout?.call(callId);
          break;
        case fci.Event.actionCallCustom:
          final body = Map<String, dynamic>.from(event.body);
          body['id'] = callId;
          onCustomEvent?.call(body);
          break;
        default:
          // No-op for other events
          break;
      }
    } catch (e, stack) {
      _logger.error('Error handling CallKit event', e, stack);
    }
  }

  Future<bool> isSupported() async {
    // CallKit on iOS and ConnectionService on Android
    return Platform.isIOS || Platform.isAndroid;
  }

  /// Get active calls from CallKit/ConnectionService
  Future<List<Map<String, dynamic>>> activeCalls() async {
    try {
      final active = await fci.FlutterCallkitIncoming.activeCalls();
      if (active is List) {
        return active
            .whereType<Map>()
            .map((c) => Map<String, dynamic>.from(c))
            .toList();
      }
      return [];
    } catch (e) {
      _logger.warning('Failed to get active calls: $e');
      return [];
    }
  }

  void dispose() {
    _eventSub?.cancel();
    _logger.info('CallKitIntegration disposed');
  }
}
