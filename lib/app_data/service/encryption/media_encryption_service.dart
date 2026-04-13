import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/app_data/service/media/media_path_helper.dart';
import 'package:chattik/app_data/service/subscription/subscription_enforcer.dart';

class MediaEncryptionService {
  static encrypt.Key _generateKey({required String identifier}) {
    final hash = sha256.convert(utf8.encode(identifier)).bytes;
    return encrypt.Key(Uint8List.fromList(hash));
  }

  /// Encrypt media for Firebase Storage upload
  /// Input: plaintext media bytes from temporary/cache files
  /// Output: encrypted bytes ready for cloud storage
  static Map<String, dynamic> encryptMedia({
    required Uint8List mediaBytes,
    required String identifier,
  }) {
    final key = _generateKey(identifier: identifier);
    final iv = encrypt.IV.fromSecureRandom(16); // Random IV
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encrypted = encrypter.encryptBytes(mediaBytes, iv: iv);
    return {
      'encryptedBytes': encrypted.bytes,
      'iv': iv.base64,
    };
  }

  /// Decrypt media bytes using identifier and IV
  /// Used internally for decryption process
  Uint8List _decryptMedia({
    required Uint8List encryptedBytes,
    required String identifier,
    required String base64IV,
  }) {
    final key = _generateKey(identifier: identifier);
    final iv = encrypt.IV.fromBase64(base64IV);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final decrypted = encrypter.decryptBytes(
      encrypt.Encrypted(encryptedBytes),
      iv: iv,
    );
    return Uint8List.fromList(decrypted);
  }

  /// Download and decrypt media from Firebase Storage
  /// Saves decrypted (plaintext) files to persistent app documents directory
  /// This is the ONLY place where media files should be persisted permanently
  Future<File?> decryptFromDownloadUrl({
    required String downloadUrl,
    required String identifier,
    required String ivBase64,
    void Function(File file)? onSuccess,
    void Function(String error)? onFailed,
    WidgetRef? widgetRef,
  }) async {
    try {
      final response = await http.get(Uri.parse(downloadUrl));
      if (response.statusCode == 200) {
        Uint8List encryptedBytes = response.bodyBytes;

        // Enforce download quota (if caller provided a ref)
        try {
          if (widgetRef != null) {
            final enforcer =
                widgetRef.read(subscriptionEnforcerProvider.notifier);
            final check =
                enforcer.canDownloadFile(bytes: encryptedBytes.length);
            if (!check.allowed) {
              final reason = check.reason ?? 'Download blocked by quota.';
              onFailed?.call(reason);
              return null;
            }
          }
        } catch (_) {}

        // Decrypt the media
        final decrypted = _decryptMedia(
          encryptedBytes: encryptedBytes,
          identifier: identifier,
          base64IV: ivBase64,
        );

        // IMPORTANT: Only decrypted/derived files go to persistent storage
        // Get app document directory for permanent storage of decrypted content
        final appDir = await MediaPathHelper.getPersistentDirectory();

        // Generate a unique file name for the decrypted content
        final fileName =
            MediaPathHelper.generatePersistentFileName('decrypted', 'bin');
        final filePath = '${appDir.path}/$fileName';

        final file = File(filePath);
        // Save decrypted (plaintext) content to persistent storage
        await file.writeAsBytes(decrypted);

        // Record download usage after successful save
        try {
          if (widgetRef != null) {
            final enforcer =
                widgetRef.read(subscriptionEnforcerProvider.notifier);
            await enforcer.recordFileDownloaded(bytes: encryptedBytes.length);
          }
        } catch (_) {}

        onSuccess?.call(file);
        return file;
      } else {
        onFailed?.call("Error downloading file");
        return null;
      }
    } catch (e) {
      onFailed?.call("Error downloading file: $e");
      return null;
    }
  }
}
