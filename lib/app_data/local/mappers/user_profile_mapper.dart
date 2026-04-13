import 'dart:io';
import 'dart:convert';
import 'package:chattik/screens/payments/subscription/model/subscription_model.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/auth/models/user_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../service/encryption/strings_encryption_service.dart';
import '../../local/isar_models/local_user_profile.dart';
import '../../../local_database/drift/app_drift_database.dart' as drift_db;

/// Map LocalUserProfile (Isar mirror) -> UserModel (UI)
UserModel toUserModelFromLocal(LocalUserProfile lup,
    {required String identifier}) {
  final emailModel = lup.emailEncrypted != null
      ? EmailModel(
          email: StringEncryptionService.decryptData(
            encryptedData: lup.emailEncrypted!,
            identifier: identifier,
          ),
          privacy: lup.emailPrivacy != null
              ? privacyLevelFromString(lup.emailPrivacy!)
              : PrivacyLevel.private,
          isVerified: lup.emailIsVerified ?? false,
          canFind: lup.emailCanFind ?? false,
        )
      : EmailModel(
          email: '',
          privacy: PrivacyLevel.private,
          isVerified: false,
          canFind: false);

  final phoneModel = PhoneNoModel(
    number: lup.phoneNumber ?? '',
    dialCode: lup.phoneDialCode ?? '',
    canFind: lup.phoneCanFind ?? false,
  );

  final nameModel = NameModel(
    name: lup.fullName ?? lup.name ?? identifier,
    privacy: lup.namePrivacy != null
        ? privacyLevelFromString(lup.namePrivacy!)
        : PrivacyLevel.public,
  );

  final addressModel = lup.addressEncrypted != null
      ? AddressModel(
          address: StringEncryptionService.decryptData(
            encryptedData: lup.addressEncrypted!,
            identifier: identifier,
          ),
          privacy: lup.addressPrivacy != null
              ? privacyLevelFromString(lup.addressPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  final bioModel = lup.bioEncrypted != null
      ? BioModel(
          bio: StringEncryptionService.decryptData(
            encryptedData: lup.bioEncrypted!,
            identifier: identifier,
          ),
          privacy: lup.bioPrivacy != null
              ? privacyLevelFromString(lup.bioPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  final dobModel = lup.dobEncrypted != null
      ? DobModel(
          dob: StringEncryptionService.decryptData(
            encryptedData: lup.dobEncrypted!,
            identifier: identifier,
          ),
          privacy: lup.dobPrivacy != null
              ? privacyLevelFromString(lup.dobPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  // ProfileImageModel resolution is async in current app; keep null for offline-first header

  SubscriptionPlanModel? plan;
  try {
    if (lup.subscriptionPlanJson != null &&
        lup.subscriptionPlanJson!.isNotEmpty) {
      final Map<String, dynamic> decoded =
          jsonDecode(lup.subscriptionPlanJson!);
      plan =
          SubscriptionPlanModel.fromJson(decoded, id: decoded['id'] as String?);
    }
  } catch (_) {
    plan = null;
  }

  return UserModel(
    HDID: lup.userId,
    status: lup.status ?? 'active',
    username: lup.username ?? identifier,
    subscriptionPlan: plan,
    email: emailModel,
    phone: phoneModel,
    name: nameModel,
    subscriptionStatus: lup.subscriptionStatus ?? true,
    address: addressModel,
    bio: bioModel,
    dob: dobModel,
    profileImage: ProfileImageModel(
      image: () async {
        try {
          if (lup.profileImageLocalPath != null) {
            final f = File(lup.profileImageLocalPath!);
            if (await f.exists()) return f;
          }
        } catch (_) {}
        return null;
      }(),
      privacy: lup.profileImagePrivacy != null
          ? privacyLevelFromString(lup.profileImagePrivacy!)
          : PrivacyLevel.private,
    ),
    gender: lup.gender != null
        ? GenderModel(gender: lup.gender!, privacy: PrivacyLevel.public)
        : null,
    createdAt: Timestamp.fromDate(lup.createdAt ?? DateTime.now()),
    points: lup.points ?? 0,
    messageCount: lup.messageCount,
    callMinutes: lup.callMinutes,
    contactRequestPermission: lup.contactRequestPermission != null
        ? contactRequestPermissionFromString(lup.contactRequestPermission!)
        : ContactRequestPermission.all,
    mfaEnabled: lup.mfaEnabled ?? false,
    mfaFactors: lup.mfaFactors ?? const [],
  );
}

ContactUserModel toContactUserModelFromLocal(LocalUserProfile lup,
    {required String identifier}) {
  final emailModel = lup.emailEncrypted != null
      ? EmailModel(
          email: StringEncryptionService.decryptData(
            encryptedData: lup.emailEncrypted!,
            identifier: identifier,
          ),
          privacy: lup.emailPrivacy != null
              ? privacyLevelFromString(lup.emailPrivacy!)
              : PrivacyLevel.private,
          isVerified: lup.emailIsVerified ?? false,
          canFind: lup.emailCanFind ?? false,
        )
      : EmailModel(
          email: '',
          privacy: PrivacyLevel.private,
          isVerified: false,
          canFind: false);

  final phoneModel = PhoneNoModel(
    number: lup.phoneNumber ?? '',
    dialCode: lup.phoneDialCode ?? '',
    canFind: lup.phoneCanFind ?? false,
  );

  final nameModel = NameModel(
    name: lup.fullName ?? lup.name ?? identifier,
    privacy: lup.namePrivacy != null
        ? privacyLevelFromString(lup.namePrivacy!)
        : PrivacyLevel.public,
  );

  final addressModel = lup.addressEncrypted != null
      ? AddressModel(
          address: StringEncryptionService.decryptData(
            encryptedData: lup.addressEncrypted!,
            identifier: identifier,
          ),
          privacy: lup.addressPrivacy != null
              ? privacyLevelFromString(lup.addressPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  final bioModel = lup.bioEncrypted != null
      ? BioModel(
          bio: StringEncryptionService.decryptData(
            encryptedData: lup.bioEncrypted!,
            identifier: identifier,
          ),
          privacy: lup.bioPrivacy != null
              ? privacyLevelFromString(lup.bioPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  final dobModel = lup.dobEncrypted != null
      ? DobModel(
          dob: StringEncryptionService.decryptData(
            encryptedData: lup.dobEncrypted!,
            identifier: identifier,
          ),
          privacy: lup.dobPrivacy != null
              ? privacyLevelFromString(lup.dobPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  // ProfileImageModel resolution is async in current app; keep null for offline-first header
  return ContactUserModel(
    username: lup.username ?? identifier,
    email: emailModel,
    phone: phoneModel,
    name: nameModel,
    address: addressModel,
    bio: bioModel,
    dob: dobModel,
    profileImage: ProfileImageModel(
      image: () async {
        try {
          if (lup.profileImageLocalPath != null) {
            final f = File(lup.profileImageLocalPath!);
            if (await f.exists()) return f;
          }
        } catch (_) {}
        return null;
      }(),
      privacy: lup.profileImagePrivacy != null
          ? privacyLevelFromString(lup.profileImagePrivacy!)
          : PrivacyLevel.private,
    ),
    gender: lup.gender != null
        ? GenderModel(gender: lup.gender!, privacy: PrivacyLevel.public)
        : null,
    points: lup.points ?? 0,
  );
}

/// Map Drift LocalUserProfile directly to ContactUserModel
/// This is the future-proof version that doesn't require Isar models
ContactUserModel toContactUserModelFromDrift(
    drift_db.LocalUserProfile driftProfile,
    {required String identifier}) {
  final emailModel = driftProfile.emailEncrypted != null
      ? EmailModel(
          email: StringEncryptionService.decryptData(
            encryptedData: driftProfile.emailEncrypted!,
            identifier: identifier,
          ),
          privacy: driftProfile.emailPrivacy != null
              ? privacyLevelFromString(driftProfile.emailPrivacy!)
              : PrivacyLevel.private,
          isVerified: driftProfile.emailIsVerified ?? false,
          canFind: driftProfile.emailCanFind ?? false,
        )
      : EmailModel(
          email: '',
          privacy: PrivacyLevel.private,
          isVerified: false,
          canFind: false);

  final phoneModel = PhoneNoModel(
    number: driftProfile.phoneNumber ?? '',
    dialCode: driftProfile.phoneDialCode ?? '',
    canFind: driftProfile.phoneCanFind ?? false,
  );

  final nameModel = NameModel(
    name: driftProfile.fullName ?? driftProfile.name ?? identifier,
    privacy: driftProfile.namePrivacy != null
        ? privacyLevelFromString(driftProfile.namePrivacy!)
        : PrivacyLevel.public,
  );

  final addressModel = driftProfile.addressEncrypted != null
      ? AddressModel(
          address: StringEncryptionService.decryptData(
            encryptedData: driftProfile.addressEncrypted!,
            identifier: identifier,
          ),
          privacy: driftProfile.addressPrivacy != null
              ? privacyLevelFromString(driftProfile.addressPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  final bioModel = driftProfile.bioEncrypted != null
      ? BioModel(
          bio: StringEncryptionService.decryptData(
            encryptedData: driftProfile.bioEncrypted!,
            identifier: identifier,
          ),
          privacy: driftProfile.bioPrivacy != null
              ? privacyLevelFromString(driftProfile.bioPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  final dobModel = driftProfile.dobEncrypted != null
      ? DobModel(
          dob: StringEncryptionService.decryptData(
            encryptedData: driftProfile.dobEncrypted!,
            identifier: identifier,
          ),
          privacy: driftProfile.dobPrivacy != null
              ? privacyLevelFromString(driftProfile.dobPrivacy!)
              : PrivacyLevel.private,
        )
      : null;

  return ContactUserModel(
    username: driftProfile.username ?? identifier,
    email: emailModel,
    phone: phoneModel,
    name: nameModel,
    address: addressModel,
    bio: bioModel,
    dob: dobModel,
    profileImage: ProfileImageModel(
      image: () async {
        try {
          if (driftProfile.profileImageLocalPath != null) {
            final f = File(driftProfile.profileImageLocalPath!);
            if (await f.exists()) return f;
          }
        } catch (_) {}
        return null;
      }(),
      privacy: driftProfile.profileImagePrivacy != null
          ? privacyLevelFromString(driftProfile.profileImagePrivacy!)
          : PrivacyLevel.private,
    ),
    gender: driftProfile.gender != null
        ? GenderModel(
            gender: driftProfile.gender!, privacy: PrivacyLevel.public)
        : null,
    points: driftProfile.points ?? 0,
  );
}
