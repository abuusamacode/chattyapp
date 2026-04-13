import 'dart:convert';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/auth/models/user_model.dart';
import 'package:drift/drift.dart' show Value;
import '../../../local_database/drift/app_drift_database.dart' as drift_db;

// Drift-compatible LocalUserProfile (no Isar annotations)
class LocalUserProfile {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  late String userId; // uid or phoneNumber used as key in Firestore

  String? name;
  String? bio;
  String? avatarUrl;

  // Presence
  bool online = false;
  DateTime? lastSeen;

  // Versioning for conflict resolution
  int profileVersion = 0;
  DateTime updatedAt = DateTime.now();
  DateTime? lastSyncedAt;

  // --- Begin additive fields to mirror Firestore Users document ---
  // Identity & status
  String? username;
  String? status; // e.g., 'active'
  int? points;
  DateTime? createdAt;
  int? messageCount;
  int? callMinutes;

  // Email (encrypted upstream; we store values as-is, UI layer handles decrypt)
  String? emailEncrypted; // Maps to email.email
  String? emailPrivacy; // 'Public' | 'Private' | 'Contacts'
  bool? emailIsVerified;
  bool? emailCanFind;

  // Phone
  String? phoneNumber; // number
  String? phoneDialCode; // dialCode
  bool? phoneCanFind;

  // Name (string + privacy)
  String? fullName;
  String? namePrivacy;

  // Address / Bio / DOB with privacy
  String? addressEncrypted;
  String? addressPrivacy;
  String? bioEncrypted;
  String? bioPrivacy;
  String? dobEncrypted;
  String? dobPrivacy;

  // Profile image (download url or encrypted parts) + privacy
  String? profileImageUrl;
  String? profileImageIv;
  String? profileImagePrivacy;
  String? profileImageLocalPath; // Local path to cached decrypted profile image

  // Gender
  String? gender;

  // Subscription
  bool? subscriptionStatus;
  String? subscriptionPlanJson; // raw JSON string for plan

  // Contact request permission
  String? contactRequestPermission; // 'all' | 'friends_of_friends'

  // MFA
  bool? mfaEnabled;
  List<String>? mfaFactors; // e.g., ['sms']
  // --- End additive fields ---

  // Factory: build from UserModel (UI model mirrors Firestore)
  static LocalUserProfile fromUserModel({
    required String userId,
    required UserModel user, // UserModel
    required String identifier,
  }) {
    final lup = LocalUserProfile()
      ..userId = userId
      ..updatedAt = DateTime.now();

    // Legacy fields for backward compatibility
    lup.name = user.name.name;
    lup.bio = user.bio?.bio;
    lup.avatarUrl = null; // prefer profileImageUrl below

    // Mirror fields
    lup.username = user.username;
    lup.status = user.status;
    lup.points = user.points;
    lup.createdAt = user.createdAt.toDate();
    lup.messageCount = user.messageCount;
    lup.callMinutes = user.callMinutes;

    // Email
    lup.emailEncrypted = user.email.toJson(identifier)['email'];
    lup.emailPrivacy = privacyLevelToString(user.email.privacy);
    lup.emailIsVerified = user.email.isVerified;
    lup.emailCanFind = user.email.canFind;

    // Phone
    lup.phoneNumber = user.phone.number;
    lup.phoneDialCode = user.phone.dialCode;
    lup.phoneCanFind = user.phone.canFind;

    // Name
    lup.fullName = user.name.name;
    lup.namePrivacy = privacyLevelToString(user.name.privacy);

    // Address / Bio / Dob
    lup.addressEncrypted = user.address?.toJson(identifier)['address'];
    lup.addressPrivacy = user.address?.privacy != null
        ? privacyLevelToString(user.address!.privacy)
        : null;
    lup.bioEncrypted = user.bio?.toJson(identifier)['bio'];
    lup.bioPrivacy = user.bio?.privacy != null
        ? privacyLevelToString(user.bio!.privacy)
        : null;
    lup.dobEncrypted = user.dob?.toJson(identifier)['dob'];
    lup.dobPrivacy = user.dob?.privacy != null
        ? privacyLevelToString(user.dob!.privacy)
        : null;

    // Profile image
    lup.profileImageUrl =
        null; // upstream stores encrypted url/iv; path resolved elsewhere
    lup.profileImageIv = null;
    lup.profileImagePrivacy = user.profileImage?.privacy != null
        ? privacyLevelToString(user.profileImage!.privacy)
        : null;

    // Gender
    lup.gender = user.gender?.gender;

    // Subscription
    lup.subscriptionStatus = user.subscriptionStatus;
    lup.subscriptionPlanJson = user.subscriptionPlan?.toJsonString();

    // Contact request permission
    lup.contactRequestPermission =
        contactRequestPermissionToString(user.contactRequestPermission);

    // MFA
    lup.mfaEnabled = user.mfaEnabled;
    lup.mfaFactors = user.mfaFactors;

    return lup;
  }

  // Mapper to UI UserModel (keeps existing UI expectations)
  // Implemented in service layer to avoid tight coupling here.

  /// Convert from Drift row to Isar model (for backward compatibility)
  static LocalUserProfile fromDriftRow(drift_db.LocalUserProfile row) {
    final profile = LocalUserProfile()
      ..isarId = row.isarId
      ..userId = row.userId
      ..name = row.name
      ..bio = row.bio
      ..avatarUrl = row.avatarUrl
      ..online = row.online
      ..lastSeen = row.lastSeen
      ..profileVersion = row.profileVersion
      ..updatedAt = row.updatedAt
      ..lastSyncedAt = row.lastSyncedAt
      ..username = row.username
      ..status = row.status
      ..points = row.points
      ..createdAt = row.createdAt
      ..messageCount = row.messageCount
      ..callMinutes = row.callMinutes
      ..emailEncrypted = row.emailEncrypted
      ..emailPrivacy = row.emailPrivacy
      ..emailIsVerified = row.emailIsVerified
      ..emailCanFind = row.emailCanFind
      ..phoneNumber = row.phoneNumber
      ..phoneDialCode = row.phoneDialCode
      ..phoneCanFind = row.phoneCanFind
      ..fullName = row.fullName
      ..namePrivacy = row.namePrivacy
      ..addressEncrypted = row.addressEncrypted
      ..addressPrivacy = row.addressPrivacy
      ..bioEncrypted = row.bioEncrypted
      ..bioPrivacy = row.bioPrivacy
      ..dobEncrypted = row.dobEncrypted
      ..dobPrivacy = row.dobPrivacy
      ..profileImageUrl = row.profileImageUrl
      ..profileImageIv = row.profileImageIv
      ..profileImagePrivacy = row.profileImagePrivacy
      ..profileImageLocalPath = row.profileImageLocalPath
      ..gender = row.gender
      ..subscriptionStatus = row.subscriptionStatus
      ..subscriptionPlanJson = row.subscriptionPlanJson
      ..contactRequestPermission = row.contactRequestPermission
      ..mfaEnabled = row.mfaEnabled;

    // Parse mfaFactors from JSON
    if (row.mfaFactorsJson != null) {
      try {
        profile.mfaFactors = (jsonDecode(row.mfaFactorsJson!) as List<dynamic>)
            .map((e) => e.toString())
            .toList();
      } catch (_) {
        profile.mfaFactors = null;
      }
    } else {
      profile.mfaFactors = null;
    }

    return profile;
  }

  /// Convert to Drift companion for insert/update
  drift_db.LocalUserProfilesCompanion toDriftCompanion() {
    return drift_db.LocalUserProfilesCompanion(
      isarId: isarId != null ? Value(isarId!) : const Value.absent(),
      userId: Value(userId),
      name: name != null ? Value(name) : const Value.absent(),
      bio: bio != null ? Value(bio) : const Value.absent(),
      avatarUrl: avatarUrl != null ? Value(avatarUrl) : const Value.absent(),
      online: Value(online),
      lastSeen: lastSeen != null ? Value(lastSeen) : const Value.absent(),
      profileVersion: Value(profileVersion),
      updatedAt: Value(updatedAt),
      lastSyncedAt:
          lastSyncedAt != null ? Value(lastSyncedAt) : const Value.absent(),
      username: username != null ? Value(username) : const Value.absent(),
      status: status != null ? Value(status) : const Value.absent(),
      points: points != null ? Value(points) : const Value.absent(),
      createdAt: createdAt != null ? Value(createdAt) : const Value.absent(),
      messageCount:
          messageCount != null ? Value(messageCount) : const Value.absent(),
      callMinutes:
          callMinutes != null ? Value(callMinutes) : const Value.absent(),
      emailEncrypted:
          emailEncrypted != null ? Value(emailEncrypted) : const Value.absent(),
      emailPrivacy:
          emailPrivacy != null ? Value(emailPrivacy) : const Value.absent(),
      emailIsVerified: emailIsVerified != null
          ? Value(emailIsVerified)
          : const Value.absent(),
      emailCanFind:
          emailCanFind != null ? Value(emailCanFind) : const Value.absent(),
      phoneNumber:
          phoneNumber != null ? Value(phoneNumber) : const Value.absent(),
      phoneDialCode:
          phoneDialCode != null ? Value(phoneDialCode) : const Value.absent(),
      phoneCanFind:
          phoneCanFind != null ? Value(phoneCanFind) : const Value.absent(),
      fullName: fullName != null ? Value(fullName) : const Value.absent(),
      namePrivacy:
          namePrivacy != null ? Value(namePrivacy) : const Value.absent(),
      addressEncrypted: addressEncrypted != null
          ? Value(addressEncrypted)
          : const Value.absent(),
      addressPrivacy:
          addressPrivacy != null ? Value(addressPrivacy) : const Value.absent(),
      bioEncrypted:
          bioEncrypted != null ? Value(bioEncrypted) : const Value.absent(),
      bioPrivacy: bioPrivacy != null ? Value(bioPrivacy) : const Value.absent(),
      dobEncrypted:
          dobEncrypted != null ? Value(dobEncrypted) : const Value.absent(),
      dobPrivacy: dobPrivacy != null ? Value(dobPrivacy) : const Value.absent(),
      profileImageUrl: profileImageUrl != null
          ? Value(profileImageUrl)
          : const Value.absent(),
      profileImageIv:
          profileImageIv != null ? Value(profileImageIv) : const Value.absent(),
      profileImagePrivacy: profileImagePrivacy != null
          ? Value(profileImagePrivacy)
          : const Value.absent(),
      profileImageLocalPath: profileImageLocalPath != null
          ? Value(profileImageLocalPath)
          : const Value.absent(),
      gender: gender != null ? Value(gender) : const Value.absent(),
      subscriptionStatus: subscriptionStatus != null
          ? Value(subscriptionStatus)
          : const Value.absent(),
      subscriptionPlanJson: subscriptionPlanJson != null
          ? Value(subscriptionPlanJson)
          : const Value.absent(),
      contactRequestPermission: contactRequestPermission != null
          ? Value(contactRequestPermission)
          : const Value.absent(),
      mfaEnabled: mfaEnabled != null ? Value(mfaEnabled) : const Value.absent(),
      mfaFactorsJson: mfaFactors != null
          ? Value(jsonEncode(mfaFactors))
          : const Value.absent(),
    );
  }
}
