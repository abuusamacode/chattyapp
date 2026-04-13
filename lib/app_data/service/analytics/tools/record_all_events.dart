import 'dart:async';

import '../analytics_service.dart';
import '../event_schema_registry.dart';

import 'package:flutter/material.dart';

/// Utility script to record every registered analytics event once with
/// minimal required parameters. Useful for verification in Firebase DebugView.
///
/// Usage:
/// - Run within the app (e.g. call RecordAllEvents.run() from a debug button or dev-only route)
/// - This intentionally disables location inclusion and bypasses deep validations.
class RecordAllEvents {
  /// Build a minimal parameter map that satisfies required parameters by type
  static Map<String, Object?> _buildMinimalParams(EventDefinition def) {
    final Map<String, Object?> params = {};

    for (final p in def.parameters) {
      if (!p.required) continue;
      final t = p.type;
      if (t == String) {
        params[p.name] = '${def.name}_${p.name}';
      } else if (t == int) {
        params[p.name] = DateTime.now().millisecondsSinceEpoch;
      } else if (t == double) {
        params[p.name] = 1.0;
      } else if (t == bool) {
        params[p.name] = false;
      } else {
        params[p.name] = '${def.name}_${p.name}';
      }

      // If allowedValues provided, use the first allowed value
      if (p.allowedValues != null && p.allowedValues!.isNotEmpty) {
        params[p.name] = p.allowedValues!.first;
      }
    }

    // Always include a lightweight event_timestamp field expected by AnalyticsService
    params['event_timestamp'] = DateTime.now().millisecondsSinceEpoch;
    return params;
  }

  /// Run the recording pass
  static Future<void> run({bool includeLocation = false}) async {
    // Ensure AnalyticsService is initialized (initialize is idempotent)
    try {
      await AnalyticsService.instance.initialize(enableAnalytics: true);
    } catch (e) {
      debugPrint('Failed to initialize AnalyticsService: $e');
      // Continue; service may already be initialized in app
    }

    final registry = EventSchemaRegistry.instance;
    final events = registry.getAllEvents();

    for (final event in events) {
      final params = _buildMinimalParams(event);
      try {
        await AnalyticsService.instance.logEvent(event.name,
            parameters: params, includeLocation: includeLocation);
        debugPrint('Recorded event: ${event.name}');
      } catch (e) {
        debugPrint('Failed to record event ${event.name}: $e');
      }
      // Small delay to avoid triggering rate limits
      await Future.delayed(Duration(milliseconds: 150));
    }

    debugPrint('Finished recording ${events.length} events');
  }
}
