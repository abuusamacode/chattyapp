import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentMethodModel {
  final String id;
  final String type; // e.g., debitCard, jazzCash, easyPaisa, paypal
  final String? accountNumber; // decrypted
  final String?
      accountProvider; // Make optional - provider like Visa, MasterCard
  final String? holderName; // decrypted
  final String? mobileNumber; // decrypted
  final String? mobileDialCode; // Add dial code field (e.g., +92) // decrypted
  final String? email; // decrypted
  final bool isPrimary;
  final String status; // pending/approved
  final DateTime? createdAt;

  PaymentMethodModel({
    required this.id,
    required this.type,
    this.accountNumber,
    this.holderName,
    this.mobileNumber,
    this.mobileDialCode,
    this.email,
    required this.isPrimary,
    required this.status,
    this.accountProvider, // Make optional
    this.createdAt,
  });

  factory PaymentMethodModel.fromFirestore({
    required DocumentSnapshot<Map<String, dynamic>> doc,
    required String Function(String encrypted) decrypt,
  }) {
    final data = doc.data()!;
    String? decryptedAccount;
    String? decryptedHolder;
    String? decryptedMobile;
    String? decryptedEmail;
    String? decryptedDialCode;

    try {
      final encAcc = data['accountNumber'] as String?;
      if (encAcc != null && encAcc.isNotEmpty) {
        decryptedAccount = decrypt(encAcc);
      }
    } catch (_) {}
    try {
      final encName = data['holderName'] as String?;
      if (encName != null && encName.isNotEmpty) {
        decryptedHolder = decrypt(encName);
      }
    } catch (_) {}

    try {
      final encMobile = data['mobileNumber'] as String?;
      if (encMobile != null && encMobile.isNotEmpty) {
        decryptedMobile = decrypt(encMobile);
      }
    } catch (_) {}

    try {
      final encEmail = data['email'] as String?;
      if (encEmail != null && encEmail.isNotEmpty) {
        decryptedEmail = decrypt(encEmail);
      }
    } catch (_) {}

    try {
      final encDialCode = data['mobileDialCode'] as String?;
      if (encDialCode != null && encDialCode.isNotEmpty) {
        decryptedDialCode = decrypt(encDialCode);
      }
    } catch (_) {}

    return PaymentMethodModel(
      id: doc.id,
      type: (data['type'] as String?) ?? 'unknown',
      accountNumber: decryptedAccount,
      holderName: decryptedHolder,
      mobileNumber: decryptedMobile,
      mobileDialCode: decryptedDialCode, // Use decrypted dial code
      email: decryptedEmail,
      isPrimary: (data['isPrimary'] as bool?) ?? false,
      status: (data['status'] as String?) ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      accountProvider: (data['accountProvider'] as String?) ?? 'Unknown',
    );
  }

  /// Get formatted mobile number for display
  String get displayMobileNumber {
    if (mobileNumber == null || mobileNumber!.isEmpty) return '';

    // If we have a properly formatted number (starts with +), use it
    if (mobileNumber!.startsWith('+')) {
      return mobileNumber!;
    }

    // If we have a dial code, format it
    if (mobileDialCode != null) {
      return '$mobileDialCode $mobileNumber';
    }

    // Fallback to just the mobile number
    return mobileNumber!;
  }

  /// Get the complete international mobile number
  String get internationalMobileNumber {
    if (mobileNumber == null || mobileNumber!.isEmpty) return '';

    // If already in international format, return as-is
    if (mobileNumber!.startsWith('+')) {
      return mobileNumber!;
    }

    // If we have a dial code, combine them
    if (mobileDialCode != null) {
      return mobileDialCode! + mobileNumber!;
    }

    // Fallback
    return mobileNumber!;
  }

  /// Copy with method for immutable updates
  PaymentMethodModel copyWith({
    String? id,
    String? type,
    String? accountNumber,
    String? holderName,
    String? mobileNumber,
    String? mobileDialCode,
    String? email,
    bool? isPrimary,
    String? status,
    DateTime? createdAt,
    String? accountProvider,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      type: type ?? this.type,
      accountNumber: accountNumber ?? this.accountNumber,
      holderName: holderName ?? this.holderName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      mobileDialCode: mobileDialCode ?? this.mobileDialCode,
      email: email ?? this.email,
      isPrimary: isPrimary ?? this.isPrimary,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      accountProvider: accountProvider ?? this.accountProvider,
    );
  }
}
