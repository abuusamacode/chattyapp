import 'package:cloud_firestore/cloud_firestore.dart';

class WithdrawalHistoryModel {
  final String requestId;
  final String methodType;
  final String? methodProvider;
  final String? maskedDisplay;
  final String? encAccountNumber;
  final String? encHolderName;
  final String? encMobileNumber;
  final String? encMobileDialCode;
  final String? encEmail;
  final int points;
  final double amountUsd;
  final String
      status; // pending | processing | approved | rejected | failed | cancelled
  final Timestamp createdAt;

  WithdrawalHistoryModel({
    required this.requestId,
    required this.methodType,
    required this.methodProvider,
    required this.maskedDisplay,
    required this.encAccountNumber,
    required this.encHolderName,
    required this.encMobileNumber,
    required this.encMobileDialCode,
    required this.encEmail,
    required this.points,
    required this.amountUsd,
    required this.status,
    required this.createdAt,
  });

  factory WithdrawalHistoryModel.fromJson(Map<String, dynamic> json) {
    return WithdrawalHistoryModel(
      requestId: json['requestId'] as String,
      methodType: json['methodType'] as String? ?? 'unknown',
      methodProvider: json['methodProvider'] as String?,
      maskedDisplay: json['maskedDisplay'] as String?,
      encAccountNumber: json['encAccountNumber'] as String?,
      encHolderName: json['encHolderName'] as String?,
      encMobileNumber: json['encMobileNumber'] as String?,
      encMobileDialCode: json['encMobileDialCode'] as String?,
      encEmail: json['encEmail'] as String?,
      points: (json['points'] as num).toInt(),
      amountUsd: (json['amountUsd'] as num).toDouble(),
      status: json['status'] as String? ?? 'pending',
      createdAt: json['createdAt'] as Timestamp,
    );
  }
}
