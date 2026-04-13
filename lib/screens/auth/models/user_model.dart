import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String HDID;
  final String username;
  final EmailModel email;
  final PhoneNoModel phone;
  final NameModel name;
  final int points;
  final String status;
  final AddressModel? address;
  final BioModel? bio;
  final DobModel? dob;
  final int? messageCount;
  final int? callMinutes;
  final ProfileImageModel? profileImage;
  final GenderModel? gender;
  final bool subscriptionStatus;
  final Timestamp createdAt;
  final SubscriptionPlanModel? subscriptionPlan;
  final ContactRequestPermission contactRequestPermission;
  // Add MFA fields
  final bool mfaEnabled;
  final List<String> mfaFactors; // List of enrolled factors ['sms']

  UserModel({
    required this.HDID,
    required this.status,
    required this.username,
    required this.subscriptionPlan,
    required this.email,
    required this.phone,
    required this.name,
    required this.subscriptionStatus,
    required this.address,
    required this.bio,
    required this.dob,
    required this.profileImage,
    required this.gender,
    required this.createdAt,
    required this.points,
    required this.messageCount,
    required this.callMinutes,
    required this.contactRequestPermission,
    // Add MFA parameters
    this.mfaEnabled = false,
    this.mfaFactors = const [],
  });

  static UserModel fromJson(Map<String, dynamic> json) {
    final String identifier = AuthService().getCurrentUser()!.phoneNumber!;
    return UserModel(
      HDID: json['HDID'] as String,
      messageCount:
          json['messageCount'] != null ? json['messageCount'] as int : null,
      callMinutes:
          json['callMinutes'] != null ? json['callMinutes'] as int : null,
      status: json['status'] as String,
      subscriptionPlan: json['subscriptionPlan'] != null
          ? SubscriptionPlanModel.fromJson(
              json['subscriptionPlan'] as Map<String, dynamic>)
          : null,
      points: json['points'] as int,
      subscriptionStatus: json['subscriptionStatus'] as bool,
      username: json['username'] as String,
      email: EmailModel.fromJson(
          json: json['email'] as Map<String, dynamic>, identifier: identifier),
      phone: PhoneNoModel.fromJson(
          json: json['phone'] as Map<String, dynamic>, identifier: identifier),
      name: NameModel.fromJson(
          json: json['name'] as Map<String, dynamic>, identifier: identifier),
      address: json['address'] != null
          ? AddressModel.fromJson(
              json: json['address'] as Map<String, dynamic>,
              identifier: identifier)
          : null,
      bio: json['bio'] != null
          ? BioModel.fromJson(
              json: json['bio'] as Map<String, dynamic>, identifier: identifier)
          : null,
      dob: json['dob'] != null
          ? DobModel.fromJson(
              json: json['dob'] as Map<String, dynamic>, identifier: identifier)
          : null,
      profileImage: json['profileImage'] != null
          ? ProfileImageModel.fromJson(
              json: json['profileImage'] as Map<String, dynamic>,
              identifier: identifier)
          : null,
      gender: json['gender'] != null
          ? GenderModel.fromJson(
              json: json['gender'] as Map<String, dynamic>,
              identifier: identifier)
          : null,
      createdAt: json['createdAt'] as Timestamp,
      contactRequestPermission: json['contactRequestPermission'] != null
          ? contactRequestPermissionFromString(
              json['contactRequestPermission'] as String)
          : ContactRequestPermission.all, // Default to all users
      // Add MFA parsing
      mfaEnabled: json['mfaEnabled'] as bool? ?? false,
      mfaFactors: json['mfaFactors'] != null
          ? List<String>.from(json['mfaFactors'] as List)
          : [],
    );
  }
}
