import 'dart:convert';
import 'dart:isolate';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import '../core/cache/lru_cache.dart';
import '../core/perf/perf_timer.dart';

/// Thresholds to keep tiny operations inline to avoid isolate overhead.
class EncryptionThresholds {
  static const int inlineEncryptChars = 48; // encryption <=48 chars: inline
  static const int inlineDecryptChars = 120; // decryption <=120 chars: inline
}

/// Global caches
final LruCache<String, encrypt.Key> _keyCache =
    LruCache<String, encrypt.Key>(capacity: 128);
final LruCache<String, String> _plaintextCache =
    LruCache<String, String>(capacity: 512);
int _plaintextEvictions = 0;

encrypt.Key _deriveKey(String identifier) {
  final cached = _keyCache.get(identifier);
  if (cached != null) return cached;
  final hash = sha256.convert(utf8.encode(identifier)).bytes;
  final key = encrypt.Key(Uint8List.fromList(hash));
  _keyCache.set(identifier, key);
  return key;
}

String encryptStringInline({required String data, required String identifier}) {
  if (data.isEmpty) return '';
  final key = _deriveKey(identifier);
  final iv = encrypt.IV.fromSecureRandom(16);
  final encrypter = encrypt.Encrypter(encrypt.AES(key));
  final encrypted = encrypter.encrypt(data, iv: iv);
  return jsonEncode({'data': encrypted.base64, 'iv': iv.base64});
}

String decryptStringInline(
    {required String encryptedData, required String identifier}) {
  try {
    final key = _deriveKey(identifier);
    final jsonMap = jsonDecode(encryptedData) as Map<String, dynamic>;
    final iv = encrypt.IV.fromBase64(jsonMap['iv'] as String);
    final cipherB64 = jsonMap['data'] as String;
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    return encrypter.decrypt64(cipherB64, iv: iv);
  } catch (_) {
    return 'Failed to fetch';
  }
}

Future<String> encryptStringOffMainIsolate({
  required String data,
  required String identifier,
}) async {
  if (data.length <= EncryptionThresholds.inlineEncryptChars) {
    return encryptStringInline(data: data, identifier: identifier);
  }
  final timer = PerfTimer('encryptStringOffMainIsolate');
  try {
    // Prefer Isolate.run when available
    final result = await Isolate.run(() {
      return encryptStringInline(data: data, identifier: identifier);
    });
    return result;
  } catch (e) {
    // Fallback to compute
    try {
      final result = await compute(
        (List<String> args) =>
            encryptStringInline(data: args[0], identifier: args[1]),
        [data, identifier],
      );
      return result;
    } catch (_) {
      // Last resort: inline to avoid failures
      return encryptStringInline(data: data, identifier: identifier);
    }
  } finally {
    timer.end();
  }
}

Future<String> decryptStringOffMainIsolate({
  required String encryptedData,
  required String identifier,
}) async {
  // Cache check using ciphertext key
  final cacheKey = '${identifier}_${encryptedData.hashCode}';
  final cachedPlain = _plaintextCache.get(cacheKey);
  if (cachedPlain != null) return cachedPlain;

  if (encryptedData.length <= EncryptionThresholds.inlineDecryptChars) {
    final plain = decryptStringInline(
        encryptedData: encryptedData, identifier: identifier);
    _plaintextCache.set(cacheKey, plain);
    return plain;
  }
  final timer = PerfTimer('decryptStringOffMainIsolate');
  try {
    final result = await Isolate.run(() {
      return decryptStringInline(
          encryptedData: encryptedData, identifier: identifier);
    });
    _plaintextCache.set(cacheKey, result);
    return result;
  } catch (e) {
    try {
      final result = await compute(
        (List<String> args) =>
            decryptStringInline(encryptedData: args[0], identifier: args[1]),
        [encryptedData, identifier],
      );
      _plaintextCache.set(cacheKey, result);
      return result;
    } catch (_) {
      final plain = decryptStringInline(
          encryptedData: encryptedData, identifier: identifier);
      _plaintextCache.set(cacheKey, plain);
      return plain;
    }
  } finally {
    timer.end();
  }
}

class MediaEncryptionInput {
  final Uint8List mediaBytes;
  final String identifier;
  MediaEncryptionInput({required this.mediaBytes, required this.identifier});
}

Map<String, dynamic> encryptMediaInline(MediaEncryptionInput input) {
  final key = _deriveKey(input.identifier);
  final iv = encrypt.IV.fromSecureRandom(16);
  final encrypter = encrypt.Encrypter(encrypt.AES(key));
  final encrypted = encrypter.encryptBytes(input.mediaBytes, iv: iv);
  return {'encryptedBytes': encrypted.bytes, 'iv': iv.base64};
}

Future<Map<String, dynamic>> encryptMediaOffMainIsolate({
  required Uint8List mediaBytes,
  required String identifier,
}) async {
  final input =
      MediaEncryptionInput(mediaBytes: mediaBytes, identifier: identifier);
  final timer = PerfTimer('encryptMediaOffMainIsolate');
  try {
    final result = await Isolate.run(() => encryptMediaInline(input));
    return result;
  } catch (e) {
    try {
      final result = await compute(
        (MediaEncryptionInput i) => encryptMediaInline(i),
        input,
      );
      return result;
    } catch (_) {
      return encryptMediaInline(input);
    }
  } finally {
    timer.end(extra: 'bytes=${mediaBytes.length}');
  }
}

void resetDecryptionCacheMetrics() {
  _plaintextEvictions = 0;
}

int getDecryptionCacheEvictions() => _plaintextEvictions;
