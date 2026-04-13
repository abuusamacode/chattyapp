import 'dart:typed_data';
import 'dart:isolate';
import 'package:image/image.dart' as img;

class MediaThresholds {
  static int compressOverBytes = 64 * 1024; // 64KB default
}

Future<Uint8List> maybeCompressImageOffIsolate({
  required Uint8List input,
  int? quality, // 1..100
}) async {
  if (input.lengthInBytes <= MediaThresholds.compressOverBytes) {
    return input;
  }
  return Isolate.run(() {
    final decoded = img.decodeImage(input);
    if (decoded == null) return input;
    final q = (quality ?? 80).clamp(1, 100);
    final encoded = img.encodeJpg(decoded, quality: q);
    return Uint8List.fromList(encoded);
  });
}

Future<Uint8List?> generateThumbnailOffIsolate({
  required Uint8List input,
  int maxDimension = 320,
}) async {
  return Isolate.run(() {
    final decoded = img.decodeImage(input);
    if (decoded == null) return null;
    final resized = img.copyResize(decoded, width: maxDimension);
    final encoded = img.encodeJpg(resized, quality: 75);
    return Uint8List.fromList(encoded);
  });
}
