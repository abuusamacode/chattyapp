import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class StringEncryptionService {
  static encrypt.Key _generateKey({required String identifier}) {
    final hash = sha256.convert(utf8.encode(identifier)).bytes;
    return encrypt.Key(Uint8List.fromList(hash));
  }

  static String encryptData(
      {required String data, required String identifier}) {
    if (data.isEmpty) {
      return "";
    }

    final key = _generateKey(identifier: identifier);
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encrypted = encrypter.encrypt(data, iv: iv);
    return jsonEncode({
      'data': encrypted.base64,
      'iv': iv.base64,
    });
  }

  static String decryptData({
    required String encryptedData,
    required String identifier,
  }) {
    try {
      final key = _generateKey(identifier: identifier);
      final decryptedJson = jsonDecode(encryptedData);
      final iv = encrypt.IV.fromBase64(decryptedJson['iv']);
      final encrypted = decryptedJson['data'];
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final decrypted = encrypter.decrypt64(encrypted, iv: iv);
      return decrypted;
    } catch (e) {
      return "";
    }
  }
}
