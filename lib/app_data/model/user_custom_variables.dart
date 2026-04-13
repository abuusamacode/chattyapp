import 'dart:io';
import 'package:chattik/app_data/service/encryption/media_encryption_service.dart';
import '../service/encryption/strings_encryption_service.dart';
import '../../local_database/local_database_helper.dart';
import '../local/isar_models/local_user_profile.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';

enum PrivacyLevel {
  public,
  private,
  contacts,
}

PrivacyLevel privacyLevelFromString(String value) {
  // Handle both the enum toString() format and the proper string format
  final cleanValue = value
      .toLowerCase()
      .replaceAll('privacylevel.', '') // Remove enum prefix if present
      .trim();

  switch (cleanValue) {
    case 'public':
      return PrivacyLevel.public;
    case 'private':
      return PrivacyLevel.private;
    case 'contacts':
      return PrivacyLevel.contacts;
    default:
      // Log the unknown value and provide a safe fallback
      print('Warning: Unknown privacy level "$value", defaulting to private');
      return PrivacyLevel.private;
  }
}

String privacyLevelToString(PrivacyLevel level) {
  switch (level) {
    case PrivacyLevel.public:
      return 'Public';
    case PrivacyLevel.private:
      return 'Private';
    case PrivacyLevel.contacts:
      return 'Contacts';
  }
}

class AddressModel {
  final String address;
  final PrivacyLevel privacy;

  AddressModel({
    required this.address,
    required this.privacy,
  });

  static AddressModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final decryptedAddress = StringEncryptionService.decryptData(
      encryptedData: json['address'] as String,
      identifier: identifier,
    );
    return AddressModel(
      address: decryptedAddress,
      privacy: privacyLevelFromString(json['privacy'] as String),
    );
  }

  Map<String, dynamic> toJson(String identifier) {
    return {
      'address': StringEncryptionService.encryptData(
        data: address,
        identifier: identifier,
      ),
      'privacy': privacyLevelToString(privacy),
    };
  }
}

class BioModel {
  final String bio;
  final PrivacyLevel privacy;

  BioModel({
    required this.bio,
    required this.privacy,
  });

  static BioModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final decryptedBio = StringEncryptionService.decryptData(
      encryptedData: json['bio'] as String,
      identifier: identifier,
    );
    return BioModel(
      bio: decryptedBio,
      privacy: privacyLevelFromString(json['privacy'] as String),
    );
  }

  Map<String, dynamic> toJson(String identifier) {
    return {
      'bio': StringEncryptionService.encryptData(
        data: bio,
        identifier: identifier,
      ),
      'privacy': privacyLevelToString(privacy),
    };
  }
}

class DobModel {
  final String dob;
  final PrivacyLevel privacy;

  DobModel({
    required this.dob,
    required this.privacy,
  });

  static DobModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final decryptedDob = StringEncryptionService.decryptData(
      encryptedData: json['dob'] as String,
      identifier: identifier,
    );
    return DobModel(
      dob: decryptedDob,
      privacy: privacyLevelFromString(json['privacy'] as String),
    );
  }

  Map<String, dynamic> toJson(String identifier) {
    return {
      'dob': StringEncryptionService.encryptData(
        data: dob,
        identifier: identifier,
      ),
      'privacy': privacyLevelToString(privacy),
    };
  }
}

class EmailModel {
  final String email;
  final PrivacyLevel privacy;
  final bool isVerified;
  final bool canFind;

  EmailModel({
    required this.email,
    required this.privacy,
    required this.isVerified,
    required this.canFind,
  });

  static EmailModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final decryptedEmail = StringEncryptionService.decryptData(
      encryptedData: json['email'] as String,
      identifier: identifier,
    );
    return EmailModel(
      email: decryptedEmail,
      privacy: privacyLevelFromString(json['privacy'] as String),
      isVerified: json['isVerified'] as bool,
      canFind: json['canFind'] as bool,
    );
  }

  Map<String, dynamic> toJson(String identifier) {
    return {
      'email': StringEncryptionService.encryptData(
        data: email,
        identifier: identifier,
      ),
      'privacy': privacyLevelToString(privacy),
      'isVerified': isVerified,
      'canFind': canFind,
    };
  }
}

class GenderModel {
  final String gender;
  final PrivacyLevel privacy;

  GenderModel({
    required this.gender,
    required this.privacy,
  });

  static GenderModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final decryptedGender = StringEncryptionService.decryptData(
      encryptedData: json['gender'] as String,
      identifier: identifier,
    );
    return GenderModel(
      gender: decryptedGender,
      privacy: privacyLevelFromString(json['privacy'] as String),
    );
  }
}

class NameModel {
  final String name;
  final PrivacyLevel privacy;

  NameModel({
    required this.name,
    required this.privacy,
  });

  static NameModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final decryptedName = StringEncryptionService.decryptData(
      encryptedData: json['name'] as String,
      identifier: identifier,
    );
    return NameModel(
      name: decryptedName,
      privacy: privacyLevelFromString(json['privacy'] as String),
    );
  }
}

class PhoneNoModel {
  final String number;
  final String dialCode;
  final bool canFind;

  PhoneNoModel({
    required this.number,
    required this.dialCode,
    required this.canFind,
  });

  String get completePhoneNo => "$dialCode$number";

  PhoneNoModel copyWith({
    String? number,
    String? dialCode,
  }) {
    return PhoneNoModel(
      number: number ?? this.number,
      dialCode: dialCode ?? this.dialCode,
      canFind: canFind,
    );
  }

  static PhoneNoModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final decryptedNumber = StringEncryptionService.decryptData(
      encryptedData: json['number'] as String,
      identifier: identifier,
    );
    final decryptedDialCode = StringEncryptionService.decryptData(
      encryptedData: json['dialCode'] as String,
      identifier: identifier,
    );
    return PhoneNoModel(
      number: decryptedNumber,
      dialCode: decryptedDialCode,
      canFind: json['canFind'] as bool,
    );
  }

  Map<String, dynamic> toJson(String identifier) {
    return {
      'number': StringEncryptionService.encryptData(
        data: number,
        identifier: identifier,
      ),
      'dialCode': StringEncryptionService.encryptData(
        data: dialCode,
        identifier: identifier,
      ),
      'canFind': canFind,
    };
  }
}

class ProfileImageModel {
  final Future<File?>? image;
  final PrivacyLevel privacy;

  ProfileImageModel({
    required this.image,
    required this.privacy,
  });

  static ProfileImageModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    // Build a single Future<File?> that will either return a cached file
    // (if present) or download/decrypt and then persist the local path.
    final Future<File?> imageFuture = () async {
      try {
        final db = LocalDatabaseHelper.database;
        final driftRow =
            await db.localUserProfileDao.getProfileById(identifier);
        if (driftRow == null) {
          // If profile doesn't exist, still try to decrypt and return file
          if (json['url'] == null || json['iv'] == null) return null;
          return await MediaEncryptionService().decryptFromDownloadUrl(
            downloadUrl: json['url'] as String,
            identifier: identifier,
            ivBase64: json['iv'] as String,
          );
        }

        final profile = LocalUserProfile.fromDriftRow(driftRow);

        // If cached local path exists and file is present, return it
        if (profile.profileImageLocalPath != null) {
          final cached = File(profile.profileImageLocalPath!);
          if (await cached.exists()) return cached;
        }

        // No valid cache; if there's no remote data, return null
        if (json['url'] == null || json['iv'] == null) return null;

        // Otherwise, download & decrypt
        final file = await MediaEncryptionService().decryptFromDownloadUrl(
          downloadUrl: json['url'] as String,
          identifier: identifier,
          ivBase64: json['iv'] as String,
        );

        // Persist path for future cold starts
        if (file != null) {
          try {
            // Update profile with new image path
            profile.profileImageLocalPath = file.path;
            profile.updatedAt = DateTime.now();
            final companion = profile.toDriftCompanion();
            await db.localUserProfileDao.updateProfile(companion);
          } catch (_) {
            // ignore persistence errors
          }
        }

        return file;
      } catch (e) {
        // Any unexpected error - return null (non-fatal)
        return null;
      }
    }();

    return ProfileImageModel(
      image: imageFuture,
      privacy: privacyLevelFromString(json['privacy'] as String),
    );
  }

  // return downlod imageurl if it exists, otherwise return null
  Future<String?> get downloadUrl async {
    if (image == null) return null;
    final file = await image;
    return file?.path; // Assuming the path is the download URL
  }
}

enum ContactRequestPermission {
  all,
  friendsOfFriends,
}

extension ContactRequestPermissionExtension on ContactRequestPermission {
  String toShortString() {
    switch (this) {
      case ContactRequestPermission.all:
        return 'all';
      case ContactRequestPermission.friendsOfFriends:
        return 'friends_of_friends';
    }
  }

  static ContactRequestPermission fromString(String permission) {
    switch (permission) {
      case 'all':
        return ContactRequestPermission.all;
      case 'friends_of_friends':
        return ContactRequestPermission.friendsOfFriends;
      default:
        return ContactRequestPermission.all; // Default fallback
    }
  }
}

String contactRequestPermissionToString(ContactRequestPermission permission) {
  return permission.toShortString();
}

ContactRequestPermission contactRequestPermissionFromString(String permission) {
  return ContactRequestPermissionExtension.fromString(permission);
}

class GroupImageModel {
  final Future<File?>? image;
  final PrivacyLevel? privacy;

  GroupImageModel({
    required this.image,
    this.privacy,
  });

  static GroupImageModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final Future<File?> imageFuture = () async {
      try {
        final db = LocalDatabaseHelper.database;
        // For groups, identifier is the groupId; look up the LocalGroupChatRoomModel
        final driftRow =
            await db.localGroupChatRoomsDao.getGroupById(identifier);
        if (driftRow == null) {
          // If group doesn't exist, still try to decrypt and return file
          if (json['downloadUrl'] == null || json['iv'] == null) return null;
          return await MediaEncryptionService().decryptFromDownloadUrl(
            downloadUrl: json['downloadUrl'] as String,
            identifier: identifier,
            ivBase64: json['iv'] as String,
          );
        }

        final group = LocalGroupChatRoomModel.fromDriftRow(driftRow);

        if (group.groupImageLocalPath != null) {
          final cached = File(group.groupImageLocalPath!);
          if (await cached.exists()) return cached;
        }

        if (json['downloadUrl'] == null || json['iv'] == null) return null;

        final file = await MediaEncryptionService().decryptFromDownloadUrl(
          downloadUrl: json['downloadUrl'] as String,
          identifier: identifier,
          ivBase64: json['iv'] as String,
        );

        if (file != null) {
          try {
            // Update group with new image path
            final updatedGroup = group.copyWith(groupImageLocalPath: file.path);
            final companion = updatedGroup.toDriftCompanion();
            await db.localGroupChatRoomsDao.updateGroup(companion);
          } catch (_) {}
        }

        return file;
      } catch (_) {
        return null;
      }
    }();

    return GroupImageModel(
      image: imageFuture,
      privacy: json['privacy'] != null
          ? privacyLevelFromString(json['privacy'] as String)
          : null,
    );
  }
}

class GroupCoverImageModel {
  final Future<File?>? image;
  final PrivacyLevel? privacy;

  GroupCoverImageModel({
    required this.image,
    this.privacy,
  });

  static GroupCoverImageModel fromJson(
      {required Map<String, dynamic> json, required String identifier}) {
    final Future<File?> imageFuture = () async {
      try {
        final db = LocalDatabaseHelper.database;
        final driftRow =
            await db.localGroupChatRoomsDao.getGroupById(identifier);
        if (driftRow == null) {
          // If group doesn't exist, still try to decrypt and return file
          if (json['downloadUrl'] == null || json['iv'] == null) return null;
          return await MediaEncryptionService().decryptFromDownloadUrl(
            downloadUrl: json['downloadUrl'] as String,
            identifier: identifier,
            ivBase64: json['iv'] as String,
          );
        }

        final group = LocalGroupChatRoomModel.fromDriftRow(driftRow);

        if (group.groupImageLocalPath != null) {
          final cached = File(group.groupImageLocalPath!);
          if (await cached.exists()) return cached;
        }

        if (json['downloadUrl'] == null || json['iv'] == null) return null;

        final file = await MediaEncryptionService().decryptFromDownloadUrl(
          downloadUrl: json['downloadUrl'] as String,
          identifier: identifier,
          ivBase64: json['iv'] as String,
        );

        if (file != null) {
          try {
            // Update group with new image path
            final updatedGroup = group.copyWith(groupImageLocalPath: file.path);
            final companion = updatedGroup.toDriftCompanion();
            await db.localGroupChatRoomsDao.updateGroup(companion);
          } catch (_) {}
        }

        return file;
      } catch (_) {
        return null;
      }
    }();

    return GroupCoverImageModel(
      image: imageFuture,
      privacy: json['privacy'] != null
          ? privacyLevelFromString(json['privacy'] as String)
          : null,
    );
  }
}
