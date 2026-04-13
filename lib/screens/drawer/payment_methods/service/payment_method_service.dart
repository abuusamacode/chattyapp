import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/app_data/service/phone_number_service.dart';
import 'package:chattik/app_data/service/analytics/analytics_integration_helper.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/payment_method_model.dart';

class PaymentMethodService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = AuthService();

  CollectionReference<Map<String, dynamic>> _collectionFor(String userId) =>
      _firestore.collection('Users').doc(userId).collection('PaymentMethods');

  Future<String> addPaymentMethod({
    required String type, // 'debitCard' | 'jazzCash' | 'easyPaisa' | 'paypal'
    String? accountNumber, // encrypt
    String? holderName, // encrypt
    String? mobileNumber,
    String? accountProvider,
    String? mobileDialCode, // Add dial code parameter encrypt
    String? email, // encrypt
    bool isPrimary = false,
    String status = 'pending',
  }) async {
    final user = _auth.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      throw Exception('User not authenticated');
    }
    final userId = user.phoneNumber!;
    AppLogger.instance.d(accountProvider ?? "no provider");

    // Enhanced per-type validation with phone number validation
    switch (type) {
      case 'debitCard':
        if ((accountNumber == null || accountNumber.isEmpty) ||
            (holderName == null || holderName.isEmpty)) {
          throw Exception('Card number and holder name are required');
        }
        break;
      case 'jazzCash':
      case 'easyPaisa':
        if ((mobileNumber == null || mobileNumber.isEmpty) ||
            (holderName == null || holderName.isEmpty)) {
          throw Exception('Mobile and holder name are required');
        }

        // Validate mobile number format using phone_numbers_parser
        if (mobileDialCode != null) {
          final isValidMobile = PhoneNumberService.isValidPhoneNumber(
              mobileNumber, mobileDialCode);
          if (!isValidMobile) {
            throw Exception('Invalid mobile number format');
          }
        }
        break;
      case 'paypal':
        if ((email == null || email.isEmpty) ||
            (holderName == null || holderName.isEmpty)) {
          throw Exception('Email and holder name are required');
        }
        // Enhanced email validation
        if (email.isNotEmpty) {
          final emailRegex =
              RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
          if (!emailRegex.hasMatch(email)) {
            throw Exception('Invalid email format');
          }
        }
        break;
      default:
        throw Exception('Unsupported payment type');
    }

    final col = _collectionFor(userId);
    final newRef = col.doc();

    // Encrypt sensitive fields
    String? encAccount;
    if (accountNumber != null && accountNumber.isNotEmpty) {
      encAccount = StringEncryptionService.encryptData(
        data: accountNumber,
        identifier: userId,
      );
    }

    String? encHolder;
    if (holderName.isNotEmpty) {
      encHolder = StringEncryptionService.encryptData(
        data: holderName,
        identifier: userId,
      );
    }

    String? encEmail;
    if (email != null && email.isNotEmpty) {
      encEmail = StringEncryptionService.encryptData(
        data: email,
        identifier: userId,
      );
    }

    String? encMobileDialCode;
    if (mobileDialCode != null && mobileDialCode.isNotEmpty) {
      encMobileDialCode = StringEncryptionService.encryptData(
        data: mobileDialCode,
        identifier: userId,
      );
    }

    // Format mobile number properly if provided
    String? formattedMobileNumber;
    if (mobileNumber != null &&
        mobileNumber.isNotEmpty &&
        mobileDialCode != null) {
      formattedMobileNumber = PhoneNumberService.validateAndFormatPhoneNumber(
          mobileNumber, mobileDialCode);
      // Fallback to original if formatting fails
      formattedMobileNumber ??= mobileDialCode + mobileNumber;
    } else {
      formattedMobileNumber = mobileNumber;
    }

    // encrypt formattedMobileNumber
    String? encFormattedMobileNumber;
    if (formattedMobileNumber != null && formattedMobileNumber.isNotEmpty) {
      encFormattedMobileNumber = StringEncryptionService.encryptData(
        data: formattedMobileNumber,
        identifier: userId,
      );
    }

    final payload = <String, dynamic>{
      'type': type,
      'accountNumber': encAccount, // encrypted JSON string
      'holderName': encHolder, // encrypted JSON string
      'accountProvider': accountProvider, // Store as plain text - not sensitive
      'mobileNumber': encFormattedMobileNumber,
      'mobileDialCode': encMobileDialCode, // Store dial code separately
      'email': encEmail, // encrypted JSON string
      'isPrimary': isPrimary,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    }..removeWhere((k, v) => v == null);

    final batch = _firestore.batch();

    if (isPrimary) {
      // Demote existing primary methods
      final existingPrimary =
          await col.where('isPrimary', isEqualTo: true).get();
      for (final d in existingPrimary.docs) {
        batch.update(d.reference, {'isPrimary': false});
      }
    }

    batch.set(newRef, payload);
    await batch.commit();

    // Track payment method addition
    try {
      await AnalyticsIntegrationHelper.trackPaymentMethodAdded(
        paymentMethodType: type,
        isPrimary: isPrimary,
        accountProvider: accountProvider,
      );
    } catch (e) {
      AppLogger.instance.e('Failed to track payment method addition: $e');
    }

    return newRef.id;
  }

  Future<void> updatePaymentMethod({
    required String id,
    required String type,
    String? accountNumber, // encrypt if provided
    String? holderName, // encrypt if provided
    String? accountProvider, // plain text - not sensitive
    String? mobileNumber, // encrypt if provided
    String? mobileDialCode, // encrypt if provided
    String? email, // encrypt if provided
    bool? isPrimary,
    String? status,
  }) async {
    final user = _auth.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      throw Exception('User not authenticated');
    }
    final userId = user.phoneNumber!;
    final col = _collectionFor(userId);
    final ref = col.doc(id);

    // Enhanced per-type validation with phone number validation
    switch (type) {
      case 'debitCard':
        if (accountNumber != null && accountNumber.isEmpty) {
          throw Exception('Card number cannot be empty');
        }
        if (holderName != null && holderName.isEmpty) {
          throw Exception('Holder name cannot be empty');
        }
        break;
      case 'jazzCash':
      case 'easyPaisa':
        if (mobileNumber != null && mobileNumber.isEmpty) {
          throw Exception('Mobile cannot be empty');
        }
        if (holderName != null && holderName.isEmpty) {
          throw Exception('Holder name cannot be empty');
        }

        // Validate mobile number if both number and dial code are provided
        if (mobileNumber != null &&
            mobileNumber.isNotEmpty &&
            mobileDialCode != null) {
          final isValidMobile = PhoneNumberService.isValidPhoneNumber(
              mobileNumber, mobileDialCode);
          if (!isValidMobile) {
            throw Exception('Invalid mobile number format');
          }
        }
        break;
      case 'paypal':
        if (email != null && email.isEmpty) {
          throw Exception('Email cannot be empty');
        }
        if (holderName != null && holderName.isEmpty) {
          throw Exception('Holder name cannot be empty');
        }
        // Enhanced email validation
        if (email != null && email.isNotEmpty) {
          final emailRegex =
              RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
          if (!emailRegex.hasMatch(email)) {
            throw Exception('Invalid email format');
          }
        }
        break;
      default:
        throw Exception('Unsupported payment type');
    }

    // Prepare updates map
    final updates = <String, dynamic>{};

    // Handle account number encryption
    if (accountNumber != null) {
      if (accountNumber.isEmpty) {
        updates['accountNumber'] = null;
      } else {
        updates['accountNumber'] = StringEncryptionService.encryptData(
          data: accountNumber,
          identifier: userId,
        );
      }
    }

    // Handle holder name encryption
    if (holderName != null) {
      if (holderName.isEmpty) {
        updates['holderName'] = null;
      } else {
        updates['holderName'] = StringEncryptionService.encryptData(
          data: holderName,
          identifier: userId,
        );
      }
    }

    // Handle email encryption - FIXED: Was missing encryption
    if (email != null) {
      if (email.isEmpty) {
        updates['email'] = null;
      } else {
        updates['email'] = StringEncryptionService.encryptData(
          data: email,
          identifier: userId,
        );
      }
    }

    // Handle account provider (plain text - only for debit cards)
    if (accountProvider != null) {
      updates['accountProvider'] = accountProvider;
    }

    // Handle mobile number and dial code encryption - FIXED: Improved logic
    if (mobileNumber != null) {
      if (mobileNumber.isEmpty) {
        updates['mobileNumber'] = null;
        updates['mobileDialCode'] = null;
      } else if (mobileDialCode != null) {
        // Format and encrypt mobile number
        final formattedMobileNumber =
            PhoneNumberService.validateAndFormatPhoneNumber(
                mobileNumber, mobileDialCode);
        final finalMobileNumber =
            formattedMobileNumber ?? (mobileDialCode + mobileNumber);

        updates['mobileNumber'] = StringEncryptionService.encryptData(
          data: finalMobileNumber,
          identifier: userId,
        );

        updates['mobileDialCode'] = StringEncryptionService.encryptData(
          data: mobileDialCode,
          identifier: userId,
        );
      } else {
        // If only mobile number provided without dial code, encrypt as-is
        updates['mobileNumber'] = StringEncryptionService.encryptData(
          data: mobileNumber,
          identifier: userId,
        );
      }
    }

    // Handle dial code update alone - FIXED: Was missing encryption
    if (mobileDialCode != null && mobileNumber == null) {
      updates['mobileDialCode'] = StringEncryptionService.encryptData(
        data: mobileDialCode,
        identifier: userId,
      );
    }

    // Handle non-sensitive fields
    if (status != null) updates['status'] = status;
    if (isPrimary != null) updates['isPrimary'] = isPrimary;

    // If making this the primary, demote others in a batch
    if (isPrimary == true) {
      final batch = _firestore.batch();
      final existingPrimary =
          await col.where('isPrimary', isEqualTo: true).get();
      for (final d in existingPrimary.docs) {
        if (d.id != id) batch.update(d.reference, {'isPrimary': false});
      }
      batch.update(ref, updates);
      await batch.commit();
    } else {
      // Simple update
      await ref.update(updates);
    }

    // Track payment method update
    try {
      await AnalyticsIntegrationHelper.trackPaymentMethodUpdated(
        paymentMethodType: type,
        isPrimary: isPrimary,
        accountProvider: accountProvider,
      );
    } catch (e) {
      AppLogger.instance.e('Failed to track payment method update: $e');
    }
  }

  Future<void> deletePaymentMethod(String id) async {
    final user = _auth.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      throw Exception('User not authenticated');
    }
    final userId = user.phoneNumber!;
    final collection = _collectionFor(userId);
    final docRef = collection.doc(id);

    // Get payment method details before deletion for analytics
    String? paymentMethodType;
    bool? wasPrimary;
    try {
      final doc = await docRef.get();
      if (doc.exists) {
        final data = doc.data();
        paymentMethodType = data?['type'] as String?;
        wasPrimary = data?['isPrimary'] as bool?;
      }
    } catch (e) {
      AppLogger.instance
          .w('Failed to fetch payment method details for analytics: $e');
    }

    await docRef.delete();

    // Track payment method deletion
    if (paymentMethodType != null) {
      try {
        await AnalyticsIntegrationHelper.trackPaymentMethodDeleted(
          paymentMethodType: paymentMethodType,
          wasPrimary: wasPrimary,
        );
      } catch (e) {
        AppLogger.instance.e('Failed to track payment method deletion: $e');
      }
    }
  }

  Stream<List<PaymentMethodModel>> watchMyPaymentMethods() {
    final user = _auth.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      // Return an empty stream if not logged in
      return const Stream<List<PaymentMethodModel>>.empty();
    }
    final userId = user.phoneNumber!;

    return _collectionFor(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PaymentMethodModel.fromFirestore(
                  doc: doc,
                  decrypt: (enc) => StringEncryptionService.decryptData(
                    encryptedData: enc,
                    identifier: userId,
                  ),
                ))
            .toList());
  }

  Future<List<PaymentMethodModel>> fetchMyPaymentMethodsOnce() async {
    final user = _auth.getCurrentUser();
    if (user == null || user.phoneNumber == null) {
      throw Exception('User not authenticated');
    }
    final userId = user.phoneNumber!;
    final snapshot = await _collectionFor(userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => PaymentMethodModel.fromFirestore(
              doc: doc,
              decrypt: (enc) => StringEncryptionService.decryptData(
                encryptedData: enc,
                identifier: userId,
              ),
            ))
        .toList();
  }

  /// Validates a mobile number for a specific payment type
  static bool validateMobileNumber(String mobileNumber, String dialCode) {
    return PhoneNumberService.isValidPhoneNumber(mobileNumber, dialCode);
  }

  /// Formats a mobile number for display
  static String formatMobileNumber(String mobileNumber, String dialCode) {
    return PhoneNumberService.formatForDisplay(mobileNumber, dialCode);
  }
}
