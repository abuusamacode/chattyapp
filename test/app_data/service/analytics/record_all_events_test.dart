import 'package:flutter_test/flutter_test.dart';
import 'package:chattik/app_data/service/analytics/event_schema_registry.dart';

void main() {
  test('Event registry has events and validation is callable', () {
    final registry = EventSchemaRegistry.instance;
    registry.initialize();

    final events = registry.getAllEvents();
    expect(events.isNotEmpty, true);

    // Validate each event with minimal params (only required) and ensure timestamp included
    for (final e in events) {
      final params = <String, Object?>{};
      for (final p in e.parameters) {
        if (!p.required) continue;
        if (p.type == String) params[p.name] = '${e.name}_${p.name}';
        if (p.type == int) {
          params[p.name] = DateTime.now().millisecondsSinceEpoch;
        }
        if (p.type == double) params[p.name] = 1.0;
        if (p.type == bool) params[p.name] = false;
        if (p.allowedValues != null && p.allowedValues!.isNotEmpty) {
          params[p.name] = p.allowedValues!.first;
        }
      }

      // Ensure event_timestamp is present for every event
      expect(params.containsKey('event_timestamp'), true,
          reason: 'event_timestamp missing for ${e.name}');

      final validation = registry.validateEvent(e.name, params);
      expect(validation.isValid, true,
          reason: 'Validation failed for ${e.name}: ${validation.errors}');
    }
  });
}
