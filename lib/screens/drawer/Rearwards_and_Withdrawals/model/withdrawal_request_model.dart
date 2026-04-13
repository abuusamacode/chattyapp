import 'package:cloud_firestore/cloud_firestore.dart';

enum WithdrawalStatus {
  pending,
  processing,
  approved,
  rejected,
  failed,
  cancelled
}

class WithdrawalRequestModel {
  final String requestId;
  final String userId; // phone number
  final String methodId;
  final String methodType; // debitCard | jazzCash | easyPaisa | paypal
  final String? methodProvider; // visa/mastercard for cards (plain)

  // Encrypted sensitive fields
  final String? encAccountNumber;
  final String? encHolderName;
  final String? encMobileNumber;
  final String? encMobileDialCode;
  final String? encEmail;

  // Optional masked display for UI
  final String? maskedDisplay;

  final int points; // points requested to withdraw
  final double amountUsd; // converted amount in USD
  final WithdrawalStatus status;
  final String? transactionId; // set when processed
  final String? adminNote;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  WithdrawalRequestModel({
    required this.requestId,
    required this.userId,
    required this.methodId,
    required this.methodType,
    required this.methodProvider,
    required this.encAccountNumber,
    required this.encHolderName,
    required this.encMobileNumber,
    required this.encMobileDialCode,
    required this.encEmail,
    required this.maskedDisplay,
    required this.points,
    required this.amountUsd,
    required this.status,
    required this.transactionId,
    required this.adminNote,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'requestId': requestId,
        'userId': userId,
        'methodId': methodId,
        'methodType': methodType,
        'methodProvider': methodProvider,
        'encAccountNumber': encAccountNumber,
        'encHolderName': encHolderName,
        'encMobileNumber': encMobileNumber,
        'encMobileDialCode': encMobileDialCode,
        'encEmail': encEmail,
        'maskedDisplay': maskedDisplay,
        'points': points,
        'amountUsd': amountUsd,
        'status': status.name,
        'transactionId': transactionId,
        'adminNote': adminNote,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  static WithdrawalRequestModel fromJson(Map<String, dynamic> json) {
    return WithdrawalRequestModel(
      requestId: json['requestId'] as String,
      userId: json['userId'] as String,
      methodId: json['methodId'] as String,
      methodType: json['methodType'] as String,
      methodProvider: json['methodProvider'] as String?,
      encAccountNumber: json['encAccountNumber'] as String?,
      encHolderName: json['encHolderName'] as String?,
      encMobileNumber: json['encMobileNumber'] as String?,
      encMobileDialCode: json['encMobileDialCode'] as String?,
      encEmail: json['encEmail'] as String?,
      maskedDisplay: json['maskedDisplay'] as String?,
      points: (json['points'] as num).toInt(),
      amountUsd: (json['amountUsd'] as num).toDouble(),
      status: WithdrawalStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'pending'),
        orElse: () => WithdrawalStatus.pending,
      ),
      transactionId: json['transactionId'] as String?,
      adminNote: json['adminNote'] as String?,
      createdAt: json['createdAt'] as Timestamp,
      updatedAt: json['updatedAt'] as Timestamp,
    );
  }
}
