import 'dart:convert';
import 'dart:isolate';

Future<List<Map<String, dynamic>>> parseJsonListOffMainIsolate(
    String jsonString) async {
  return Isolate.run(() {
    final decoded = jsonDecode(jsonString);
    if (decoded is List) {
      return decoded
          .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
    return <Map<String, dynamic>>[];
  });
}

Future<Map<String, dynamic>> parseJsonMapOffMainIsolate(
    String jsonString) async {
  return Isolate.run(() {
    final decoded = jsonDecode(jsonString);
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{};
  });
}

Future<List<Map<String, dynamic>>> snapshotDocsToMapsOffMainIsolate(
    List<Map<String, dynamic>> rawDocs) async {
  // rawDocs is a transferable representation of Firestore documents: each map already contains fields
  // We clone/normalize in the background to drop any platform handles/types
  return Isolate.run(() {
    return rawDocs
        .map((e) => Map<String, dynamic>.from(e))
        .toList(growable: false);
  });
}

Future<List<Map<String, dynamic>>> normalizeRtdbMessagesOffMainIsolate(
    Map<dynamic, dynamic> messagesData) async {
  return Isolate.run(() {
    final List<Map<String, dynamic>> list = [];
    for (final entry in messagesData.entries) {
      try {
        list.add(Map<String, dynamic>.from(entry.value as Map));
      } catch (_) {}
    }
    return list;
  });
}
