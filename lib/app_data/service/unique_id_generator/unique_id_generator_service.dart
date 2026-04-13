import 'dart:convert';
import 'package:uuid/uuid.dart';

class UniqueIdGeneratorService {


  String generateId({int length = 8}) {
    final uuid = Uuid().v4();
    final bytes = utf8.encode(uuid);
    final base62 = _base62Encode(bytes);
    return base62.substring(0, length).toUpperCase(); // Limit length & uppercase
  }

  String _base62Encode(List<int> bytes) {
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
    BigInt number = BigInt.parse(bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(), radix: 16);

    String result = '';
    while (number > BigInt.zero) {
      result = chars[(number % BigInt.from(62)).toInt()] + result;
      number = number ~/ BigInt.from(62);
    }

    return result;
  }
}