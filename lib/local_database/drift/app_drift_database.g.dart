// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_drift_database.dart';

// ignore_for_file: type=lint
class $LocalUserProfilesTable extends LocalUserProfiles
    with TableInfo<$LocalUserProfilesTable, LocalUserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalUserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
      'bio', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _avatarUrlMeta =
      const VerificationMeta('avatarUrl');
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
      'avatar_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _onlineMeta = const VerificationMeta('online');
  @override
  late final GeneratedColumn<bool> online = GeneratedColumn<bool>(
      'online', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("online" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _lastSeenMeta =
      const VerificationMeta('lastSeen');
  @override
  late final GeneratedColumn<DateTime> lastSeen = GeneratedColumn<DateTime>(
      'last_seen', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _profileVersionMeta =
      const VerificationMeta('profileVersion');
  @override
  late final GeneratedColumn<int> profileVersion = GeneratedColumn<int>(
      'profile_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _usernameMeta =
      const VerificationMeta('username');
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
      'username', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
      'points', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _messageCountMeta =
      const VerificationMeta('messageCount');
  @override
  late final GeneratedColumn<int> messageCount = GeneratedColumn<int>(
      'message_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _callMinutesMeta =
      const VerificationMeta('callMinutes');
  @override
  late final GeneratedColumn<int> callMinutes = GeneratedColumn<int>(
      'call_minutes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _emailEncryptedMeta =
      const VerificationMeta('emailEncrypted');
  @override
  late final GeneratedColumn<String> emailEncrypted = GeneratedColumn<String>(
      'email_encrypted', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailPrivacyMeta =
      const VerificationMeta('emailPrivacy');
  @override
  late final GeneratedColumn<String> emailPrivacy = GeneratedColumn<String>(
      'email_privacy', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailIsVerifiedMeta =
      const VerificationMeta('emailIsVerified');
  @override
  late final GeneratedColumn<bool> emailIsVerified = GeneratedColumn<bool>(
      'email_is_verified', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("email_is_verified" IN (0, 1))'));
  static const VerificationMeta _emailCanFindMeta =
      const VerificationMeta('emailCanFind');
  @override
  late final GeneratedColumn<bool> emailCanFind = GeneratedColumn<bool>(
      'email_can_find', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("email_can_find" IN (0, 1))'));
  static const VerificationMeta _phoneNumberMeta =
      const VerificationMeta('phoneNumber');
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
      'phone_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneDialCodeMeta =
      const VerificationMeta('phoneDialCode');
  @override
  late final GeneratedColumn<String> phoneDialCode = GeneratedColumn<String>(
      'phone_dial_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneCanFindMeta =
      const VerificationMeta('phoneCanFind');
  @override
  late final GeneratedColumn<bool> phoneCanFind = GeneratedColumn<bool>(
      'phone_can_find', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("phone_can_find" IN (0, 1))'));
  static const VerificationMeta _fullNameMeta =
      const VerificationMeta('fullName');
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
      'full_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _namePrivacyMeta =
      const VerificationMeta('namePrivacy');
  @override
  late final GeneratedColumn<String> namePrivacy = GeneratedColumn<String>(
      'name_privacy', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressEncryptedMeta =
      const VerificationMeta('addressEncrypted');
  @override
  late final GeneratedColumn<String> addressEncrypted = GeneratedColumn<String>(
      'address_encrypted', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressPrivacyMeta =
      const VerificationMeta('addressPrivacy');
  @override
  late final GeneratedColumn<String> addressPrivacy = GeneratedColumn<String>(
      'address_privacy', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bioEncryptedMeta =
      const VerificationMeta('bioEncrypted');
  @override
  late final GeneratedColumn<String> bioEncrypted = GeneratedColumn<String>(
      'bio_encrypted', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bioPrivacyMeta =
      const VerificationMeta('bioPrivacy');
  @override
  late final GeneratedColumn<String> bioPrivacy = GeneratedColumn<String>(
      'bio_privacy', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dobEncryptedMeta =
      const VerificationMeta('dobEncrypted');
  @override
  late final GeneratedColumn<String> dobEncrypted = GeneratedColumn<String>(
      'dob_encrypted', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dobPrivacyMeta =
      const VerificationMeta('dobPrivacy');
  @override
  late final GeneratedColumn<String> dobPrivacy = GeneratedColumn<String>(
      'dob_privacy', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _profileImageUrlMeta =
      const VerificationMeta('profileImageUrl');
  @override
  late final GeneratedColumn<String> profileImageUrl = GeneratedColumn<String>(
      'profile_image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _profileImageIvMeta =
      const VerificationMeta('profileImageIv');
  @override
  late final GeneratedColumn<String> profileImageIv = GeneratedColumn<String>(
      'profile_image_iv', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _profileImagePrivacyMeta =
      const VerificationMeta('profileImagePrivacy');
  @override
  late final GeneratedColumn<String> profileImagePrivacy =
      GeneratedColumn<String>('profile_image_privacy', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _profileImageLocalPathMeta =
      const VerificationMeta('profileImageLocalPath');
  @override
  late final GeneratedColumn<String> profileImageLocalPath =
      GeneratedColumn<String>('profile_image_local_path', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
      'gender', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _subscriptionStatusMeta =
      const VerificationMeta('subscriptionStatus');
  @override
  late final GeneratedColumn<bool> subscriptionStatus = GeneratedColumn<bool>(
      'subscription_status', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("subscription_status" IN (0, 1))'));
  static const VerificationMeta _subscriptionPlanJsonMeta =
      const VerificationMeta('subscriptionPlanJson');
  @override
  late final GeneratedColumn<String> subscriptionPlanJson =
      GeneratedColumn<String>('subscription_plan_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _contactRequestPermissionMeta =
      const VerificationMeta('contactRequestPermission');
  @override
  late final GeneratedColumn<String> contactRequestPermission =
      GeneratedColumn<String>('contact_request_permission', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _mfaEnabledMeta =
      const VerificationMeta('mfaEnabled');
  @override
  late final GeneratedColumn<bool> mfaEnabled = GeneratedColumn<bool>(
      'mfa_enabled', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("mfa_enabled" IN (0, 1))'));
  static const VerificationMeta _mfaFactorsJsonMeta =
      const VerificationMeta('mfaFactorsJson');
  @override
  late final GeneratedColumn<String> mfaFactorsJson = GeneratedColumn<String>(
      'mfa_factors_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        userId,
        name,
        bio,
        avatarUrl,
        online,
        lastSeen,
        profileVersion,
        updatedAt,
        lastSyncedAt,
        username,
        status,
        points,
        createdAt,
        messageCount,
        callMinutes,
        emailEncrypted,
        emailPrivacy,
        emailIsVerified,
        emailCanFind,
        phoneNumber,
        phoneDialCode,
        phoneCanFind,
        fullName,
        namePrivacy,
        addressEncrypted,
        addressPrivacy,
        bioEncrypted,
        bioPrivacy,
        dobEncrypted,
        dobPrivacy,
        profileImageUrl,
        profileImageIv,
        profileImagePrivacy,
        profileImageLocalPath,
        gender,
        subscriptionStatus,
        subscriptionPlanJson,
        contactRequestPermission,
        mfaEnabled,
        mfaFactorsJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_user_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<LocalUserProfile> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('bio')) {
      context.handle(
          _bioMeta, bio.isAcceptableOrUnknown(data['bio']!, _bioMeta));
    }
    if (data.containsKey('avatar_url')) {
      context.handle(_avatarUrlMeta,
          avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta));
    }
    if (data.containsKey('online')) {
      context.handle(_onlineMeta,
          online.isAcceptableOrUnknown(data['online']!, _onlineMeta));
    }
    if (data.containsKey('last_seen')) {
      context.handle(_lastSeenMeta,
          lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta));
    }
    if (data.containsKey('profile_version')) {
      context.handle(
          _profileVersionMeta,
          profileVersion.isAcceptableOrUnknown(
              data['profile_version']!, _profileVersionMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('username')) {
      context.handle(_usernameMeta,
          username.isAcceptableOrUnknown(data['username']!, _usernameMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta,
          points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('message_count')) {
      context.handle(
          _messageCountMeta,
          messageCount.isAcceptableOrUnknown(
              data['message_count']!, _messageCountMeta));
    }
    if (data.containsKey('call_minutes')) {
      context.handle(
          _callMinutesMeta,
          callMinutes.isAcceptableOrUnknown(
              data['call_minutes']!, _callMinutesMeta));
    }
    if (data.containsKey('email_encrypted')) {
      context.handle(
          _emailEncryptedMeta,
          emailEncrypted.isAcceptableOrUnknown(
              data['email_encrypted']!, _emailEncryptedMeta));
    }
    if (data.containsKey('email_privacy')) {
      context.handle(
          _emailPrivacyMeta,
          emailPrivacy.isAcceptableOrUnknown(
              data['email_privacy']!, _emailPrivacyMeta));
    }
    if (data.containsKey('email_is_verified')) {
      context.handle(
          _emailIsVerifiedMeta,
          emailIsVerified.isAcceptableOrUnknown(
              data['email_is_verified']!, _emailIsVerifiedMeta));
    }
    if (data.containsKey('email_can_find')) {
      context.handle(
          _emailCanFindMeta,
          emailCanFind.isAcceptableOrUnknown(
              data['email_can_find']!, _emailCanFindMeta));
    }
    if (data.containsKey('phone_number')) {
      context.handle(
          _phoneNumberMeta,
          phoneNumber.isAcceptableOrUnknown(
              data['phone_number']!, _phoneNumberMeta));
    }
    if (data.containsKey('phone_dial_code')) {
      context.handle(
          _phoneDialCodeMeta,
          phoneDialCode.isAcceptableOrUnknown(
              data['phone_dial_code']!, _phoneDialCodeMeta));
    }
    if (data.containsKey('phone_can_find')) {
      context.handle(
          _phoneCanFindMeta,
          phoneCanFind.isAcceptableOrUnknown(
              data['phone_can_find']!, _phoneCanFindMeta));
    }
    if (data.containsKey('full_name')) {
      context.handle(_fullNameMeta,
          fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta));
    }
    if (data.containsKey('name_privacy')) {
      context.handle(
          _namePrivacyMeta,
          namePrivacy.isAcceptableOrUnknown(
              data['name_privacy']!, _namePrivacyMeta));
    }
    if (data.containsKey('address_encrypted')) {
      context.handle(
          _addressEncryptedMeta,
          addressEncrypted.isAcceptableOrUnknown(
              data['address_encrypted']!, _addressEncryptedMeta));
    }
    if (data.containsKey('address_privacy')) {
      context.handle(
          _addressPrivacyMeta,
          addressPrivacy.isAcceptableOrUnknown(
              data['address_privacy']!, _addressPrivacyMeta));
    }
    if (data.containsKey('bio_encrypted')) {
      context.handle(
          _bioEncryptedMeta,
          bioEncrypted.isAcceptableOrUnknown(
              data['bio_encrypted']!, _bioEncryptedMeta));
    }
    if (data.containsKey('bio_privacy')) {
      context.handle(
          _bioPrivacyMeta,
          bioPrivacy.isAcceptableOrUnknown(
              data['bio_privacy']!, _bioPrivacyMeta));
    }
    if (data.containsKey('dob_encrypted')) {
      context.handle(
          _dobEncryptedMeta,
          dobEncrypted.isAcceptableOrUnknown(
              data['dob_encrypted']!, _dobEncryptedMeta));
    }
    if (data.containsKey('dob_privacy')) {
      context.handle(
          _dobPrivacyMeta,
          dobPrivacy.isAcceptableOrUnknown(
              data['dob_privacy']!, _dobPrivacyMeta));
    }
    if (data.containsKey('profile_image_url')) {
      context.handle(
          _profileImageUrlMeta,
          profileImageUrl.isAcceptableOrUnknown(
              data['profile_image_url']!, _profileImageUrlMeta));
    }
    if (data.containsKey('profile_image_iv')) {
      context.handle(
          _profileImageIvMeta,
          profileImageIv.isAcceptableOrUnknown(
              data['profile_image_iv']!, _profileImageIvMeta));
    }
    if (data.containsKey('profile_image_privacy')) {
      context.handle(
          _profileImagePrivacyMeta,
          profileImagePrivacy.isAcceptableOrUnknown(
              data['profile_image_privacy']!, _profileImagePrivacyMeta));
    }
    if (data.containsKey('profile_image_local_path')) {
      context.handle(
          _profileImageLocalPathMeta,
          profileImageLocalPath.isAcceptableOrUnknown(
              data['profile_image_local_path']!, _profileImageLocalPathMeta));
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta,
          gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    }
    if (data.containsKey('subscription_status')) {
      context.handle(
          _subscriptionStatusMeta,
          subscriptionStatus.isAcceptableOrUnknown(
              data['subscription_status']!, _subscriptionStatusMeta));
    }
    if (data.containsKey('subscription_plan_json')) {
      context.handle(
          _subscriptionPlanJsonMeta,
          subscriptionPlanJson.isAcceptableOrUnknown(
              data['subscription_plan_json']!, _subscriptionPlanJsonMeta));
    }
    if (data.containsKey('contact_request_permission')) {
      context.handle(
          _contactRequestPermissionMeta,
          contactRequestPermission.isAcceptableOrUnknown(
              data['contact_request_permission']!,
              _contactRequestPermissionMeta));
    }
    if (data.containsKey('mfa_enabled')) {
      context.handle(
          _mfaEnabledMeta,
          mfaEnabled.isAcceptableOrUnknown(
              data['mfa_enabled']!, _mfaEnabledMeta));
    }
    if (data.containsKey('mfa_factors_json')) {
      context.handle(
          _mfaFactorsJsonMeta,
          mfaFactorsJson.isAcceptableOrUnknown(
              data['mfa_factors_json']!, _mfaFactorsJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalUserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUserProfile(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name']),
      bio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio']),
      avatarUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avatar_url']),
      online: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}online'])!,
      lastSeen: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_seen']),
      profileVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}profile_version'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at']),
      username: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}username']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status']),
      points: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}points']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at']),
      messageCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}message_count']),
      callMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}call_minutes']),
      emailEncrypted: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email_encrypted']),
      emailPrivacy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email_privacy']),
      emailIsVerified: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}email_is_verified']),
      emailCanFind: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}email_can_find']),
      phoneNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone_number']),
      phoneDialCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone_dial_code']),
      phoneCanFind: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}phone_can_find']),
      fullName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}full_name']),
      namePrivacy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_privacy']),
      addressEncrypted: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}address_encrypted']),
      addressPrivacy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address_privacy']),
      bioEncrypted: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio_encrypted']),
      bioPrivacy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio_privacy']),
      dobEncrypted: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dob_encrypted']),
      dobPrivacy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dob_privacy']),
      profileImageUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}profile_image_url']),
      profileImageIv: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}profile_image_iv']),
      profileImagePrivacy: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}profile_image_privacy']),
      profileImageLocalPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}profile_image_local_path']),
      gender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gender']),
      subscriptionStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}subscription_status']),
      subscriptionPlanJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}subscription_plan_json']),
      contactRequestPermission: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}contact_request_permission']),
      mfaEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}mfa_enabled']),
      mfaFactorsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}mfa_factors_json']),
    );
  }

  @override
  $LocalUserProfilesTable createAlias(String alias) {
    return $LocalUserProfilesTable(attachedDatabase, alias);
  }
}

class LocalUserProfile extends DataClass
    implements Insertable<LocalUserProfile> {
  final int isarId;
  final String userId;
  final String? name;
  final String? bio;
  final String? avatarUrl;
  final bool online;
  final DateTime? lastSeen;
  final int profileVersion;
  final DateTime updatedAt;
  final DateTime? lastSyncedAt;
  final String? username;
  final String? status;
  final int? points;
  final DateTime? createdAt;
  final int? messageCount;
  final int? callMinutes;
  final String? emailEncrypted;
  final String? emailPrivacy;
  final bool? emailIsVerified;
  final bool? emailCanFind;
  final String? phoneNumber;
  final String? phoneDialCode;
  final bool? phoneCanFind;
  final String? fullName;
  final String? namePrivacy;
  final String? addressEncrypted;
  final String? addressPrivacy;
  final String? bioEncrypted;
  final String? bioPrivacy;
  final String? dobEncrypted;
  final String? dobPrivacy;
  final String? profileImageUrl;
  final String? profileImageIv;
  final String? profileImagePrivacy;
  final String? profileImageLocalPath;
  final String? gender;
  final bool? subscriptionStatus;
  final String? subscriptionPlanJson;
  final String? contactRequestPermission;
  final bool? mfaEnabled;
  final String? mfaFactorsJson;
  const LocalUserProfile(
      {required this.isarId,
      required this.userId,
      this.name,
      this.bio,
      this.avatarUrl,
      required this.online,
      this.lastSeen,
      required this.profileVersion,
      required this.updatedAt,
      this.lastSyncedAt,
      this.username,
      this.status,
      this.points,
      this.createdAt,
      this.messageCount,
      this.callMinutes,
      this.emailEncrypted,
      this.emailPrivacy,
      this.emailIsVerified,
      this.emailCanFind,
      this.phoneNumber,
      this.phoneDialCode,
      this.phoneCanFind,
      this.fullName,
      this.namePrivacy,
      this.addressEncrypted,
      this.addressPrivacy,
      this.bioEncrypted,
      this.bioPrivacy,
      this.dobEncrypted,
      this.dobPrivacy,
      this.profileImageUrl,
      this.profileImageIv,
      this.profileImagePrivacy,
      this.profileImageLocalPath,
      this.gender,
      this.subscriptionStatus,
      this.subscriptionPlanJson,
      this.contactRequestPermission,
      this.mfaEnabled,
      this.mfaFactorsJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    map['online'] = Variable<bool>(online);
    if (!nullToAbsent || lastSeen != null) {
      map['last_seen'] = Variable<DateTime>(lastSeen);
    }
    map['profile_version'] = Variable<int>(profileVersion);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || username != null) {
      map['username'] = Variable<String>(username);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || points != null) {
      map['points'] = Variable<int>(points);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || messageCount != null) {
      map['message_count'] = Variable<int>(messageCount);
    }
    if (!nullToAbsent || callMinutes != null) {
      map['call_minutes'] = Variable<int>(callMinutes);
    }
    if (!nullToAbsent || emailEncrypted != null) {
      map['email_encrypted'] = Variable<String>(emailEncrypted);
    }
    if (!nullToAbsent || emailPrivacy != null) {
      map['email_privacy'] = Variable<String>(emailPrivacy);
    }
    if (!nullToAbsent || emailIsVerified != null) {
      map['email_is_verified'] = Variable<bool>(emailIsVerified);
    }
    if (!nullToAbsent || emailCanFind != null) {
      map['email_can_find'] = Variable<bool>(emailCanFind);
    }
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    if (!nullToAbsent || phoneDialCode != null) {
      map['phone_dial_code'] = Variable<String>(phoneDialCode);
    }
    if (!nullToAbsent || phoneCanFind != null) {
      map['phone_can_find'] = Variable<bool>(phoneCanFind);
    }
    if (!nullToAbsent || fullName != null) {
      map['full_name'] = Variable<String>(fullName);
    }
    if (!nullToAbsent || namePrivacy != null) {
      map['name_privacy'] = Variable<String>(namePrivacy);
    }
    if (!nullToAbsent || addressEncrypted != null) {
      map['address_encrypted'] = Variable<String>(addressEncrypted);
    }
    if (!nullToAbsent || addressPrivacy != null) {
      map['address_privacy'] = Variable<String>(addressPrivacy);
    }
    if (!nullToAbsent || bioEncrypted != null) {
      map['bio_encrypted'] = Variable<String>(bioEncrypted);
    }
    if (!nullToAbsent || bioPrivacy != null) {
      map['bio_privacy'] = Variable<String>(bioPrivacy);
    }
    if (!nullToAbsent || dobEncrypted != null) {
      map['dob_encrypted'] = Variable<String>(dobEncrypted);
    }
    if (!nullToAbsent || dobPrivacy != null) {
      map['dob_privacy'] = Variable<String>(dobPrivacy);
    }
    if (!nullToAbsent || profileImageUrl != null) {
      map['profile_image_url'] = Variable<String>(profileImageUrl);
    }
    if (!nullToAbsent || profileImageIv != null) {
      map['profile_image_iv'] = Variable<String>(profileImageIv);
    }
    if (!nullToAbsent || profileImagePrivacy != null) {
      map['profile_image_privacy'] = Variable<String>(profileImagePrivacy);
    }
    if (!nullToAbsent || profileImageLocalPath != null) {
      map['profile_image_local_path'] = Variable<String>(profileImageLocalPath);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || subscriptionStatus != null) {
      map['subscription_status'] = Variable<bool>(subscriptionStatus);
    }
    if (!nullToAbsent || subscriptionPlanJson != null) {
      map['subscription_plan_json'] = Variable<String>(subscriptionPlanJson);
    }
    if (!nullToAbsent || contactRequestPermission != null) {
      map['contact_request_permission'] =
          Variable<String>(contactRequestPermission);
    }
    if (!nullToAbsent || mfaEnabled != null) {
      map['mfa_enabled'] = Variable<bool>(mfaEnabled);
    }
    if (!nullToAbsent || mfaFactorsJson != null) {
      map['mfa_factors_json'] = Variable<String>(mfaFactorsJson);
    }
    return map;
  }

  LocalUserProfilesCompanion toCompanion(bool nullToAbsent) {
    return LocalUserProfilesCompanion(
      isarId: Value(isarId),
      userId: Value(userId),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      online: Value(online),
      lastSeen: lastSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeen),
      profileVersion: Value(profileVersion),
      updatedAt: Value(updatedAt),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      username: username == null && nullToAbsent
          ? const Value.absent()
          : Value(username),
      status:
          status == null && nullToAbsent ? const Value.absent() : Value(status),
      points:
          points == null && nullToAbsent ? const Value.absent() : Value(points),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      messageCount: messageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(messageCount),
      callMinutes: callMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(callMinutes),
      emailEncrypted: emailEncrypted == null && nullToAbsent
          ? const Value.absent()
          : Value(emailEncrypted),
      emailPrivacy: emailPrivacy == null && nullToAbsent
          ? const Value.absent()
          : Value(emailPrivacy),
      emailIsVerified: emailIsVerified == null && nullToAbsent
          ? const Value.absent()
          : Value(emailIsVerified),
      emailCanFind: emailCanFind == null && nullToAbsent
          ? const Value.absent()
          : Value(emailCanFind),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      phoneDialCode: phoneDialCode == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneDialCode),
      phoneCanFind: phoneCanFind == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneCanFind),
      fullName: fullName == null && nullToAbsent
          ? const Value.absent()
          : Value(fullName),
      namePrivacy: namePrivacy == null && nullToAbsent
          ? const Value.absent()
          : Value(namePrivacy),
      addressEncrypted: addressEncrypted == null && nullToAbsent
          ? const Value.absent()
          : Value(addressEncrypted),
      addressPrivacy: addressPrivacy == null && nullToAbsent
          ? const Value.absent()
          : Value(addressPrivacy),
      bioEncrypted: bioEncrypted == null && nullToAbsent
          ? const Value.absent()
          : Value(bioEncrypted),
      bioPrivacy: bioPrivacy == null && nullToAbsent
          ? const Value.absent()
          : Value(bioPrivacy),
      dobEncrypted: dobEncrypted == null && nullToAbsent
          ? const Value.absent()
          : Value(dobEncrypted),
      dobPrivacy: dobPrivacy == null && nullToAbsent
          ? const Value.absent()
          : Value(dobPrivacy),
      profileImageUrl: profileImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(profileImageUrl),
      profileImageIv: profileImageIv == null && nullToAbsent
          ? const Value.absent()
          : Value(profileImageIv),
      profileImagePrivacy: profileImagePrivacy == null && nullToAbsent
          ? const Value.absent()
          : Value(profileImagePrivacy),
      profileImageLocalPath: profileImageLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(profileImageLocalPath),
      gender:
          gender == null && nullToAbsent ? const Value.absent() : Value(gender),
      subscriptionStatus: subscriptionStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionStatus),
      subscriptionPlanJson: subscriptionPlanJson == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionPlanJson),
      contactRequestPermission: contactRequestPermission == null && nullToAbsent
          ? const Value.absent()
          : Value(contactRequestPermission),
      mfaEnabled: mfaEnabled == null && nullToAbsent
          ? const Value.absent()
          : Value(mfaEnabled),
      mfaFactorsJson: mfaFactorsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(mfaFactorsJson),
    );
  }

  factory LocalUserProfile.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUserProfile(
      isarId: serializer.fromJson<int>(json['isarId']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String?>(json['name']),
      bio: serializer.fromJson<String?>(json['bio']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      online: serializer.fromJson<bool>(json['online']),
      lastSeen: serializer.fromJson<DateTime?>(json['lastSeen']),
      profileVersion: serializer.fromJson<int>(json['profileVersion']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      username: serializer.fromJson<String?>(json['username']),
      status: serializer.fromJson<String?>(json['status']),
      points: serializer.fromJson<int?>(json['points']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      messageCount: serializer.fromJson<int?>(json['messageCount']),
      callMinutes: serializer.fromJson<int?>(json['callMinutes']),
      emailEncrypted: serializer.fromJson<String?>(json['emailEncrypted']),
      emailPrivacy: serializer.fromJson<String?>(json['emailPrivacy']),
      emailIsVerified: serializer.fromJson<bool?>(json['emailIsVerified']),
      emailCanFind: serializer.fromJson<bool?>(json['emailCanFind']),
      phoneNumber: serializer.fromJson<String?>(json['phoneNumber']),
      phoneDialCode: serializer.fromJson<String?>(json['phoneDialCode']),
      phoneCanFind: serializer.fromJson<bool?>(json['phoneCanFind']),
      fullName: serializer.fromJson<String?>(json['fullName']),
      namePrivacy: serializer.fromJson<String?>(json['namePrivacy']),
      addressEncrypted: serializer.fromJson<String?>(json['addressEncrypted']),
      addressPrivacy: serializer.fromJson<String?>(json['addressPrivacy']),
      bioEncrypted: serializer.fromJson<String?>(json['bioEncrypted']),
      bioPrivacy: serializer.fromJson<String?>(json['bioPrivacy']),
      dobEncrypted: serializer.fromJson<String?>(json['dobEncrypted']),
      dobPrivacy: serializer.fromJson<String?>(json['dobPrivacy']),
      profileImageUrl: serializer.fromJson<String?>(json['profileImageUrl']),
      profileImageIv: serializer.fromJson<String?>(json['profileImageIv']),
      profileImagePrivacy:
          serializer.fromJson<String?>(json['profileImagePrivacy']),
      profileImageLocalPath:
          serializer.fromJson<String?>(json['profileImageLocalPath']),
      gender: serializer.fromJson<String?>(json['gender']),
      subscriptionStatus:
          serializer.fromJson<bool?>(json['subscriptionStatus']),
      subscriptionPlanJson:
          serializer.fromJson<String?>(json['subscriptionPlanJson']),
      contactRequestPermission:
          serializer.fromJson<String?>(json['contactRequestPermission']),
      mfaEnabled: serializer.fromJson<bool?>(json['mfaEnabled']),
      mfaFactorsJson: serializer.fromJson<String?>(json['mfaFactorsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String?>(name),
      'bio': serializer.toJson<String?>(bio),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'online': serializer.toJson<bool>(online),
      'lastSeen': serializer.toJson<DateTime?>(lastSeen),
      'profileVersion': serializer.toJson<int>(profileVersion),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'username': serializer.toJson<String?>(username),
      'status': serializer.toJson<String?>(status),
      'points': serializer.toJson<int?>(points),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'messageCount': serializer.toJson<int?>(messageCount),
      'callMinutes': serializer.toJson<int?>(callMinutes),
      'emailEncrypted': serializer.toJson<String?>(emailEncrypted),
      'emailPrivacy': serializer.toJson<String?>(emailPrivacy),
      'emailIsVerified': serializer.toJson<bool?>(emailIsVerified),
      'emailCanFind': serializer.toJson<bool?>(emailCanFind),
      'phoneNumber': serializer.toJson<String?>(phoneNumber),
      'phoneDialCode': serializer.toJson<String?>(phoneDialCode),
      'phoneCanFind': serializer.toJson<bool?>(phoneCanFind),
      'fullName': serializer.toJson<String?>(fullName),
      'namePrivacy': serializer.toJson<String?>(namePrivacy),
      'addressEncrypted': serializer.toJson<String?>(addressEncrypted),
      'addressPrivacy': serializer.toJson<String?>(addressPrivacy),
      'bioEncrypted': serializer.toJson<String?>(bioEncrypted),
      'bioPrivacy': serializer.toJson<String?>(bioPrivacy),
      'dobEncrypted': serializer.toJson<String?>(dobEncrypted),
      'dobPrivacy': serializer.toJson<String?>(dobPrivacy),
      'profileImageUrl': serializer.toJson<String?>(profileImageUrl),
      'profileImageIv': serializer.toJson<String?>(profileImageIv),
      'profileImagePrivacy': serializer.toJson<String?>(profileImagePrivacy),
      'profileImageLocalPath':
          serializer.toJson<String?>(profileImageLocalPath),
      'gender': serializer.toJson<String?>(gender),
      'subscriptionStatus': serializer.toJson<bool?>(subscriptionStatus),
      'subscriptionPlanJson': serializer.toJson<String?>(subscriptionPlanJson),
      'contactRequestPermission':
          serializer.toJson<String?>(contactRequestPermission),
      'mfaEnabled': serializer.toJson<bool?>(mfaEnabled),
      'mfaFactorsJson': serializer.toJson<String?>(mfaFactorsJson),
    };
  }

  LocalUserProfile copyWith(
          {int? isarId,
          String? userId,
          Value<String?> name = const Value.absent(),
          Value<String?> bio = const Value.absent(),
          Value<String?> avatarUrl = const Value.absent(),
          bool? online,
          Value<DateTime?> lastSeen = const Value.absent(),
          int? profileVersion,
          DateTime? updatedAt,
          Value<DateTime?> lastSyncedAt = const Value.absent(),
          Value<String?> username = const Value.absent(),
          Value<String?> status = const Value.absent(),
          Value<int?> points = const Value.absent(),
          Value<DateTime?> createdAt = const Value.absent(),
          Value<int?> messageCount = const Value.absent(),
          Value<int?> callMinutes = const Value.absent(),
          Value<String?> emailEncrypted = const Value.absent(),
          Value<String?> emailPrivacy = const Value.absent(),
          Value<bool?> emailIsVerified = const Value.absent(),
          Value<bool?> emailCanFind = const Value.absent(),
          Value<String?> phoneNumber = const Value.absent(),
          Value<String?> phoneDialCode = const Value.absent(),
          Value<bool?> phoneCanFind = const Value.absent(),
          Value<String?> fullName = const Value.absent(),
          Value<String?> namePrivacy = const Value.absent(),
          Value<String?> addressEncrypted = const Value.absent(),
          Value<String?> addressPrivacy = const Value.absent(),
          Value<String?> bioEncrypted = const Value.absent(),
          Value<String?> bioPrivacy = const Value.absent(),
          Value<String?> dobEncrypted = const Value.absent(),
          Value<String?> dobPrivacy = const Value.absent(),
          Value<String?> profileImageUrl = const Value.absent(),
          Value<String?> profileImageIv = const Value.absent(),
          Value<String?> profileImagePrivacy = const Value.absent(),
          Value<String?> profileImageLocalPath = const Value.absent(),
          Value<String?> gender = const Value.absent(),
          Value<bool?> subscriptionStatus = const Value.absent(),
          Value<String?> subscriptionPlanJson = const Value.absent(),
          Value<String?> contactRequestPermission = const Value.absent(),
          Value<bool?> mfaEnabled = const Value.absent(),
          Value<String?> mfaFactorsJson = const Value.absent()}) =>
      LocalUserProfile(
        isarId: isarId ?? this.isarId,
        userId: userId ?? this.userId,
        name: name.present ? name.value : this.name,
        bio: bio.present ? bio.value : this.bio,
        avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
        online: online ?? this.online,
        lastSeen: lastSeen.present ? lastSeen.value : this.lastSeen,
        profileVersion: profileVersion ?? this.profileVersion,
        updatedAt: updatedAt ?? this.updatedAt,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
        username: username.present ? username.value : this.username,
        status: status.present ? status.value : this.status,
        points: points.present ? points.value : this.points,
        createdAt: createdAt.present ? createdAt.value : this.createdAt,
        messageCount:
            messageCount.present ? messageCount.value : this.messageCount,
        callMinutes: callMinutes.present ? callMinutes.value : this.callMinutes,
        emailEncrypted:
            emailEncrypted.present ? emailEncrypted.value : this.emailEncrypted,
        emailPrivacy:
            emailPrivacy.present ? emailPrivacy.value : this.emailPrivacy,
        emailIsVerified: emailIsVerified.present
            ? emailIsVerified.value
            : this.emailIsVerified,
        emailCanFind:
            emailCanFind.present ? emailCanFind.value : this.emailCanFind,
        phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
        phoneDialCode:
            phoneDialCode.present ? phoneDialCode.value : this.phoneDialCode,
        phoneCanFind:
            phoneCanFind.present ? phoneCanFind.value : this.phoneCanFind,
        fullName: fullName.present ? fullName.value : this.fullName,
        namePrivacy: namePrivacy.present ? namePrivacy.value : this.namePrivacy,
        addressEncrypted: addressEncrypted.present
            ? addressEncrypted.value
            : this.addressEncrypted,
        addressPrivacy:
            addressPrivacy.present ? addressPrivacy.value : this.addressPrivacy,
        bioEncrypted:
            bioEncrypted.present ? bioEncrypted.value : this.bioEncrypted,
        bioPrivacy: bioPrivacy.present ? bioPrivacy.value : this.bioPrivacy,
        dobEncrypted:
            dobEncrypted.present ? dobEncrypted.value : this.dobEncrypted,
        dobPrivacy: dobPrivacy.present ? dobPrivacy.value : this.dobPrivacy,
        profileImageUrl: profileImageUrl.present
            ? profileImageUrl.value
            : this.profileImageUrl,
        profileImageIv:
            profileImageIv.present ? profileImageIv.value : this.profileImageIv,
        profileImagePrivacy: profileImagePrivacy.present
            ? profileImagePrivacy.value
            : this.profileImagePrivacy,
        profileImageLocalPath: profileImageLocalPath.present
            ? profileImageLocalPath.value
            : this.profileImageLocalPath,
        gender: gender.present ? gender.value : this.gender,
        subscriptionStatus: subscriptionStatus.present
            ? subscriptionStatus.value
            : this.subscriptionStatus,
        subscriptionPlanJson: subscriptionPlanJson.present
            ? subscriptionPlanJson.value
            : this.subscriptionPlanJson,
        contactRequestPermission: contactRequestPermission.present
            ? contactRequestPermission.value
            : this.contactRequestPermission,
        mfaEnabled: mfaEnabled.present ? mfaEnabled.value : this.mfaEnabled,
        mfaFactorsJson:
            mfaFactorsJson.present ? mfaFactorsJson.value : this.mfaFactorsJson,
      );
  LocalUserProfile copyWithCompanion(LocalUserProfilesCompanion data) {
    return LocalUserProfile(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      bio: data.bio.present ? data.bio.value : this.bio,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      online: data.online.present ? data.online.value : this.online,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      profileVersion: data.profileVersion.present
          ? data.profileVersion.value
          : this.profileVersion,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      username: data.username.present ? data.username.value : this.username,
      status: data.status.present ? data.status.value : this.status,
      points: data.points.present ? data.points.value : this.points,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      messageCount: data.messageCount.present
          ? data.messageCount.value
          : this.messageCount,
      callMinutes:
          data.callMinutes.present ? data.callMinutes.value : this.callMinutes,
      emailEncrypted: data.emailEncrypted.present
          ? data.emailEncrypted.value
          : this.emailEncrypted,
      emailPrivacy: data.emailPrivacy.present
          ? data.emailPrivacy.value
          : this.emailPrivacy,
      emailIsVerified: data.emailIsVerified.present
          ? data.emailIsVerified.value
          : this.emailIsVerified,
      emailCanFind: data.emailCanFind.present
          ? data.emailCanFind.value
          : this.emailCanFind,
      phoneNumber:
          data.phoneNumber.present ? data.phoneNumber.value : this.phoneNumber,
      phoneDialCode: data.phoneDialCode.present
          ? data.phoneDialCode.value
          : this.phoneDialCode,
      phoneCanFind: data.phoneCanFind.present
          ? data.phoneCanFind.value
          : this.phoneCanFind,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      namePrivacy:
          data.namePrivacy.present ? data.namePrivacy.value : this.namePrivacy,
      addressEncrypted: data.addressEncrypted.present
          ? data.addressEncrypted.value
          : this.addressEncrypted,
      addressPrivacy: data.addressPrivacy.present
          ? data.addressPrivacy.value
          : this.addressPrivacy,
      bioEncrypted: data.bioEncrypted.present
          ? data.bioEncrypted.value
          : this.bioEncrypted,
      bioPrivacy:
          data.bioPrivacy.present ? data.bioPrivacy.value : this.bioPrivacy,
      dobEncrypted: data.dobEncrypted.present
          ? data.dobEncrypted.value
          : this.dobEncrypted,
      dobPrivacy:
          data.dobPrivacy.present ? data.dobPrivacy.value : this.dobPrivacy,
      profileImageUrl: data.profileImageUrl.present
          ? data.profileImageUrl.value
          : this.profileImageUrl,
      profileImageIv: data.profileImageIv.present
          ? data.profileImageIv.value
          : this.profileImageIv,
      profileImagePrivacy: data.profileImagePrivacy.present
          ? data.profileImagePrivacy.value
          : this.profileImagePrivacy,
      profileImageLocalPath: data.profileImageLocalPath.present
          ? data.profileImageLocalPath.value
          : this.profileImageLocalPath,
      gender: data.gender.present ? data.gender.value : this.gender,
      subscriptionStatus: data.subscriptionStatus.present
          ? data.subscriptionStatus.value
          : this.subscriptionStatus,
      subscriptionPlanJson: data.subscriptionPlanJson.present
          ? data.subscriptionPlanJson.value
          : this.subscriptionPlanJson,
      contactRequestPermission: data.contactRequestPermission.present
          ? data.contactRequestPermission.value
          : this.contactRequestPermission,
      mfaEnabled:
          data.mfaEnabled.present ? data.mfaEnabled.value : this.mfaEnabled,
      mfaFactorsJson: data.mfaFactorsJson.present
          ? data.mfaFactorsJson.value
          : this.mfaFactorsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserProfile(')
          ..write('isarId: $isarId, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('bio: $bio, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('online: $online, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('profileVersion: $profileVersion, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('username: $username, ')
          ..write('status: $status, ')
          ..write('points: $points, ')
          ..write('createdAt: $createdAt, ')
          ..write('messageCount: $messageCount, ')
          ..write('callMinutes: $callMinutes, ')
          ..write('emailEncrypted: $emailEncrypted, ')
          ..write('emailPrivacy: $emailPrivacy, ')
          ..write('emailIsVerified: $emailIsVerified, ')
          ..write('emailCanFind: $emailCanFind, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('phoneDialCode: $phoneDialCode, ')
          ..write('phoneCanFind: $phoneCanFind, ')
          ..write('fullName: $fullName, ')
          ..write('namePrivacy: $namePrivacy, ')
          ..write('addressEncrypted: $addressEncrypted, ')
          ..write('addressPrivacy: $addressPrivacy, ')
          ..write('bioEncrypted: $bioEncrypted, ')
          ..write('bioPrivacy: $bioPrivacy, ')
          ..write('dobEncrypted: $dobEncrypted, ')
          ..write('dobPrivacy: $dobPrivacy, ')
          ..write('profileImageUrl: $profileImageUrl, ')
          ..write('profileImageIv: $profileImageIv, ')
          ..write('profileImagePrivacy: $profileImagePrivacy, ')
          ..write('profileImageLocalPath: $profileImageLocalPath, ')
          ..write('gender: $gender, ')
          ..write('subscriptionStatus: $subscriptionStatus, ')
          ..write('subscriptionPlanJson: $subscriptionPlanJson, ')
          ..write('contactRequestPermission: $contactRequestPermission, ')
          ..write('mfaEnabled: $mfaEnabled, ')
          ..write('mfaFactorsJson: $mfaFactorsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        isarId,
        userId,
        name,
        bio,
        avatarUrl,
        online,
        lastSeen,
        profileVersion,
        updatedAt,
        lastSyncedAt,
        username,
        status,
        points,
        createdAt,
        messageCount,
        callMinutes,
        emailEncrypted,
        emailPrivacy,
        emailIsVerified,
        emailCanFind,
        phoneNumber,
        phoneDialCode,
        phoneCanFind,
        fullName,
        namePrivacy,
        addressEncrypted,
        addressPrivacy,
        bioEncrypted,
        bioPrivacy,
        dobEncrypted,
        dobPrivacy,
        profileImageUrl,
        profileImageIv,
        profileImagePrivacy,
        profileImageLocalPath,
        gender,
        subscriptionStatus,
        subscriptionPlanJson,
        contactRequestPermission,
        mfaEnabled,
        mfaFactorsJson
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUserProfile &&
          other.isarId == this.isarId &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.bio == this.bio &&
          other.avatarUrl == this.avatarUrl &&
          other.online == this.online &&
          other.lastSeen == this.lastSeen &&
          other.profileVersion == this.profileVersion &&
          other.updatedAt == this.updatedAt &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.username == this.username &&
          other.status == this.status &&
          other.points == this.points &&
          other.createdAt == this.createdAt &&
          other.messageCount == this.messageCount &&
          other.callMinutes == this.callMinutes &&
          other.emailEncrypted == this.emailEncrypted &&
          other.emailPrivacy == this.emailPrivacy &&
          other.emailIsVerified == this.emailIsVerified &&
          other.emailCanFind == this.emailCanFind &&
          other.phoneNumber == this.phoneNumber &&
          other.phoneDialCode == this.phoneDialCode &&
          other.phoneCanFind == this.phoneCanFind &&
          other.fullName == this.fullName &&
          other.namePrivacy == this.namePrivacy &&
          other.addressEncrypted == this.addressEncrypted &&
          other.addressPrivacy == this.addressPrivacy &&
          other.bioEncrypted == this.bioEncrypted &&
          other.bioPrivacy == this.bioPrivacy &&
          other.dobEncrypted == this.dobEncrypted &&
          other.dobPrivacy == this.dobPrivacy &&
          other.profileImageUrl == this.profileImageUrl &&
          other.profileImageIv == this.profileImageIv &&
          other.profileImagePrivacy == this.profileImagePrivacy &&
          other.profileImageLocalPath == this.profileImageLocalPath &&
          other.gender == this.gender &&
          other.subscriptionStatus == this.subscriptionStatus &&
          other.subscriptionPlanJson == this.subscriptionPlanJson &&
          other.contactRequestPermission == this.contactRequestPermission &&
          other.mfaEnabled == this.mfaEnabled &&
          other.mfaFactorsJson == this.mfaFactorsJson);
}

class LocalUserProfilesCompanion extends UpdateCompanion<LocalUserProfile> {
  final Value<int> isarId;
  final Value<String> userId;
  final Value<String?> name;
  final Value<String?> bio;
  final Value<String?> avatarUrl;
  final Value<bool> online;
  final Value<DateTime?> lastSeen;
  final Value<int> profileVersion;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastSyncedAt;
  final Value<String?> username;
  final Value<String?> status;
  final Value<int?> points;
  final Value<DateTime?> createdAt;
  final Value<int?> messageCount;
  final Value<int?> callMinutes;
  final Value<String?> emailEncrypted;
  final Value<String?> emailPrivacy;
  final Value<bool?> emailIsVerified;
  final Value<bool?> emailCanFind;
  final Value<String?> phoneNumber;
  final Value<String?> phoneDialCode;
  final Value<bool?> phoneCanFind;
  final Value<String?> fullName;
  final Value<String?> namePrivacy;
  final Value<String?> addressEncrypted;
  final Value<String?> addressPrivacy;
  final Value<String?> bioEncrypted;
  final Value<String?> bioPrivacy;
  final Value<String?> dobEncrypted;
  final Value<String?> dobPrivacy;
  final Value<String?> profileImageUrl;
  final Value<String?> profileImageIv;
  final Value<String?> profileImagePrivacy;
  final Value<String?> profileImageLocalPath;
  final Value<String?> gender;
  final Value<bool?> subscriptionStatus;
  final Value<String?> subscriptionPlanJson;
  final Value<String?> contactRequestPermission;
  final Value<bool?> mfaEnabled;
  final Value<String?> mfaFactorsJson;
  const LocalUserProfilesCompanion({
    this.isarId = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.bio = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.online = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.profileVersion = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.username = const Value.absent(),
    this.status = const Value.absent(),
    this.points = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.messageCount = const Value.absent(),
    this.callMinutes = const Value.absent(),
    this.emailEncrypted = const Value.absent(),
    this.emailPrivacy = const Value.absent(),
    this.emailIsVerified = const Value.absent(),
    this.emailCanFind = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.phoneDialCode = const Value.absent(),
    this.phoneCanFind = const Value.absent(),
    this.fullName = const Value.absent(),
    this.namePrivacy = const Value.absent(),
    this.addressEncrypted = const Value.absent(),
    this.addressPrivacy = const Value.absent(),
    this.bioEncrypted = const Value.absent(),
    this.bioPrivacy = const Value.absent(),
    this.dobEncrypted = const Value.absent(),
    this.dobPrivacy = const Value.absent(),
    this.profileImageUrl = const Value.absent(),
    this.profileImageIv = const Value.absent(),
    this.profileImagePrivacy = const Value.absent(),
    this.profileImageLocalPath = const Value.absent(),
    this.gender = const Value.absent(),
    this.subscriptionStatus = const Value.absent(),
    this.subscriptionPlanJson = const Value.absent(),
    this.contactRequestPermission = const Value.absent(),
    this.mfaEnabled = const Value.absent(),
    this.mfaFactorsJson = const Value.absent(),
  });
  LocalUserProfilesCompanion.insert({
    this.isarId = const Value.absent(),
    required String userId,
    this.name = const Value.absent(),
    this.bio = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.online = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.profileVersion = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.username = const Value.absent(),
    this.status = const Value.absent(),
    this.points = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.messageCount = const Value.absent(),
    this.callMinutes = const Value.absent(),
    this.emailEncrypted = const Value.absent(),
    this.emailPrivacy = const Value.absent(),
    this.emailIsVerified = const Value.absent(),
    this.emailCanFind = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.phoneDialCode = const Value.absent(),
    this.phoneCanFind = const Value.absent(),
    this.fullName = const Value.absent(),
    this.namePrivacy = const Value.absent(),
    this.addressEncrypted = const Value.absent(),
    this.addressPrivacy = const Value.absent(),
    this.bioEncrypted = const Value.absent(),
    this.bioPrivacy = const Value.absent(),
    this.dobEncrypted = const Value.absent(),
    this.dobPrivacy = const Value.absent(),
    this.profileImageUrl = const Value.absent(),
    this.profileImageIv = const Value.absent(),
    this.profileImagePrivacy = const Value.absent(),
    this.profileImageLocalPath = const Value.absent(),
    this.gender = const Value.absent(),
    this.subscriptionStatus = const Value.absent(),
    this.subscriptionPlanJson = const Value.absent(),
    this.contactRequestPermission = const Value.absent(),
    this.mfaEnabled = const Value.absent(),
    this.mfaFactorsJson = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<LocalUserProfile> custom({
    Expression<int>? isarId,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? bio,
    Expression<String>? avatarUrl,
    Expression<bool>? online,
    Expression<DateTime>? lastSeen,
    Expression<int>? profileVersion,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastSyncedAt,
    Expression<String>? username,
    Expression<String>? status,
    Expression<int>? points,
    Expression<DateTime>? createdAt,
    Expression<int>? messageCount,
    Expression<int>? callMinutes,
    Expression<String>? emailEncrypted,
    Expression<String>? emailPrivacy,
    Expression<bool>? emailIsVerified,
    Expression<bool>? emailCanFind,
    Expression<String>? phoneNumber,
    Expression<String>? phoneDialCode,
    Expression<bool>? phoneCanFind,
    Expression<String>? fullName,
    Expression<String>? namePrivacy,
    Expression<String>? addressEncrypted,
    Expression<String>? addressPrivacy,
    Expression<String>? bioEncrypted,
    Expression<String>? bioPrivacy,
    Expression<String>? dobEncrypted,
    Expression<String>? dobPrivacy,
    Expression<String>? profileImageUrl,
    Expression<String>? profileImageIv,
    Expression<String>? profileImagePrivacy,
    Expression<String>? profileImageLocalPath,
    Expression<String>? gender,
    Expression<bool>? subscriptionStatus,
    Expression<String>? subscriptionPlanJson,
    Expression<String>? contactRequestPermission,
    Expression<bool>? mfaEnabled,
    Expression<String>? mfaFactorsJson,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (bio != null) 'bio': bio,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (online != null) 'online': online,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (profileVersion != null) 'profile_version': profileVersion,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (username != null) 'username': username,
      if (status != null) 'status': status,
      if (points != null) 'points': points,
      if (createdAt != null) 'created_at': createdAt,
      if (messageCount != null) 'message_count': messageCount,
      if (callMinutes != null) 'call_minutes': callMinutes,
      if (emailEncrypted != null) 'email_encrypted': emailEncrypted,
      if (emailPrivacy != null) 'email_privacy': emailPrivacy,
      if (emailIsVerified != null) 'email_is_verified': emailIsVerified,
      if (emailCanFind != null) 'email_can_find': emailCanFind,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (phoneDialCode != null) 'phone_dial_code': phoneDialCode,
      if (phoneCanFind != null) 'phone_can_find': phoneCanFind,
      if (fullName != null) 'full_name': fullName,
      if (namePrivacy != null) 'name_privacy': namePrivacy,
      if (addressEncrypted != null) 'address_encrypted': addressEncrypted,
      if (addressPrivacy != null) 'address_privacy': addressPrivacy,
      if (bioEncrypted != null) 'bio_encrypted': bioEncrypted,
      if (bioPrivacy != null) 'bio_privacy': bioPrivacy,
      if (dobEncrypted != null) 'dob_encrypted': dobEncrypted,
      if (dobPrivacy != null) 'dob_privacy': dobPrivacy,
      if (profileImageUrl != null) 'profile_image_url': profileImageUrl,
      if (profileImageIv != null) 'profile_image_iv': profileImageIv,
      if (profileImagePrivacy != null)
        'profile_image_privacy': profileImagePrivacy,
      if (profileImageLocalPath != null)
        'profile_image_local_path': profileImageLocalPath,
      if (gender != null) 'gender': gender,
      if (subscriptionStatus != null) 'subscription_status': subscriptionStatus,
      if (subscriptionPlanJson != null)
        'subscription_plan_json': subscriptionPlanJson,
      if (contactRequestPermission != null)
        'contact_request_permission': contactRequestPermission,
      if (mfaEnabled != null) 'mfa_enabled': mfaEnabled,
      if (mfaFactorsJson != null) 'mfa_factors_json': mfaFactorsJson,
    });
  }

  LocalUserProfilesCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? userId,
      Value<String?>? name,
      Value<String?>? bio,
      Value<String?>? avatarUrl,
      Value<bool>? online,
      Value<DateTime?>? lastSeen,
      Value<int>? profileVersion,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? lastSyncedAt,
      Value<String?>? username,
      Value<String?>? status,
      Value<int?>? points,
      Value<DateTime?>? createdAt,
      Value<int?>? messageCount,
      Value<int?>? callMinutes,
      Value<String?>? emailEncrypted,
      Value<String?>? emailPrivacy,
      Value<bool?>? emailIsVerified,
      Value<bool?>? emailCanFind,
      Value<String?>? phoneNumber,
      Value<String?>? phoneDialCode,
      Value<bool?>? phoneCanFind,
      Value<String?>? fullName,
      Value<String?>? namePrivacy,
      Value<String?>? addressEncrypted,
      Value<String?>? addressPrivacy,
      Value<String?>? bioEncrypted,
      Value<String?>? bioPrivacy,
      Value<String?>? dobEncrypted,
      Value<String?>? dobPrivacy,
      Value<String?>? profileImageUrl,
      Value<String?>? profileImageIv,
      Value<String?>? profileImagePrivacy,
      Value<String?>? profileImageLocalPath,
      Value<String?>? gender,
      Value<bool?>? subscriptionStatus,
      Value<String?>? subscriptionPlanJson,
      Value<String?>? contactRequestPermission,
      Value<bool?>? mfaEnabled,
      Value<String?>? mfaFactorsJson}) {
    return LocalUserProfilesCompanion(
      isarId: isarId ?? this.isarId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      online: online ?? this.online,
      lastSeen: lastSeen ?? this.lastSeen,
      profileVersion: profileVersion ?? this.profileVersion,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      username: username ?? this.username,
      status: status ?? this.status,
      points: points ?? this.points,
      createdAt: createdAt ?? this.createdAt,
      messageCount: messageCount ?? this.messageCount,
      callMinutes: callMinutes ?? this.callMinutes,
      emailEncrypted: emailEncrypted ?? this.emailEncrypted,
      emailPrivacy: emailPrivacy ?? this.emailPrivacy,
      emailIsVerified: emailIsVerified ?? this.emailIsVerified,
      emailCanFind: emailCanFind ?? this.emailCanFind,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneDialCode: phoneDialCode ?? this.phoneDialCode,
      phoneCanFind: phoneCanFind ?? this.phoneCanFind,
      fullName: fullName ?? this.fullName,
      namePrivacy: namePrivacy ?? this.namePrivacy,
      addressEncrypted: addressEncrypted ?? this.addressEncrypted,
      addressPrivacy: addressPrivacy ?? this.addressPrivacy,
      bioEncrypted: bioEncrypted ?? this.bioEncrypted,
      bioPrivacy: bioPrivacy ?? this.bioPrivacy,
      dobEncrypted: dobEncrypted ?? this.dobEncrypted,
      dobPrivacy: dobPrivacy ?? this.dobPrivacy,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      profileImageIv: profileImageIv ?? this.profileImageIv,
      profileImagePrivacy: profileImagePrivacy ?? this.profileImagePrivacy,
      profileImageLocalPath:
          profileImageLocalPath ?? this.profileImageLocalPath,
      gender: gender ?? this.gender,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionPlanJson: subscriptionPlanJson ?? this.subscriptionPlanJson,
      contactRequestPermission:
          contactRequestPermission ?? this.contactRequestPermission,
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      mfaFactorsJson: mfaFactorsJson ?? this.mfaFactorsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (online.present) {
      map['online'] = Variable<bool>(online.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<DateTime>(lastSeen.value);
    }
    if (profileVersion.present) {
      map['profile_version'] = Variable<int>(profileVersion.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (messageCount.present) {
      map['message_count'] = Variable<int>(messageCount.value);
    }
    if (callMinutes.present) {
      map['call_minutes'] = Variable<int>(callMinutes.value);
    }
    if (emailEncrypted.present) {
      map['email_encrypted'] = Variable<String>(emailEncrypted.value);
    }
    if (emailPrivacy.present) {
      map['email_privacy'] = Variable<String>(emailPrivacy.value);
    }
    if (emailIsVerified.present) {
      map['email_is_verified'] = Variable<bool>(emailIsVerified.value);
    }
    if (emailCanFind.present) {
      map['email_can_find'] = Variable<bool>(emailCanFind.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (phoneDialCode.present) {
      map['phone_dial_code'] = Variable<String>(phoneDialCode.value);
    }
    if (phoneCanFind.present) {
      map['phone_can_find'] = Variable<bool>(phoneCanFind.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (namePrivacy.present) {
      map['name_privacy'] = Variable<String>(namePrivacy.value);
    }
    if (addressEncrypted.present) {
      map['address_encrypted'] = Variable<String>(addressEncrypted.value);
    }
    if (addressPrivacy.present) {
      map['address_privacy'] = Variable<String>(addressPrivacy.value);
    }
    if (bioEncrypted.present) {
      map['bio_encrypted'] = Variable<String>(bioEncrypted.value);
    }
    if (bioPrivacy.present) {
      map['bio_privacy'] = Variable<String>(bioPrivacy.value);
    }
    if (dobEncrypted.present) {
      map['dob_encrypted'] = Variable<String>(dobEncrypted.value);
    }
    if (dobPrivacy.present) {
      map['dob_privacy'] = Variable<String>(dobPrivacy.value);
    }
    if (profileImageUrl.present) {
      map['profile_image_url'] = Variable<String>(profileImageUrl.value);
    }
    if (profileImageIv.present) {
      map['profile_image_iv'] = Variable<String>(profileImageIv.value);
    }
    if (profileImagePrivacy.present) {
      map['profile_image_privacy'] =
          Variable<String>(profileImagePrivacy.value);
    }
    if (profileImageLocalPath.present) {
      map['profile_image_local_path'] =
          Variable<String>(profileImageLocalPath.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (subscriptionStatus.present) {
      map['subscription_status'] = Variable<bool>(subscriptionStatus.value);
    }
    if (subscriptionPlanJson.present) {
      map['subscription_plan_json'] =
          Variable<String>(subscriptionPlanJson.value);
    }
    if (contactRequestPermission.present) {
      map['contact_request_permission'] =
          Variable<String>(contactRequestPermission.value);
    }
    if (mfaEnabled.present) {
      map['mfa_enabled'] = Variable<bool>(mfaEnabled.value);
    }
    if (mfaFactorsJson.present) {
      map['mfa_factors_json'] = Variable<String>(mfaFactorsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserProfilesCompanion(')
          ..write('isarId: $isarId, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('bio: $bio, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('online: $online, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('profileVersion: $profileVersion, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('username: $username, ')
          ..write('status: $status, ')
          ..write('points: $points, ')
          ..write('createdAt: $createdAt, ')
          ..write('messageCount: $messageCount, ')
          ..write('callMinutes: $callMinutes, ')
          ..write('emailEncrypted: $emailEncrypted, ')
          ..write('emailPrivacy: $emailPrivacy, ')
          ..write('emailIsVerified: $emailIsVerified, ')
          ..write('emailCanFind: $emailCanFind, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('phoneDialCode: $phoneDialCode, ')
          ..write('phoneCanFind: $phoneCanFind, ')
          ..write('fullName: $fullName, ')
          ..write('namePrivacy: $namePrivacy, ')
          ..write('addressEncrypted: $addressEncrypted, ')
          ..write('addressPrivacy: $addressPrivacy, ')
          ..write('bioEncrypted: $bioEncrypted, ')
          ..write('bioPrivacy: $bioPrivacy, ')
          ..write('dobEncrypted: $dobEncrypted, ')
          ..write('dobPrivacy: $dobPrivacy, ')
          ..write('profileImageUrl: $profileImageUrl, ')
          ..write('profileImageIv: $profileImageIv, ')
          ..write('profileImagePrivacy: $profileImagePrivacy, ')
          ..write('profileImageLocalPath: $profileImageLocalPath, ')
          ..write('gender: $gender, ')
          ..write('subscriptionStatus: $subscriptionStatus, ')
          ..write('subscriptionPlanJson: $subscriptionPlanJson, ')
          ..write('contactRequestPermission: $contactRequestPermission, ')
          ..write('mfaEnabled: $mfaEnabled, ')
          ..write('mfaFactorsJson: $mfaFactorsJson')
          ..write(')'))
        .toString();
  }
}

class $LocalStarredMessagesTable extends LocalStarredMessages
    with TableInfo<$LocalStarredMessagesTable, LocalStarredMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalStarredMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chatRoomIdMeta =
      const VerificationMeta('chatRoomId');
  @override
  late final GeneratedColumn<String> chatRoomId = GeneratedColumn<String>(
      'chat_room_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _messageIdMeta =
      const VerificationMeta('messageId');
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
      'message_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isGroupMeta =
      const VerificationMeta('isGroup');
  @override
  late final GeneratedColumn<bool> isGroup = GeneratedColumn<bool>(
      'is_group', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_group" IN (0, 1))'));
  static const VerificationMeta _starredAtMeta =
      const VerificationMeta('starredAt');
  @override
  late final GeneratedColumn<int> starredAt = GeneratedColumn<int>(
      'starred_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _compositeKeyMeta =
      const VerificationMeta('compositeKey');
  @override
  late final GeneratedColumn<String> compositeKey = GeneratedColumn<String>(
      'composite_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  @override
  List<GeneratedColumn> get $columns =>
      [isarId, userId, chatRoomId, messageId, isGroup, starredAt, compositeKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_starred_messages';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalStarredMessage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('chat_room_id')) {
      context.handle(
          _chatRoomIdMeta,
          chatRoomId.isAcceptableOrUnknown(
              data['chat_room_id']!, _chatRoomIdMeta));
    } else if (isInserting) {
      context.missing(_chatRoomIdMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(_messageIdMeta,
          messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta));
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('is_group')) {
      context.handle(_isGroupMeta,
          isGroup.isAcceptableOrUnknown(data['is_group']!, _isGroupMeta));
    } else if (isInserting) {
      context.missing(_isGroupMeta);
    }
    if (data.containsKey('starred_at')) {
      context.handle(_starredAtMeta,
          starredAt.isAcceptableOrUnknown(data['starred_at']!, _starredAtMeta));
    } else if (isInserting) {
      context.missing(_starredAtMeta);
    }
    if (data.containsKey('composite_key')) {
      context.handle(
          _compositeKeyMeta,
          compositeKey.isAcceptableOrUnknown(
              data['composite_key']!, _compositeKeyMeta));
    } else if (isInserting) {
      context.missing(_compositeKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalStarredMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalStarredMessage(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      chatRoomId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chat_room_id'])!,
      messageId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message_id'])!,
      isGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_group'])!,
      starredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}starred_at'])!,
      compositeKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}composite_key'])!,
    );
  }

  @override
  $LocalStarredMessagesTable createAlias(String alias) {
    return $LocalStarredMessagesTable(attachedDatabase, alias);
  }
}

class LocalStarredMessage extends DataClass
    implements Insertable<LocalStarredMessage> {
  final int isarId;
  final String userId;
  final String chatRoomId;
  final String messageId;
  final bool isGroup;
  final int starredAt;
  final String compositeKey;
  const LocalStarredMessage(
      {required this.isarId,
      required this.userId,
      required this.chatRoomId,
      required this.messageId,
      required this.isGroup,
      required this.starredAt,
      required this.compositeKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['user_id'] = Variable<String>(userId);
    map['chat_room_id'] = Variable<String>(chatRoomId);
    map['message_id'] = Variable<String>(messageId);
    map['is_group'] = Variable<bool>(isGroup);
    map['starred_at'] = Variable<int>(starredAt);
    map['composite_key'] = Variable<String>(compositeKey);
    return map;
  }

  LocalStarredMessagesCompanion toCompanion(bool nullToAbsent) {
    return LocalStarredMessagesCompanion(
      isarId: Value(isarId),
      userId: Value(userId),
      chatRoomId: Value(chatRoomId),
      messageId: Value(messageId),
      isGroup: Value(isGroup),
      starredAt: Value(starredAt),
      compositeKey: Value(compositeKey),
    );
  }

  factory LocalStarredMessage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalStarredMessage(
      isarId: serializer.fromJson<int>(json['isarId']),
      userId: serializer.fromJson<String>(json['userId']),
      chatRoomId: serializer.fromJson<String>(json['chatRoomId']),
      messageId: serializer.fromJson<String>(json['messageId']),
      isGroup: serializer.fromJson<bool>(json['isGroup']),
      starredAt: serializer.fromJson<int>(json['starredAt']),
      compositeKey: serializer.fromJson<String>(json['compositeKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'userId': serializer.toJson<String>(userId),
      'chatRoomId': serializer.toJson<String>(chatRoomId),
      'messageId': serializer.toJson<String>(messageId),
      'isGroup': serializer.toJson<bool>(isGroup),
      'starredAt': serializer.toJson<int>(starredAt),
      'compositeKey': serializer.toJson<String>(compositeKey),
    };
  }

  LocalStarredMessage copyWith(
          {int? isarId,
          String? userId,
          String? chatRoomId,
          String? messageId,
          bool? isGroup,
          int? starredAt,
          String? compositeKey}) =>
      LocalStarredMessage(
        isarId: isarId ?? this.isarId,
        userId: userId ?? this.userId,
        chatRoomId: chatRoomId ?? this.chatRoomId,
        messageId: messageId ?? this.messageId,
        isGroup: isGroup ?? this.isGroup,
        starredAt: starredAt ?? this.starredAt,
        compositeKey: compositeKey ?? this.compositeKey,
      );
  LocalStarredMessage copyWithCompanion(LocalStarredMessagesCompanion data) {
    return LocalStarredMessage(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      userId: data.userId.present ? data.userId.value : this.userId,
      chatRoomId:
          data.chatRoomId.present ? data.chatRoomId.value : this.chatRoomId,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      isGroup: data.isGroup.present ? data.isGroup.value : this.isGroup,
      starredAt: data.starredAt.present ? data.starredAt.value : this.starredAt,
      compositeKey: data.compositeKey.present
          ? data.compositeKey.value
          : this.compositeKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalStarredMessage(')
          ..write('isarId: $isarId, ')
          ..write('userId: $userId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('messageId: $messageId, ')
          ..write('isGroup: $isGroup, ')
          ..write('starredAt: $starredAt, ')
          ..write('compositeKey: $compositeKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId, userId, chatRoomId, messageId, isGroup, starredAt, compositeKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalStarredMessage &&
          other.isarId == this.isarId &&
          other.userId == this.userId &&
          other.chatRoomId == this.chatRoomId &&
          other.messageId == this.messageId &&
          other.isGroup == this.isGroup &&
          other.starredAt == this.starredAt &&
          other.compositeKey == this.compositeKey);
}

class LocalStarredMessagesCompanion
    extends UpdateCompanion<LocalStarredMessage> {
  final Value<int> isarId;
  final Value<String> userId;
  final Value<String> chatRoomId;
  final Value<String> messageId;
  final Value<bool> isGroup;
  final Value<int> starredAt;
  final Value<String> compositeKey;
  const LocalStarredMessagesCompanion({
    this.isarId = const Value.absent(),
    this.userId = const Value.absent(),
    this.chatRoomId = const Value.absent(),
    this.messageId = const Value.absent(),
    this.isGroup = const Value.absent(),
    this.starredAt = const Value.absent(),
    this.compositeKey = const Value.absent(),
  });
  LocalStarredMessagesCompanion.insert({
    this.isarId = const Value.absent(),
    required String userId,
    required String chatRoomId,
    required String messageId,
    required bool isGroup,
    required int starredAt,
    required String compositeKey,
  })  : userId = Value(userId),
        chatRoomId = Value(chatRoomId),
        messageId = Value(messageId),
        isGroup = Value(isGroup),
        starredAt = Value(starredAt),
        compositeKey = Value(compositeKey);
  static Insertable<LocalStarredMessage> custom({
    Expression<int>? isarId,
    Expression<String>? userId,
    Expression<String>? chatRoomId,
    Expression<String>? messageId,
    Expression<bool>? isGroup,
    Expression<int>? starredAt,
    Expression<String>? compositeKey,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (userId != null) 'user_id': userId,
      if (chatRoomId != null) 'chat_room_id': chatRoomId,
      if (messageId != null) 'message_id': messageId,
      if (isGroup != null) 'is_group': isGroup,
      if (starredAt != null) 'starred_at': starredAt,
      if (compositeKey != null) 'composite_key': compositeKey,
    });
  }

  LocalStarredMessagesCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? userId,
      Value<String>? chatRoomId,
      Value<String>? messageId,
      Value<bool>? isGroup,
      Value<int>? starredAt,
      Value<String>? compositeKey}) {
    return LocalStarredMessagesCompanion(
      isarId: isarId ?? this.isarId,
      userId: userId ?? this.userId,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      messageId: messageId ?? this.messageId,
      isGroup: isGroup ?? this.isGroup,
      starredAt: starredAt ?? this.starredAt,
      compositeKey: compositeKey ?? this.compositeKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (chatRoomId.present) {
      map['chat_room_id'] = Variable<String>(chatRoomId.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (isGroup.present) {
      map['is_group'] = Variable<bool>(isGroup.value);
    }
    if (starredAt.present) {
      map['starred_at'] = Variable<int>(starredAt.value);
    }
    if (compositeKey.present) {
      map['composite_key'] = Variable<String>(compositeKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalStarredMessagesCompanion(')
          ..write('isarId: $isarId, ')
          ..write('userId: $userId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('messageId: $messageId, ')
          ..write('isGroup: $isGroup, ')
          ..write('starredAt: $starredAt, ')
          ..write('compositeKey: $compositeKey')
          ..write(')'))
        .toString();
  }
}

class $LocalOutboxItemsTable extends LocalOutboxItems
    with TableInfo<$LocalOutboxItemsTable, LocalOutboxItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalOutboxItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _attemptCountMeta =
      const VerificationMeta('attemptCount');
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
      'attempt_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _lastAttemptAtMeta =
      const VerificationMeta('lastAttemptAt');
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>('last_attempt_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _preChangeSnapshotJsonMeta =
      const VerificationMeta('preChangeSnapshotJson');
  @override
  late final GeneratedColumn<String> preChangeSnapshotJson =
      GeneratedColumn<String>('pre_change_snapshot_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
      'priority', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _maxAttemptsMeta =
      const VerificationMeta('maxAttempts');
  @override
  late final GeneratedColumn<int> maxAttempts = GeneratedColumn<int>(
      'max_attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(5));
  static const VerificationMeta _giveUpAtMeta =
      const VerificationMeta('giveUpAt');
  @override
  late final GeneratedColumn<DateTime> giveUpAt = GeneratedColumn<DateTime>(
      'give_up_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        entityType,
        entityId,
        payloadJson,
        attemptCount,
        createdAt,
        lastAttemptAt,
        lastError,
        preChangeSnapshotJson,
        priority,
        maxAttempts,
        giveUpAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_outbox_items';
  @override
  VerificationContext validateIntegrity(Insertable<LocalOutboxItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
          _attemptCountMeta,
          attemptCount.isAcceptableOrUnknown(
              data['attempt_count']!, _attemptCountMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
          _lastAttemptAtMeta,
          lastAttemptAt.isAcceptableOrUnknown(
              data['last_attempt_at']!, _lastAttemptAtMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('pre_change_snapshot_json')) {
      context.handle(
          _preChangeSnapshotJsonMeta,
          preChangeSnapshotJson.isAcceptableOrUnknown(
              data['pre_change_snapshot_json']!, _preChangeSnapshotJsonMeta));
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    }
    if (data.containsKey('max_attempts')) {
      context.handle(
          _maxAttemptsMeta,
          maxAttempts.isAcceptableOrUnknown(
              data['max_attempts']!, _maxAttemptsMeta));
    }
    if (data.containsKey('give_up_at')) {
      context.handle(_giveUpAtMeta,
          giveUpAt.isAcceptableOrUnknown(data['give_up_at']!, _giveUpAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalOutboxItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalOutboxItem(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id']),
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      attemptCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempt_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_attempt_at']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      preChangeSnapshotJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}pre_change_snapshot_json']),
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}priority'])!,
      maxAttempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}max_attempts'])!,
      giveUpAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}give_up_at']),
    );
  }

  @override
  $LocalOutboxItemsTable createAlias(String alias) {
    return $LocalOutboxItemsTable(attachedDatabase, alias);
  }
}

class LocalOutboxItem extends DataClass implements Insertable<LocalOutboxItem> {
  final int isarId;
  final String entityType;
  final String? entityId;
  final String payloadJson;
  final int attemptCount;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final String? lastError;
  final String? preChangeSnapshotJson;
  final int priority;
  final int maxAttempts;
  final DateTime? giveUpAt;
  const LocalOutboxItem(
      {required this.isarId,
      required this.entityType,
      this.entityId,
      required this.payloadJson,
      required this.attemptCount,
      required this.createdAt,
      this.lastAttemptAt,
      this.lastError,
      this.preChangeSnapshotJson,
      required this.priority,
      required this.maxAttempts,
      this.giveUpAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['entity_type'] = Variable<String>(entityType);
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<String>(entityId);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['attempt_count'] = Variable<int>(attemptCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || preChangeSnapshotJson != null) {
      map['pre_change_snapshot_json'] = Variable<String>(preChangeSnapshotJson);
    }
    map['priority'] = Variable<int>(priority);
    map['max_attempts'] = Variable<int>(maxAttempts);
    if (!nullToAbsent || giveUpAt != null) {
      map['give_up_at'] = Variable<DateTime>(giveUpAt);
    }
    return map;
  }

  LocalOutboxItemsCompanion toCompanion(bool nullToAbsent) {
    return LocalOutboxItemsCompanion(
      isarId: Value(isarId),
      entityType: Value(entityType),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      payloadJson: Value(payloadJson),
      attemptCount: Value(attemptCount),
      createdAt: Value(createdAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      preChangeSnapshotJson: preChangeSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(preChangeSnapshotJson),
      priority: Value(priority),
      maxAttempts: Value(maxAttempts),
      giveUpAt: giveUpAt == null && nullToAbsent
          ? const Value.absent()
          : Value(giveUpAt),
    );
  }

  factory LocalOutboxItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalOutboxItem(
      isarId: serializer.fromJson<int>(json['isarId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String?>(json['entityId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      preChangeSnapshotJson:
          serializer.fromJson<String?>(json['preChangeSnapshotJson']),
      priority: serializer.fromJson<int>(json['priority']),
      maxAttempts: serializer.fromJson<int>(json['maxAttempts']),
      giveUpAt: serializer.fromJson<DateTime?>(json['giveUpAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String?>(entityId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'preChangeSnapshotJson':
          serializer.toJson<String?>(preChangeSnapshotJson),
      'priority': serializer.toJson<int>(priority),
      'maxAttempts': serializer.toJson<int>(maxAttempts),
      'giveUpAt': serializer.toJson<DateTime?>(giveUpAt),
    };
  }

  LocalOutboxItem copyWith(
          {int? isarId,
          String? entityType,
          Value<String?> entityId = const Value.absent(),
          String? payloadJson,
          int? attemptCount,
          DateTime? createdAt,
          Value<DateTime?> lastAttemptAt = const Value.absent(),
          Value<String?> lastError = const Value.absent(),
          Value<String?> preChangeSnapshotJson = const Value.absent(),
          int? priority,
          int? maxAttempts,
          Value<DateTime?> giveUpAt = const Value.absent()}) =>
      LocalOutboxItem(
        isarId: isarId ?? this.isarId,
        entityType: entityType ?? this.entityType,
        entityId: entityId.present ? entityId.value : this.entityId,
        payloadJson: payloadJson ?? this.payloadJson,
        attemptCount: attemptCount ?? this.attemptCount,
        createdAt: createdAt ?? this.createdAt,
        lastAttemptAt:
            lastAttemptAt.present ? lastAttemptAt.value : this.lastAttemptAt,
        lastError: lastError.present ? lastError.value : this.lastError,
        preChangeSnapshotJson: preChangeSnapshotJson.present
            ? preChangeSnapshotJson.value
            : this.preChangeSnapshotJson,
        priority: priority ?? this.priority,
        maxAttempts: maxAttempts ?? this.maxAttempts,
        giveUpAt: giveUpAt.present ? giveUpAt.value : this.giveUpAt,
      );
  LocalOutboxItem copyWithCompanion(LocalOutboxItemsCompanion data) {
    return LocalOutboxItem(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      preChangeSnapshotJson: data.preChangeSnapshotJson.present
          ? data.preChangeSnapshotJson.value
          : this.preChangeSnapshotJson,
      priority: data.priority.present ? data.priority.value : this.priority,
      maxAttempts:
          data.maxAttempts.present ? data.maxAttempts.value : this.maxAttempts,
      giveUpAt: data.giveUpAt.present ? data.giveUpAt.value : this.giveUpAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalOutboxItem(')
          ..write('isarId: $isarId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('preChangeSnapshotJson: $preChangeSnapshotJson, ')
          ..write('priority: $priority, ')
          ..write('maxAttempts: $maxAttempts, ')
          ..write('giveUpAt: $giveUpAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      entityType,
      entityId,
      payloadJson,
      attemptCount,
      createdAt,
      lastAttemptAt,
      lastError,
      preChangeSnapshotJson,
      priority,
      maxAttempts,
      giveUpAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalOutboxItem &&
          other.isarId == this.isarId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.payloadJson == this.payloadJson &&
          other.attemptCount == this.attemptCount &&
          other.createdAt == this.createdAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.lastError == this.lastError &&
          other.preChangeSnapshotJson == this.preChangeSnapshotJson &&
          other.priority == this.priority &&
          other.maxAttempts == this.maxAttempts &&
          other.giveUpAt == this.giveUpAt);
}

class LocalOutboxItemsCompanion extends UpdateCompanion<LocalOutboxItem> {
  final Value<int> isarId;
  final Value<String> entityType;
  final Value<String?> entityId;
  final Value<String> payloadJson;
  final Value<int> attemptCount;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastAttemptAt;
  final Value<String?> lastError;
  final Value<String?> preChangeSnapshotJson;
  final Value<int> priority;
  final Value<int> maxAttempts;
  final Value<DateTime?> giveUpAt;
  const LocalOutboxItemsCompanion({
    this.isarId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.preChangeSnapshotJson = const Value.absent(),
    this.priority = const Value.absent(),
    this.maxAttempts = const Value.absent(),
    this.giveUpAt = const Value.absent(),
  });
  LocalOutboxItemsCompanion.insert({
    this.isarId = const Value.absent(),
    required String entityType,
    this.entityId = const Value.absent(),
    required String payloadJson,
    this.attemptCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.preChangeSnapshotJson = const Value.absent(),
    this.priority = const Value.absent(),
    this.maxAttempts = const Value.absent(),
    this.giveUpAt = const Value.absent(),
  })  : entityType = Value(entityType),
        payloadJson = Value(payloadJson);
  static Insertable<LocalOutboxItem> custom({
    Expression<int>? isarId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? payloadJson,
    Expression<int>? attemptCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<String>? lastError,
    Expression<String>? preChangeSnapshotJson,
    Expression<int>? priority,
    Expression<int>? maxAttempts,
    Expression<DateTime>? giveUpAt,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (createdAt != null) 'created_at': createdAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (preChangeSnapshotJson != null)
        'pre_change_snapshot_json': preChangeSnapshotJson,
      if (priority != null) 'priority': priority,
      if (maxAttempts != null) 'max_attempts': maxAttempts,
      if (giveUpAt != null) 'give_up_at': giveUpAt,
    });
  }

  LocalOutboxItemsCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? entityType,
      Value<String?>? entityId,
      Value<String>? payloadJson,
      Value<int>? attemptCount,
      Value<DateTime>? createdAt,
      Value<DateTime?>? lastAttemptAt,
      Value<String?>? lastError,
      Value<String?>? preChangeSnapshotJson,
      Value<int>? priority,
      Value<int>? maxAttempts,
      Value<DateTime?>? giveUpAt}) {
    return LocalOutboxItemsCompanion(
      isarId: isarId ?? this.isarId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      payloadJson: payloadJson ?? this.payloadJson,
      attemptCount: attemptCount ?? this.attemptCount,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastError: lastError ?? this.lastError,
      preChangeSnapshotJson:
          preChangeSnapshotJson ?? this.preChangeSnapshotJson,
      priority: priority ?? this.priority,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      giveUpAt: giveUpAt ?? this.giveUpAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (preChangeSnapshotJson.present) {
      map['pre_change_snapshot_json'] =
          Variable<String>(preChangeSnapshotJson.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (maxAttempts.present) {
      map['max_attempts'] = Variable<int>(maxAttempts.value);
    }
    if (giveUpAt.present) {
      map['give_up_at'] = Variable<DateTime>(giveUpAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalOutboxItemsCompanion(')
          ..write('isarId: $isarId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('preChangeSnapshotJson: $preChangeSnapshotJson, ')
          ..write('priority: $priority, ')
          ..write('maxAttempts: $maxAttempts, ')
          ..write('giveUpAt: $giveUpAt')
          ..write(')'))
        .toString();
  }
}

class $LocalAppSettingsTablesTable extends LocalAppSettingsTables
    with TableInfo<$LocalAppSettingsTablesTable, LocalAppSettingsTable> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAppSettingsTablesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
      'notifications_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notifications_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _messagePreviewsMeta =
      const VerificationMeta('messagePreviews');
  @override
  late final GeneratedColumn<bool> messagePreviews = GeneratedColumn<bool>(
      'message_previews', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("message_previews" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _callNotificationsMeta =
      const VerificationMeta('callNotifications');
  @override
  late final GeneratedColumn<bool> callNotifications = GeneratedColumn<bool>(
      'call_notifications', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("call_notifications" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _showLastSeenMeta =
      const VerificationMeta('showLastSeen');
  @override
  late final GeneratedColumn<bool> showLastSeen = GeneratedColumn<bool>(
      'show_last_seen', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("show_last_seen" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _showProfilePhotoMeta =
      const VerificationMeta('showProfilePhoto');
  @override
  late final GeneratedColumn<bool> showProfilePhoto = GeneratedColumn<bool>(
      'show_profile_photo', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("show_profile_photo" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _showStatusMeta =
      const VerificationMeta('showStatus');
  @override
  late final GeneratedColumn<bool> showStatus = GeneratedColumn<bool>(
      'show_status', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("show_status" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _chatFontSizeMeta =
      const VerificationMeta('chatFontSize');
  @override
  late final GeneratedColumn<double> chatFontSize = GeneratedColumn<double>(
      'chat_font_size', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(14.0));
  static const VerificationMeta _wallpaperMeta =
      const VerificationMeta('wallpaper');
  @override
  late final GeneratedColumn<String> wallpaper = GeneratedColumn<String>(
      'wallpaper', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        userId,
        notificationsEnabled,
        messagePreviews,
        callNotifications,
        showLastSeen,
        showProfilePhoto,
        showStatus,
        chatFontSize,
        wallpaper,
        version,
        updatedAt,
        lastSyncedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_app_settings';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalAppSettingsTable> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
          _notificationsEnabledMeta,
          notificationsEnabled.isAcceptableOrUnknown(
              data['notifications_enabled']!, _notificationsEnabledMeta));
    }
    if (data.containsKey('message_previews')) {
      context.handle(
          _messagePreviewsMeta,
          messagePreviews.isAcceptableOrUnknown(
              data['message_previews']!, _messagePreviewsMeta));
    }
    if (data.containsKey('call_notifications')) {
      context.handle(
          _callNotificationsMeta,
          callNotifications.isAcceptableOrUnknown(
              data['call_notifications']!, _callNotificationsMeta));
    }
    if (data.containsKey('show_last_seen')) {
      context.handle(
          _showLastSeenMeta,
          showLastSeen.isAcceptableOrUnknown(
              data['show_last_seen']!, _showLastSeenMeta));
    }
    if (data.containsKey('show_profile_photo')) {
      context.handle(
          _showProfilePhotoMeta,
          showProfilePhoto.isAcceptableOrUnknown(
              data['show_profile_photo']!, _showProfilePhotoMeta));
    }
    if (data.containsKey('show_status')) {
      context.handle(
          _showStatusMeta,
          showStatus.isAcceptableOrUnknown(
              data['show_status']!, _showStatusMeta));
    }
    if (data.containsKey('chat_font_size')) {
      context.handle(
          _chatFontSizeMeta,
          chatFontSize.isAcceptableOrUnknown(
              data['chat_font_size']!, _chatFontSizeMeta));
    }
    if (data.containsKey('wallpaper')) {
      context.handle(_wallpaperMeta,
          wallpaper.isAcceptableOrUnknown(data['wallpaper']!, _wallpaperMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalAppSettingsTable map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAppSettingsTable(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}notifications_enabled'])!,
      messagePreviews: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}message_previews'])!,
      callNotifications: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}call_notifications'])!,
      showLastSeen: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}show_last_seen'])!,
      showProfilePhoto: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}show_profile_photo'])!,
      showStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}show_status'])!,
      chatFontSize: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}chat_font_size'])!,
      wallpaper: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wallpaper'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at']),
    );
  }

  @override
  $LocalAppSettingsTablesTable createAlias(String alias) {
    return $LocalAppSettingsTablesTable(attachedDatabase, alias);
  }
}

class LocalAppSettingsTable extends DataClass
    implements Insertable<LocalAppSettingsTable> {
  final int isarId;
  final String userId;
  final bool notificationsEnabled;
  final bool messagePreviews;
  final bool callNotifications;
  final bool showLastSeen;
  final bool showProfilePhoto;
  final bool showStatus;
  final double chatFontSize;
  final String wallpaper;
  final int version;
  final DateTime updatedAt;
  final DateTime? lastSyncedAt;
  const LocalAppSettingsTable(
      {required this.isarId,
      required this.userId,
      required this.notificationsEnabled,
      required this.messagePreviews,
      required this.callNotifications,
      required this.showLastSeen,
      required this.showProfilePhoto,
      required this.showStatus,
      required this.chatFontSize,
      required this.wallpaper,
      required this.version,
      required this.updatedAt,
      this.lastSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['user_id'] = Variable<String>(userId);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['message_previews'] = Variable<bool>(messagePreviews);
    map['call_notifications'] = Variable<bool>(callNotifications);
    map['show_last_seen'] = Variable<bool>(showLastSeen);
    map['show_profile_photo'] = Variable<bool>(showProfilePhoto);
    map['show_status'] = Variable<bool>(showStatus);
    map['chat_font_size'] = Variable<double>(chatFontSize);
    map['wallpaper'] = Variable<String>(wallpaper);
    map['version'] = Variable<int>(version);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    return map;
  }

  LocalAppSettingsTablesCompanion toCompanion(bool nullToAbsent) {
    return LocalAppSettingsTablesCompanion(
      isarId: Value(isarId),
      userId: Value(userId),
      notificationsEnabled: Value(notificationsEnabled),
      messagePreviews: Value(messagePreviews),
      callNotifications: Value(callNotifications),
      showLastSeen: Value(showLastSeen),
      showProfilePhoto: Value(showProfilePhoto),
      showStatus: Value(showStatus),
      chatFontSize: Value(chatFontSize),
      wallpaper: Value(wallpaper),
      version: Value(version),
      updatedAt: Value(updatedAt),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
    );
  }

  factory LocalAppSettingsTable.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAppSettingsTable(
      isarId: serializer.fromJson<int>(json['isarId']),
      userId: serializer.fromJson<String>(json['userId']),
      notificationsEnabled:
          serializer.fromJson<bool>(json['notificationsEnabled']),
      messagePreviews: serializer.fromJson<bool>(json['messagePreviews']),
      callNotifications: serializer.fromJson<bool>(json['callNotifications']),
      showLastSeen: serializer.fromJson<bool>(json['showLastSeen']),
      showProfilePhoto: serializer.fromJson<bool>(json['showProfilePhoto']),
      showStatus: serializer.fromJson<bool>(json['showStatus']),
      chatFontSize: serializer.fromJson<double>(json['chatFontSize']),
      wallpaper: serializer.fromJson<String>(json['wallpaper']),
      version: serializer.fromJson<int>(json['version']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'userId': serializer.toJson<String>(userId),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'messagePreviews': serializer.toJson<bool>(messagePreviews),
      'callNotifications': serializer.toJson<bool>(callNotifications),
      'showLastSeen': serializer.toJson<bool>(showLastSeen),
      'showProfilePhoto': serializer.toJson<bool>(showProfilePhoto),
      'showStatus': serializer.toJson<bool>(showStatus),
      'chatFontSize': serializer.toJson<double>(chatFontSize),
      'wallpaper': serializer.toJson<String>(wallpaper),
      'version': serializer.toJson<int>(version),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
    };
  }

  LocalAppSettingsTable copyWith(
          {int? isarId,
          String? userId,
          bool? notificationsEnabled,
          bool? messagePreviews,
          bool? callNotifications,
          bool? showLastSeen,
          bool? showProfilePhoto,
          bool? showStatus,
          double? chatFontSize,
          String? wallpaper,
          int? version,
          DateTime? updatedAt,
          Value<DateTime?> lastSyncedAt = const Value.absent()}) =>
      LocalAppSettingsTable(
        isarId: isarId ?? this.isarId,
        userId: userId ?? this.userId,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        messagePreviews: messagePreviews ?? this.messagePreviews,
        callNotifications: callNotifications ?? this.callNotifications,
        showLastSeen: showLastSeen ?? this.showLastSeen,
        showProfilePhoto: showProfilePhoto ?? this.showProfilePhoto,
        showStatus: showStatus ?? this.showStatus,
        chatFontSize: chatFontSize ?? this.chatFontSize,
        wallpaper: wallpaper ?? this.wallpaper,
        version: version ?? this.version,
        updatedAt: updatedAt ?? this.updatedAt,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
      );
  LocalAppSettingsTable copyWithCompanion(
      LocalAppSettingsTablesCompanion data) {
    return LocalAppSettingsTable(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      userId: data.userId.present ? data.userId.value : this.userId,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      messagePreviews: data.messagePreviews.present
          ? data.messagePreviews.value
          : this.messagePreviews,
      callNotifications: data.callNotifications.present
          ? data.callNotifications.value
          : this.callNotifications,
      showLastSeen: data.showLastSeen.present
          ? data.showLastSeen.value
          : this.showLastSeen,
      showProfilePhoto: data.showProfilePhoto.present
          ? data.showProfilePhoto.value
          : this.showProfilePhoto,
      showStatus:
          data.showStatus.present ? data.showStatus.value : this.showStatus,
      chatFontSize: data.chatFontSize.present
          ? data.chatFontSize.value
          : this.chatFontSize,
      wallpaper: data.wallpaper.present ? data.wallpaper.value : this.wallpaper,
      version: data.version.present ? data.version.value : this.version,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAppSettingsTable(')
          ..write('isarId: $isarId, ')
          ..write('userId: $userId, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('messagePreviews: $messagePreviews, ')
          ..write('callNotifications: $callNotifications, ')
          ..write('showLastSeen: $showLastSeen, ')
          ..write('showProfilePhoto: $showProfilePhoto, ')
          ..write('showStatus: $showStatus, ')
          ..write('chatFontSize: $chatFontSize, ')
          ..write('wallpaper: $wallpaper, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      userId,
      notificationsEnabled,
      messagePreviews,
      callNotifications,
      showLastSeen,
      showProfilePhoto,
      showStatus,
      chatFontSize,
      wallpaper,
      version,
      updatedAt,
      lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAppSettingsTable &&
          other.isarId == this.isarId &&
          other.userId == this.userId &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.messagePreviews == this.messagePreviews &&
          other.callNotifications == this.callNotifications &&
          other.showLastSeen == this.showLastSeen &&
          other.showProfilePhoto == this.showProfilePhoto &&
          other.showStatus == this.showStatus &&
          other.chatFontSize == this.chatFontSize &&
          other.wallpaper == this.wallpaper &&
          other.version == this.version &&
          other.updatedAt == this.updatedAt &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class LocalAppSettingsTablesCompanion
    extends UpdateCompanion<LocalAppSettingsTable> {
  final Value<int> isarId;
  final Value<String> userId;
  final Value<bool> notificationsEnabled;
  final Value<bool> messagePreviews;
  final Value<bool> callNotifications;
  final Value<bool> showLastSeen;
  final Value<bool> showProfilePhoto;
  final Value<bool> showStatus;
  final Value<double> chatFontSize;
  final Value<String> wallpaper;
  final Value<int> version;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastSyncedAt;
  const LocalAppSettingsTablesCompanion({
    this.isarId = const Value.absent(),
    this.userId = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.messagePreviews = const Value.absent(),
    this.callNotifications = const Value.absent(),
    this.showLastSeen = const Value.absent(),
    this.showProfilePhoto = const Value.absent(),
    this.showStatus = const Value.absent(),
    this.chatFontSize = const Value.absent(),
    this.wallpaper = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
  });
  LocalAppSettingsTablesCompanion.insert({
    this.isarId = const Value.absent(),
    required String userId,
    this.notificationsEnabled = const Value.absent(),
    this.messagePreviews = const Value.absent(),
    this.callNotifications = const Value.absent(),
    this.showLastSeen = const Value.absent(),
    this.showProfilePhoto = const Value.absent(),
    this.showStatus = const Value.absent(),
    this.chatFontSize = const Value.absent(),
    this.wallpaper = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<LocalAppSettingsTable> custom({
    Expression<int>? isarId,
    Expression<String>? userId,
    Expression<bool>? notificationsEnabled,
    Expression<bool>? messagePreviews,
    Expression<bool>? callNotifications,
    Expression<bool>? showLastSeen,
    Expression<bool>? showProfilePhoto,
    Expression<bool>? showStatus,
    Expression<double>? chatFontSize,
    Expression<String>? wallpaper,
    Expression<int>? version,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastSyncedAt,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (userId != null) 'user_id': userId,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (messagePreviews != null) 'message_previews': messagePreviews,
      if (callNotifications != null) 'call_notifications': callNotifications,
      if (showLastSeen != null) 'show_last_seen': showLastSeen,
      if (showProfilePhoto != null) 'show_profile_photo': showProfilePhoto,
      if (showStatus != null) 'show_status': showStatus,
      if (chatFontSize != null) 'chat_font_size': chatFontSize,
      if (wallpaper != null) 'wallpaper': wallpaper,
      if (version != null) 'version': version,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
    });
  }

  LocalAppSettingsTablesCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? userId,
      Value<bool>? notificationsEnabled,
      Value<bool>? messagePreviews,
      Value<bool>? callNotifications,
      Value<bool>? showLastSeen,
      Value<bool>? showProfilePhoto,
      Value<bool>? showStatus,
      Value<double>? chatFontSize,
      Value<String>? wallpaper,
      Value<int>? version,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? lastSyncedAt}) {
    return LocalAppSettingsTablesCompanion(
      isarId: isarId ?? this.isarId,
      userId: userId ?? this.userId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      messagePreviews: messagePreviews ?? this.messagePreviews,
      callNotifications: callNotifications ?? this.callNotifications,
      showLastSeen: showLastSeen ?? this.showLastSeen,
      showProfilePhoto: showProfilePhoto ?? this.showProfilePhoto,
      showStatus: showStatus ?? this.showStatus,
      chatFontSize: chatFontSize ?? this.chatFontSize,
      wallpaper: wallpaper ?? this.wallpaper,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (messagePreviews.present) {
      map['message_previews'] = Variable<bool>(messagePreviews.value);
    }
    if (callNotifications.present) {
      map['call_notifications'] = Variable<bool>(callNotifications.value);
    }
    if (showLastSeen.present) {
      map['show_last_seen'] = Variable<bool>(showLastSeen.value);
    }
    if (showProfilePhoto.present) {
      map['show_profile_photo'] = Variable<bool>(showProfilePhoto.value);
    }
    if (showStatus.present) {
      map['show_status'] = Variable<bool>(showStatus.value);
    }
    if (chatFontSize.present) {
      map['chat_font_size'] = Variable<double>(chatFontSize.value);
    }
    if (wallpaper.present) {
      map['wallpaper'] = Variable<String>(wallpaper.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAppSettingsTablesCompanion(')
          ..write('isarId: $isarId, ')
          ..write('userId: $userId, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('messagePreviews: $messagePreviews, ')
          ..write('callNotifications: $callNotifications, ')
          ..write('showLastSeen: $showLastSeen, ')
          ..write('showProfilePhoto: $showProfilePhoto, ')
          ..write('showStatus: $showStatus, ')
          ..write('chatFontSize: $chatFontSize, ')
          ..write('wallpaper: $wallpaper, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalCallLogModelsTable extends LocalCallLogModels
    with TableInfo<$LocalCallLogModelsTable, LocalCallLogModel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCallLogModelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _callIdMeta = const VerificationMeta('callId');
  @override
  late final GeneratedColumn<String> callId = GeneratedColumn<String>(
      'call_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _ownerIdMeta =
      const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
      'owner_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _callerIdMeta =
      const VerificationMeta('callerId');
  @override
  late final GeneratedColumn<String> callerId = GeneratedColumn<String>(
      'caller_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _calleeIdMeta =
      const VerificationMeta('calleeId');
  @override
  late final GeneratedColumn<String> calleeId = GeneratedColumn<String>(
      'callee_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isOutgoingMeta =
      const VerificationMeta('isOutgoing');
  @override
  late final GeneratedColumn<bool> isOutgoing = GeneratedColumn<bool>(
      'is_outgoing', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_outgoing" IN (0, 1))'));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _durationSecondsMeta =
      const VerificationMeta('durationSeconds');
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
      'duration_seconds', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _callTypeMeta =
      const VerificationMeta('callType');
  @override
  late final GeneratedColumn<String> callType = GeneratedColumn<String>(
      'call_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isGroupMeta =
      const VerificationMeta('isGroup');
  @override
  late final GeneratedColumn<bool> isGroup = GeneratedColumn<bool>(
      'is_group', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_group" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _contactIdMeta =
      const VerificationMeta('contactId');
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
      'contact_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
      'synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        callId,
        ownerId,
        callerId,
        calleeId,
        isOutgoing,
        timestamp,
        updatedAt,
        durationSeconds,
        status,
        callType,
        isGroup,
        contactId,
        synced
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_call_log_models';
  @override
  VerificationContext validateIntegrity(Insertable<LocalCallLogModel> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('call_id')) {
      context.handle(_callIdMeta,
          callId.isAcceptableOrUnknown(data['call_id']!, _callIdMeta));
    } else if (isInserting) {
      context.missing(_callIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta,
          ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('caller_id')) {
      context.handle(_callerIdMeta,
          callerId.isAcceptableOrUnknown(data['caller_id']!, _callerIdMeta));
    }
    if (data.containsKey('callee_id')) {
      context.handle(_calleeIdMeta,
          calleeId.isAcceptableOrUnknown(data['callee_id']!, _calleeIdMeta));
    }
    if (data.containsKey('is_outgoing')) {
      context.handle(
          _isOutgoingMeta,
          isOutgoing.isAcceptableOrUnknown(
              data['is_outgoing']!, _isOutgoingMeta));
    } else if (isInserting) {
      context.missing(_isOutgoingMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
          _durationSecondsMeta,
          durationSeconds.isAcceptableOrUnknown(
              data['duration_seconds']!, _durationSecondsMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('call_type')) {
      context.handle(_callTypeMeta,
          callType.isAcceptableOrUnknown(data['call_type']!, _callTypeMeta));
    } else if (isInserting) {
      context.missing(_callTypeMeta);
    }
    if (data.containsKey('is_group')) {
      context.handle(_isGroupMeta,
          isGroup.isAcceptableOrUnknown(data['is_group']!, _isGroupMeta));
    }
    if (data.containsKey('contact_id')) {
      context.handle(_contactIdMeta,
          contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta));
    }
    if (data.containsKey('synced')) {
      context.handle(_syncedMeta,
          synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalCallLogModel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCallLogModel(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      callId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}call_id'])!,
      ownerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      callerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}caller_id']),
      calleeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}callee_id']),
      isOutgoing: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_outgoing'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      durationSeconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_seconds']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      callType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}call_type'])!,
      isGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_group'])!,
      contactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_id']),
      synced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}synced'])!,
    );
  }

  @override
  $LocalCallLogModelsTable createAlias(String alias) {
    return $LocalCallLogModelsTable(attachedDatabase, alias);
  }
}

class LocalCallLogModel extends DataClass
    implements Insertable<LocalCallLogModel> {
  final int isarId;
  final String callId;
  final String ownerId;
  final String? callerId;
  final String? calleeId;
  final bool isOutgoing;
  final DateTime timestamp;
  final DateTime updatedAt;
  final int? durationSeconds;
  final String status;
  final String callType;
  final bool isGroup;
  final String? contactId;
  final bool synced;
  const LocalCallLogModel(
      {required this.isarId,
      required this.callId,
      required this.ownerId,
      this.callerId,
      this.calleeId,
      required this.isOutgoing,
      required this.timestamp,
      required this.updatedAt,
      this.durationSeconds,
      required this.status,
      required this.callType,
      required this.isGroup,
      this.contactId,
      required this.synced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['call_id'] = Variable<String>(callId);
    map['owner_id'] = Variable<String>(ownerId);
    if (!nullToAbsent || callerId != null) {
      map['caller_id'] = Variable<String>(callerId);
    }
    if (!nullToAbsent || calleeId != null) {
      map['callee_id'] = Variable<String>(calleeId);
    }
    map['is_outgoing'] = Variable<bool>(isOutgoing);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    map['status'] = Variable<String>(status);
    map['call_type'] = Variable<String>(callType);
    map['is_group'] = Variable<bool>(isGroup);
    if (!nullToAbsent || contactId != null) {
      map['contact_id'] = Variable<String>(contactId);
    }
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  LocalCallLogModelsCompanion toCompanion(bool nullToAbsent) {
    return LocalCallLogModelsCompanion(
      isarId: Value(isarId),
      callId: Value(callId),
      ownerId: Value(ownerId),
      callerId: callerId == null && nullToAbsent
          ? const Value.absent()
          : Value(callerId),
      calleeId: calleeId == null && nullToAbsent
          ? const Value.absent()
          : Value(calleeId),
      isOutgoing: Value(isOutgoing),
      timestamp: Value(timestamp),
      updatedAt: Value(updatedAt),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      status: Value(status),
      callType: Value(callType),
      isGroup: Value(isGroup),
      contactId: contactId == null && nullToAbsent
          ? const Value.absent()
          : Value(contactId),
      synced: Value(synced),
    );
  }

  factory LocalCallLogModel.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCallLogModel(
      isarId: serializer.fromJson<int>(json['isarId']),
      callId: serializer.fromJson<String>(json['callId']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      callerId: serializer.fromJson<String?>(json['callerId']),
      calleeId: serializer.fromJson<String?>(json['calleeId']),
      isOutgoing: serializer.fromJson<bool>(json['isOutgoing']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      status: serializer.fromJson<String>(json['status']),
      callType: serializer.fromJson<String>(json['callType']),
      isGroup: serializer.fromJson<bool>(json['isGroup']),
      contactId: serializer.fromJson<String?>(json['contactId']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'callId': serializer.toJson<String>(callId),
      'ownerId': serializer.toJson<String>(ownerId),
      'callerId': serializer.toJson<String?>(callerId),
      'calleeId': serializer.toJson<String?>(calleeId),
      'isOutgoing': serializer.toJson<bool>(isOutgoing),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'status': serializer.toJson<String>(status),
      'callType': serializer.toJson<String>(callType),
      'isGroup': serializer.toJson<bool>(isGroup),
      'contactId': serializer.toJson<String?>(contactId),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  LocalCallLogModel copyWith(
          {int? isarId,
          String? callId,
          String? ownerId,
          Value<String?> callerId = const Value.absent(),
          Value<String?> calleeId = const Value.absent(),
          bool? isOutgoing,
          DateTime? timestamp,
          DateTime? updatedAt,
          Value<int?> durationSeconds = const Value.absent(),
          String? status,
          String? callType,
          bool? isGroup,
          Value<String?> contactId = const Value.absent(),
          bool? synced}) =>
      LocalCallLogModel(
        isarId: isarId ?? this.isarId,
        callId: callId ?? this.callId,
        ownerId: ownerId ?? this.ownerId,
        callerId: callerId.present ? callerId.value : this.callerId,
        calleeId: calleeId.present ? calleeId.value : this.calleeId,
        isOutgoing: isOutgoing ?? this.isOutgoing,
        timestamp: timestamp ?? this.timestamp,
        updatedAt: updatedAt ?? this.updatedAt,
        durationSeconds: durationSeconds.present
            ? durationSeconds.value
            : this.durationSeconds,
        status: status ?? this.status,
        callType: callType ?? this.callType,
        isGroup: isGroup ?? this.isGroup,
        contactId: contactId.present ? contactId.value : this.contactId,
        synced: synced ?? this.synced,
      );
  LocalCallLogModel copyWithCompanion(LocalCallLogModelsCompanion data) {
    return LocalCallLogModel(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      callId: data.callId.present ? data.callId.value : this.callId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      callerId: data.callerId.present ? data.callerId.value : this.callerId,
      calleeId: data.calleeId.present ? data.calleeId.value : this.calleeId,
      isOutgoing:
          data.isOutgoing.present ? data.isOutgoing.value : this.isOutgoing,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      status: data.status.present ? data.status.value : this.status,
      callType: data.callType.present ? data.callType.value : this.callType,
      isGroup: data.isGroup.present ? data.isGroup.value : this.isGroup,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCallLogModel(')
          ..write('isarId: $isarId, ')
          ..write('callId: $callId, ')
          ..write('ownerId: $ownerId, ')
          ..write('callerId: $callerId, ')
          ..write('calleeId: $calleeId, ')
          ..write('isOutgoing: $isOutgoing, ')
          ..write('timestamp: $timestamp, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('status: $status, ')
          ..write('callType: $callType, ')
          ..write('isGroup: $isGroup, ')
          ..write('contactId: $contactId, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      callId,
      ownerId,
      callerId,
      calleeId,
      isOutgoing,
      timestamp,
      updatedAt,
      durationSeconds,
      status,
      callType,
      isGroup,
      contactId,
      synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCallLogModel &&
          other.isarId == this.isarId &&
          other.callId == this.callId &&
          other.ownerId == this.ownerId &&
          other.callerId == this.callerId &&
          other.calleeId == this.calleeId &&
          other.isOutgoing == this.isOutgoing &&
          other.timestamp == this.timestamp &&
          other.updatedAt == this.updatedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.status == this.status &&
          other.callType == this.callType &&
          other.isGroup == this.isGroup &&
          other.contactId == this.contactId &&
          other.synced == this.synced);
}

class LocalCallLogModelsCompanion extends UpdateCompanion<LocalCallLogModel> {
  final Value<int> isarId;
  final Value<String> callId;
  final Value<String> ownerId;
  final Value<String?> callerId;
  final Value<String?> calleeId;
  final Value<bool> isOutgoing;
  final Value<DateTime> timestamp;
  final Value<DateTime> updatedAt;
  final Value<int?> durationSeconds;
  final Value<String> status;
  final Value<String> callType;
  final Value<bool> isGroup;
  final Value<String?> contactId;
  final Value<bool> synced;
  const LocalCallLogModelsCompanion({
    this.isarId = const Value.absent(),
    this.callId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.callerId = const Value.absent(),
    this.calleeId = const Value.absent(),
    this.isOutgoing = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.status = const Value.absent(),
    this.callType = const Value.absent(),
    this.isGroup = const Value.absent(),
    this.contactId = const Value.absent(),
    this.synced = const Value.absent(),
  });
  LocalCallLogModelsCompanion.insert({
    this.isarId = const Value.absent(),
    required String callId,
    required String ownerId,
    this.callerId = const Value.absent(),
    this.calleeId = const Value.absent(),
    required bool isOutgoing,
    required DateTime timestamp,
    required DateTime updatedAt,
    this.durationSeconds = const Value.absent(),
    required String status,
    required String callType,
    this.isGroup = const Value.absent(),
    this.contactId = const Value.absent(),
    this.synced = const Value.absent(),
  })  : callId = Value(callId),
        ownerId = Value(ownerId),
        isOutgoing = Value(isOutgoing),
        timestamp = Value(timestamp),
        updatedAt = Value(updatedAt),
        status = Value(status),
        callType = Value(callType);
  static Insertable<LocalCallLogModel> custom({
    Expression<int>? isarId,
    Expression<String>? callId,
    Expression<String>? ownerId,
    Expression<String>? callerId,
    Expression<String>? calleeId,
    Expression<bool>? isOutgoing,
    Expression<DateTime>? timestamp,
    Expression<DateTime>? updatedAt,
    Expression<int>? durationSeconds,
    Expression<String>? status,
    Expression<String>? callType,
    Expression<bool>? isGroup,
    Expression<String>? contactId,
    Expression<bool>? synced,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (callId != null) 'call_id': callId,
      if (ownerId != null) 'owner_id': ownerId,
      if (callerId != null) 'caller_id': callerId,
      if (calleeId != null) 'callee_id': calleeId,
      if (isOutgoing != null) 'is_outgoing': isOutgoing,
      if (timestamp != null) 'timestamp': timestamp,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (status != null) 'status': status,
      if (callType != null) 'call_type': callType,
      if (isGroup != null) 'is_group': isGroup,
      if (contactId != null) 'contact_id': contactId,
      if (synced != null) 'synced': synced,
    });
  }

  LocalCallLogModelsCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? callId,
      Value<String>? ownerId,
      Value<String?>? callerId,
      Value<String?>? calleeId,
      Value<bool>? isOutgoing,
      Value<DateTime>? timestamp,
      Value<DateTime>? updatedAt,
      Value<int?>? durationSeconds,
      Value<String>? status,
      Value<String>? callType,
      Value<bool>? isGroup,
      Value<String?>? contactId,
      Value<bool>? synced}) {
    return LocalCallLogModelsCompanion(
      isarId: isarId ?? this.isarId,
      callId: callId ?? this.callId,
      ownerId: ownerId ?? this.ownerId,
      callerId: callerId ?? this.callerId,
      calleeId: calleeId ?? this.calleeId,
      isOutgoing: isOutgoing ?? this.isOutgoing,
      timestamp: timestamp ?? this.timestamp,
      updatedAt: updatedAt ?? this.updatedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      status: status ?? this.status,
      callType: callType ?? this.callType,
      isGroup: isGroup ?? this.isGroup,
      contactId: contactId ?? this.contactId,
      synced: synced ?? this.synced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (callId.present) {
      map['call_id'] = Variable<String>(callId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (callerId.present) {
      map['caller_id'] = Variable<String>(callerId.value);
    }
    if (calleeId.present) {
      map['callee_id'] = Variable<String>(calleeId.value);
    }
    if (isOutgoing.present) {
      map['is_outgoing'] = Variable<bool>(isOutgoing.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (callType.present) {
      map['call_type'] = Variable<String>(callType.value);
    }
    if (isGroup.present) {
      map['is_group'] = Variable<bool>(isGroup.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCallLogModelsCompanion(')
          ..write('isarId: $isarId, ')
          ..write('callId: $callId, ')
          ..write('ownerId: $ownerId, ')
          ..write('callerId: $callerId, ')
          ..write('calleeId: $calleeId, ')
          ..write('isOutgoing: $isOutgoing, ')
          ..write('timestamp: $timestamp, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('status: $status, ')
          ..write('callType: $callType, ')
          ..write('isGroup: $isGroup, ')
          ..write('contactId: $contactId, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }
}

class $LocalChatParticipantsTable extends LocalChatParticipants
    with TableInfo<$LocalChatParticipantsTable, LocalChatParticipant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalChatParticipantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chatRoomIdMeta =
      const VerificationMeta('chatRoomId');
  @override
  late final GeneratedColumn<String> chatRoomId = GeneratedColumn<String>(
      'chat_room_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('member'));
  static const VerificationMeta _mutedMeta = const VerificationMeta('muted');
  @override
  late final GeneratedColumn<bool> muted = GeneratedColumn<bool>(
      'muted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("muted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _customNicknameMeta =
      const VerificationMeta('customNickname');
  @override
  late final GeneratedColumn<String> customNickname = GeneratedColumn<String>(
      'custom_nickname', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _joinedAtMeta =
      const VerificationMeta('joinedAt');
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
      'joined_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        chatRoomId,
        userId,
        role,
        muted,
        customNickname,
        joinedAt,
        updatedAt,
        lastSyncedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_chat_participants';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalChatParticipant> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('chat_room_id')) {
      context.handle(
          _chatRoomIdMeta,
          chatRoomId.isAcceptableOrUnknown(
              data['chat_room_id']!, _chatRoomIdMeta));
    } else if (isInserting) {
      context.missing(_chatRoomIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    }
    if (data.containsKey('muted')) {
      context.handle(
          _mutedMeta, muted.isAcceptableOrUnknown(data['muted']!, _mutedMeta));
    }
    if (data.containsKey('custom_nickname')) {
      context.handle(
          _customNicknameMeta,
          customNickname.isAcceptableOrUnknown(
              data['custom_nickname']!, _customNicknameMeta));
    }
    if (data.containsKey('joined_at')) {
      context.handle(_joinedAtMeta,
          joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalChatParticipant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalChatParticipant(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      chatRoomId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chat_room_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      muted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}muted'])!,
      customNickname: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}custom_nickname']),
      joinedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}joined_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at']),
    );
  }

  @override
  $LocalChatParticipantsTable createAlias(String alias) {
    return $LocalChatParticipantsTable(attachedDatabase, alias);
  }
}

class LocalChatParticipant extends DataClass
    implements Insertable<LocalChatParticipant> {
  final int isarId;
  final String chatRoomId;
  final String userId;
  final String role;
  final bool muted;
  final String? customNickname;
  final DateTime joinedAt;
  final DateTime updatedAt;
  final DateTime? lastSyncedAt;
  const LocalChatParticipant(
      {required this.isarId,
      required this.chatRoomId,
      required this.userId,
      required this.role,
      required this.muted,
      this.customNickname,
      required this.joinedAt,
      required this.updatedAt,
      this.lastSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['chat_room_id'] = Variable<String>(chatRoomId);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['muted'] = Variable<bool>(muted);
    if (!nullToAbsent || customNickname != null) {
      map['custom_nickname'] = Variable<String>(customNickname);
    }
    map['joined_at'] = Variable<DateTime>(joinedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    return map;
  }

  LocalChatParticipantsCompanion toCompanion(bool nullToAbsent) {
    return LocalChatParticipantsCompanion(
      isarId: Value(isarId),
      chatRoomId: Value(chatRoomId),
      userId: Value(userId),
      role: Value(role),
      muted: Value(muted),
      customNickname: customNickname == null && nullToAbsent
          ? const Value.absent()
          : Value(customNickname),
      joinedAt: Value(joinedAt),
      updatedAt: Value(updatedAt),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
    );
  }

  factory LocalChatParticipant.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalChatParticipant(
      isarId: serializer.fromJson<int>(json['isarId']),
      chatRoomId: serializer.fromJson<String>(json['chatRoomId']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      muted: serializer.fromJson<bool>(json['muted']),
      customNickname: serializer.fromJson<String?>(json['customNickname']),
      joinedAt: serializer.fromJson<DateTime>(json['joinedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'chatRoomId': serializer.toJson<String>(chatRoomId),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'muted': serializer.toJson<bool>(muted),
      'customNickname': serializer.toJson<String?>(customNickname),
      'joinedAt': serializer.toJson<DateTime>(joinedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
    };
  }

  LocalChatParticipant copyWith(
          {int? isarId,
          String? chatRoomId,
          String? userId,
          String? role,
          bool? muted,
          Value<String?> customNickname = const Value.absent(),
          DateTime? joinedAt,
          DateTime? updatedAt,
          Value<DateTime?> lastSyncedAt = const Value.absent()}) =>
      LocalChatParticipant(
        isarId: isarId ?? this.isarId,
        chatRoomId: chatRoomId ?? this.chatRoomId,
        userId: userId ?? this.userId,
        role: role ?? this.role,
        muted: muted ?? this.muted,
        customNickname:
            customNickname.present ? customNickname.value : this.customNickname,
        joinedAt: joinedAt ?? this.joinedAt,
        updatedAt: updatedAt ?? this.updatedAt,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
      );
  LocalChatParticipant copyWithCompanion(LocalChatParticipantsCompanion data) {
    return LocalChatParticipant(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      chatRoomId:
          data.chatRoomId.present ? data.chatRoomId.value : this.chatRoomId,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      muted: data.muted.present ? data.muted.value : this.muted,
      customNickname: data.customNickname.present
          ? data.customNickname.value
          : this.customNickname,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalChatParticipant(')
          ..write('isarId: $isarId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('muted: $muted, ')
          ..write('customNickname: $customNickname, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(isarId, chatRoomId, userId, role, muted,
      customNickname, joinedAt, updatedAt, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalChatParticipant &&
          other.isarId == this.isarId &&
          other.chatRoomId == this.chatRoomId &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.muted == this.muted &&
          other.customNickname == this.customNickname &&
          other.joinedAt == this.joinedAt &&
          other.updatedAt == this.updatedAt &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class LocalChatParticipantsCompanion
    extends UpdateCompanion<LocalChatParticipant> {
  final Value<int> isarId;
  final Value<String> chatRoomId;
  final Value<String> userId;
  final Value<String> role;
  final Value<bool> muted;
  final Value<String?> customNickname;
  final Value<DateTime> joinedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastSyncedAt;
  const LocalChatParticipantsCompanion({
    this.isarId = const Value.absent(),
    this.chatRoomId = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.muted = const Value.absent(),
    this.customNickname = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
  });
  LocalChatParticipantsCompanion.insert({
    this.isarId = const Value.absent(),
    required String chatRoomId,
    required String userId,
    this.role = const Value.absent(),
    this.muted = const Value.absent(),
    this.customNickname = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
  })  : chatRoomId = Value(chatRoomId),
        userId = Value(userId);
  static Insertable<LocalChatParticipant> custom({
    Expression<int>? isarId,
    Expression<String>? chatRoomId,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<bool>? muted,
    Expression<String>? customNickname,
    Expression<DateTime>? joinedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastSyncedAt,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (chatRoomId != null) 'chat_room_id': chatRoomId,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (muted != null) 'muted': muted,
      if (customNickname != null) 'custom_nickname': customNickname,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
    });
  }

  LocalChatParticipantsCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? chatRoomId,
      Value<String>? userId,
      Value<String>? role,
      Value<bool>? muted,
      Value<String?>? customNickname,
      Value<DateTime>? joinedAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? lastSyncedAt}) {
    return LocalChatParticipantsCompanion(
      isarId: isarId ?? this.isarId,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      muted: muted ?? this.muted,
      customNickname: customNickname ?? this.customNickname,
      joinedAt: joinedAt ?? this.joinedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (chatRoomId.present) {
      map['chat_room_id'] = Variable<String>(chatRoomId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (muted.present) {
      map['muted'] = Variable<bool>(muted.value);
    }
    if (customNickname.present) {
      map['custom_nickname'] = Variable<String>(customNickname.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalChatParticipantsCompanion(')
          ..write('isarId: $isarId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('muted: $muted, ')
          ..write('customNickname: $customNickname, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalAuthUsersTable extends LocalAuthUsers
    with TableInfo<$LocalAuthUsersTable, LocalAuthUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAuthUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
      'uid', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _phoneNumberMeta =
      const VerificationMeta('phoneNumber');
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
      'phone_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _photoURLMeta =
      const VerificationMeta('photoURL');
  @override
  late final GeneratedColumn<String> photoURL = GeneratedColumn<String>(
      'photo_u_r_l', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _providerIdsJsonMeta =
      const VerificationMeta('providerIdsJson');
  @override
  late final GeneratedColumn<String> providerIdsJson = GeneratedColumn<String>(
      'provider_ids_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _idTokenMeta =
      const VerificationMeta('idToken');
  @override
  late final GeneratedColumn<String> idToken = GeneratedColumn<String>(
      'id_token', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _refreshTokenMeta =
      const VerificationMeta('refreshToken');
  @override
  late final GeneratedColumn<String> refreshToken = GeneratedColumn<String>(
      'refresh_token', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tokenExpiryMeta =
      const VerificationMeta('tokenExpiry');
  @override
  late final GeneratedColumn<DateTime> tokenExpiry = GeneratedColumn<DateTime>(
      'token_expiry', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        uid,
        phoneNumber,
        email,
        displayName,
        photoURL,
        providerIdsJson,
        idToken,
        refreshToken,
        tokenExpiry,
        createdAt,
        updatedAt,
        lastSyncedAt,
        isActive
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_auth_users';
  @override
  VerificationContext validateIntegrity(Insertable<LocalAuthUser> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('uid')) {
      context.handle(
          _uidMeta, uid.isAcceptableOrUnknown(data['uid']!, _uidMeta));
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('phone_number')) {
      context.handle(
          _phoneNumberMeta,
          phoneNumber.isAcceptableOrUnknown(
              data['phone_number']!, _phoneNumberMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    }
    if (data.containsKey('photo_u_r_l')) {
      context.handle(_photoURLMeta,
          photoURL.isAcceptableOrUnknown(data['photo_u_r_l']!, _photoURLMeta));
    }
    if (data.containsKey('provider_ids_json')) {
      context.handle(
          _providerIdsJsonMeta,
          providerIdsJson.isAcceptableOrUnknown(
              data['provider_ids_json']!, _providerIdsJsonMeta));
    }
    if (data.containsKey('id_token')) {
      context.handle(_idTokenMeta,
          idToken.isAcceptableOrUnknown(data['id_token']!, _idTokenMeta));
    }
    if (data.containsKey('refresh_token')) {
      context.handle(
          _refreshTokenMeta,
          refreshToken.isAcceptableOrUnknown(
              data['refresh_token']!, _refreshTokenMeta));
    }
    if (data.containsKey('token_expiry')) {
      context.handle(
          _tokenExpiryMeta,
          tokenExpiry.isAcceptableOrUnknown(
              data['token_expiry']!, _tokenExpiryMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalAuthUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAuthUser(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      uid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}uid'])!,
      phoneNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone_number']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name']),
      photoURL: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}photo_u_r_l']),
      providerIdsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}provider_ids_json'])!,
      idToken: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id_token']),
      refreshToken: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}refresh_token']),
      tokenExpiry: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}token_expiry']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
    );
  }

  @override
  $LocalAuthUsersTable createAlias(String alias) {
    return $LocalAuthUsersTable(attachedDatabase, alias);
  }
}

class LocalAuthUser extends DataClass implements Insertable<LocalAuthUser> {
  final int isarId;
  final String uid;
  final String? phoneNumber;
  final String? email;
  final String? displayName;
  final String? photoURL;
  final String providerIdsJson;
  final String? idToken;
  final String? refreshToken;
  final DateTime? tokenExpiry;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastSyncedAt;
  final bool isActive;
  const LocalAuthUser(
      {required this.isarId,
      required this.uid,
      this.phoneNumber,
      this.email,
      this.displayName,
      this.photoURL,
      required this.providerIdsJson,
      this.idToken,
      this.refreshToken,
      this.tokenExpiry,
      required this.createdAt,
      required this.updatedAt,
      this.lastSyncedAt,
      required this.isActive});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['uid'] = Variable<String>(uid);
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || photoURL != null) {
      map['photo_u_r_l'] = Variable<String>(photoURL);
    }
    map['provider_ids_json'] = Variable<String>(providerIdsJson);
    if (!nullToAbsent || idToken != null) {
      map['id_token'] = Variable<String>(idToken);
    }
    if (!nullToAbsent || refreshToken != null) {
      map['refresh_token'] = Variable<String>(refreshToken);
    }
    if (!nullToAbsent || tokenExpiry != null) {
      map['token_expiry'] = Variable<DateTime>(tokenExpiry);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  LocalAuthUsersCompanion toCompanion(bool nullToAbsent) {
    return LocalAuthUsersCompanion(
      isarId: Value(isarId),
      uid: Value(uid),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      photoURL: photoURL == null && nullToAbsent
          ? const Value.absent()
          : Value(photoURL),
      providerIdsJson: Value(providerIdsJson),
      idToken: idToken == null && nullToAbsent
          ? const Value.absent()
          : Value(idToken),
      refreshToken: refreshToken == null && nullToAbsent
          ? const Value.absent()
          : Value(refreshToken),
      tokenExpiry: tokenExpiry == null && nullToAbsent
          ? const Value.absent()
          : Value(tokenExpiry),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      isActive: Value(isActive),
    );
  }

  factory LocalAuthUser.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAuthUser(
      isarId: serializer.fromJson<int>(json['isarId']),
      uid: serializer.fromJson<String>(json['uid']),
      phoneNumber: serializer.fromJson<String?>(json['phoneNumber']),
      email: serializer.fromJson<String?>(json['email']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      photoURL: serializer.fromJson<String?>(json['photoURL']),
      providerIdsJson: serializer.fromJson<String>(json['providerIdsJson']),
      idToken: serializer.fromJson<String?>(json['idToken']),
      refreshToken: serializer.fromJson<String?>(json['refreshToken']),
      tokenExpiry: serializer.fromJson<DateTime?>(json['tokenExpiry']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'uid': serializer.toJson<String>(uid),
      'phoneNumber': serializer.toJson<String?>(phoneNumber),
      'email': serializer.toJson<String?>(email),
      'displayName': serializer.toJson<String?>(displayName),
      'photoURL': serializer.toJson<String?>(photoURL),
      'providerIdsJson': serializer.toJson<String>(providerIdsJson),
      'idToken': serializer.toJson<String?>(idToken),
      'refreshToken': serializer.toJson<String?>(refreshToken),
      'tokenExpiry': serializer.toJson<DateTime?>(tokenExpiry),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  LocalAuthUser copyWith(
          {int? isarId,
          String? uid,
          Value<String?> phoneNumber = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> displayName = const Value.absent(),
          Value<String?> photoURL = const Value.absent(),
          String? providerIdsJson,
          Value<String?> idToken = const Value.absent(),
          Value<String?> refreshToken = const Value.absent(),
          Value<DateTime?> tokenExpiry = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> lastSyncedAt = const Value.absent(),
          bool? isActive}) =>
      LocalAuthUser(
        isarId: isarId ?? this.isarId,
        uid: uid ?? this.uid,
        phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
        email: email.present ? email.value : this.email,
        displayName: displayName.present ? displayName.value : this.displayName,
        photoURL: photoURL.present ? photoURL.value : this.photoURL,
        providerIdsJson: providerIdsJson ?? this.providerIdsJson,
        idToken: idToken.present ? idToken.value : this.idToken,
        refreshToken:
            refreshToken.present ? refreshToken.value : this.refreshToken,
        tokenExpiry: tokenExpiry.present ? tokenExpiry.value : this.tokenExpiry,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
        isActive: isActive ?? this.isActive,
      );
  LocalAuthUser copyWithCompanion(LocalAuthUsersCompanion data) {
    return LocalAuthUser(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      uid: data.uid.present ? data.uid.value : this.uid,
      phoneNumber:
          data.phoneNumber.present ? data.phoneNumber.value : this.phoneNumber,
      email: data.email.present ? data.email.value : this.email,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      photoURL: data.photoURL.present ? data.photoURL.value : this.photoURL,
      providerIdsJson: data.providerIdsJson.present
          ? data.providerIdsJson.value
          : this.providerIdsJson,
      idToken: data.idToken.present ? data.idToken.value : this.idToken,
      refreshToken: data.refreshToken.present
          ? data.refreshToken.value
          : this.refreshToken,
      tokenExpiry:
          data.tokenExpiry.present ? data.tokenExpiry.value : this.tokenExpiry,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAuthUser(')
          ..write('isarId: $isarId, ')
          ..write('uid: $uid, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('photoURL: $photoURL, ')
          ..write('providerIdsJson: $providerIdsJson, ')
          ..write('idToken: $idToken, ')
          ..write('refreshToken: $refreshToken, ')
          ..write('tokenExpiry: $tokenExpiry, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      uid,
      phoneNumber,
      email,
      displayName,
      photoURL,
      providerIdsJson,
      idToken,
      refreshToken,
      tokenExpiry,
      createdAt,
      updatedAt,
      lastSyncedAt,
      isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAuthUser &&
          other.isarId == this.isarId &&
          other.uid == this.uid &&
          other.phoneNumber == this.phoneNumber &&
          other.email == this.email &&
          other.displayName == this.displayName &&
          other.photoURL == this.photoURL &&
          other.providerIdsJson == this.providerIdsJson &&
          other.idToken == this.idToken &&
          other.refreshToken == this.refreshToken &&
          other.tokenExpiry == this.tokenExpiry &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.isActive == this.isActive);
}

class LocalAuthUsersCompanion extends UpdateCompanion<LocalAuthUser> {
  final Value<int> isarId;
  final Value<String> uid;
  final Value<String?> phoneNumber;
  final Value<String?> email;
  final Value<String?> displayName;
  final Value<String?> photoURL;
  final Value<String> providerIdsJson;
  final Value<String?> idToken;
  final Value<String?> refreshToken;
  final Value<DateTime?> tokenExpiry;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastSyncedAt;
  final Value<bool> isActive;
  const LocalAuthUsersCompanion({
    this.isarId = const Value.absent(),
    this.uid = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.photoURL = const Value.absent(),
    this.providerIdsJson = const Value.absent(),
    this.idToken = const Value.absent(),
    this.refreshToken = const Value.absent(),
    this.tokenExpiry = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.isActive = const Value.absent(),
  });
  LocalAuthUsersCompanion.insert({
    this.isarId = const Value.absent(),
    required String uid,
    this.phoneNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.photoURL = const Value.absent(),
    this.providerIdsJson = const Value.absent(),
    this.idToken = const Value.absent(),
    this.refreshToken = const Value.absent(),
    this.tokenExpiry = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.isActive = const Value.absent(),
  }) : uid = Value(uid);
  static Insertable<LocalAuthUser> custom({
    Expression<int>? isarId,
    Expression<String>? uid,
    Expression<String>? phoneNumber,
    Expression<String>? email,
    Expression<String>? displayName,
    Expression<String>? photoURL,
    Expression<String>? providerIdsJson,
    Expression<String>? idToken,
    Expression<String>? refreshToken,
    Expression<DateTime>? tokenExpiry,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastSyncedAt,
    Expression<bool>? isActive,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (uid != null) 'uid': uid,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (email != null) 'email': email,
      if (displayName != null) 'display_name': displayName,
      if (photoURL != null) 'photo_u_r_l': photoURL,
      if (providerIdsJson != null) 'provider_ids_json': providerIdsJson,
      if (idToken != null) 'id_token': idToken,
      if (refreshToken != null) 'refresh_token': refreshToken,
      if (tokenExpiry != null) 'token_expiry': tokenExpiry,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (isActive != null) 'is_active': isActive,
    });
  }

  LocalAuthUsersCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? uid,
      Value<String?>? phoneNumber,
      Value<String?>? email,
      Value<String?>? displayName,
      Value<String?>? photoURL,
      Value<String>? providerIdsJson,
      Value<String?>? idToken,
      Value<String?>? refreshToken,
      Value<DateTime?>? tokenExpiry,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? lastSyncedAt,
      Value<bool>? isActive}) {
    return LocalAuthUsersCompanion(
      isarId: isarId ?? this.isarId,
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      providerIdsJson: providerIdsJson ?? this.providerIdsJson,
      idToken: idToken ?? this.idToken,
      refreshToken: refreshToken ?? this.refreshToken,
      tokenExpiry: tokenExpiry ?? this.tokenExpiry,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (photoURL.present) {
      map['photo_u_r_l'] = Variable<String>(photoURL.value);
    }
    if (providerIdsJson.present) {
      map['provider_ids_json'] = Variable<String>(providerIdsJson.value);
    }
    if (idToken.present) {
      map['id_token'] = Variable<String>(idToken.value);
    }
    if (refreshToken.present) {
      map['refresh_token'] = Variable<String>(refreshToken.value);
    }
    if (tokenExpiry.present) {
      map['token_expiry'] = Variable<DateTime>(tokenExpiry.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAuthUsersCompanion(')
          ..write('isarId: $isarId, ')
          ..write('uid: $uid, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('photoURL: $photoURL, ')
          ..write('providerIdsJson: $providerIdsJson, ')
          ..write('idToken: $idToken, ')
          ..write('refreshToken: $refreshToken, ')
          ..write('tokenExpiry: $tokenExpiry, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }
}

class $LocalSubscriptionPlansTable extends LocalSubscriptionPlans
    with TableInfo<$LocalSubscriptionPlansTable, LocalSubscriptionPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSubscriptionPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
      'plan_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _planNameMeta =
      const VerificationMeta('planName');
  @override
  late final GeneratedColumn<String> planName = GeneratedColumn<String>(
      'plan_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
      'price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _formattedPriceLabelMeta =
      const VerificationMeta('formattedPriceLabel');
  @override
  late final GeneratedColumn<String> formattedPriceLabel =
      GeneratedColumn<String>('formatted_price_label', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<String> tier = GeneratedColumn<String>(
      'tier', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _monthlyMessageLimitMeta =
      const VerificationMeta('monthlyMessageLimit');
  @override
  late final GeneratedColumn<int> monthlyMessageLimit = GeneratedColumn<int>(
      'monthly_message_limit', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _monthlyCallMinutesLimitMeta =
      const VerificationMeta('monthlyCallMinutesLimit');
  @override
  late final GeneratedColumn<int> monthlyCallMinutesLimit =
      GeneratedColumn<int>('monthly_call_minutes_limit', aliasedName, true,
          type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _videoCallMinutesLimitMeta =
      const VerificationMeta('videoCallMinutesLimit');
  @override
  late final GeneratedColumn<int> videoCallMinutesLimit = GeneratedColumn<int>(
      'video_call_minutes_limit', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _maxFileSizeMBMeta =
      const VerificationMeta('maxFileSizeMB');
  @override
  late final GeneratedColumn<int> maxFileSizeMB = GeneratedColumn<int>(
      'max_file_size_m_b', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _storageQuotaMBMeta =
      const VerificationMeta('storageQuotaMB');
  @override
  late final GeneratedColumn<int> storageQuotaMB = GeneratedColumn<int>(
      'storage_quota_m_b', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _monthlyDownloadQuotaMBMeta =
      const VerificationMeta('monthlyDownloadQuotaMB');
  @override
  late final GeneratedColumn<int> monthlyDownloadQuotaMB = GeneratedColumn<int>(
      'monthly_download_quota_m_b', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _devicesAllowedMeta =
      const VerificationMeta('devicesAllowed');
  @override
  late final GeneratedColumn<int> devicesAllowed = GeneratedColumn<int>(
      'devices_allowed', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _monthlyReferralLimitMeta =
      const VerificationMeta('monthlyReferralLimit');
  @override
  late final GeneratedColumn<int> monthlyReferralLimit = GeneratedColumn<int>(
      'monthly_referral_limit', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _monthlyEarningsCapUSDMeta =
      const VerificationMeta('monthlyEarningsCapUSD');
  @override
  late final GeneratedColumn<double> monthlyEarningsCapUSD =
      GeneratedColumn<double>('monthly_earnings_cap_u_s_d', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _withdrawalMaxAmountUSDMeta =
      const VerificationMeta('withdrawalMaxAmountUSD');
  @override
  late final GeneratedColumn<double> withdrawalMaxAmountUSD =
      GeneratedColumn<double>('withdrawal_max_amount_u_s_d', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _withdrawalMaxFrequencyPerMonthMeta =
      const VerificationMeta('withdrawalMaxFrequencyPerMonth');
  @override
  late final GeneratedColumn<int> withdrawalMaxFrequencyPerMonth =
      GeneratedColumn<int>(
          'withdrawal_max_frequency_per_month', aliasedName, true,
          type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _withdrawalMinPointsMeta =
      const VerificationMeta('withdrawalMinPoints');
  @override
  late final GeneratedColumn<int> withdrawalMinPoints = GeneratedColumn<int>(
      'withdrawal_min_points', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _giftsCanSendMeta =
      const VerificationMeta('giftsCanSend');
  @override
  late final GeneratedColumn<bool> giftsCanSend = GeneratedColumn<bool>(
      'gifts_can_send', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("gifts_can_send" IN (0, 1))'));
  static const VerificationMeta _giftsCanReceiveMeta =
      const VerificationMeta('giftsCanReceive');
  @override
  late final GeneratedColumn<bool> giftsCanReceive = GeneratedColumn<bool>(
      'gifts_can_receive', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("gifts_can_receive" IN (0, 1))'));
  static const VerificationMeta _giftLevelMeta =
      const VerificationMeta('giftLevel');
  @override
  late final GeneratedColumn<String> giftLevel = GeneratedColumn<String>(
      'gift_level', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _customizationLevelMeta =
      const VerificationMeta('customizationLevel');
  @override
  late final GeneratedColumn<String> customizationLevel =
      GeneratedColumn<String>('customization_level', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _supportLevelMeta =
      const VerificationMeta('supportLevel');
  @override
  late final GeneratedColumn<String> supportLevel = GeneratedColumn<String>(
      'support_level', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _earlyAccessMeta =
      const VerificationMeta('earlyAccess');
  @override
  late final GeneratedColumn<bool> earlyAccess = GeneratedColumn<bool>(
      'early_access', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("early_access" IN (0, 1))'));
  static const VerificationMeta _contestAccessLevelMeta =
      const VerificationMeta('contestAccessLevel');
  @override
  late final GeneratedColumn<String> contestAccessLevel =
      GeneratedColumn<String>('contest_access_level', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noAdsMeta = const VerificationMeta('noAds');
  @override
  late final GeneratedColumn<bool> noAds = GeneratedColumn<bool>(
      'no_ads', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("no_ads" IN (0, 1))'));
  static const VerificationMeta _noDataSellingMeta =
      const VerificationMeta('noDataSelling');
  @override
  late final GeneratedColumn<bool> noDataSelling = GeneratedColumn<bool>(
      'no_data_selling', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("no_data_selling" IN (0, 1))'));
  static const VerificationMeta _minimalDataCollectionMeta =
      const VerificationMeta('minimalDataCollection');
  @override
  late final GeneratedColumn<bool> minimalDataCollection =
      GeneratedColumn<bool>('minimal_data_collection', aliasedName, true,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("minimal_data_collection" IN (0, 1))'));
  static const VerificationMeta _dataOwnershipComplianceMeta =
      const VerificationMeta('dataOwnershipCompliance');
  @override
  late final GeneratedColumn<bool> dataOwnershipCompliance =
      GeneratedColumn<bool>('data_ownership_compliance', aliasedName, true,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("data_ownership_compliance" IN (0, 1))'));
  static const VerificationMeta _encryptedMessagingMeta =
      const VerificationMeta('encryptedMessaging');
  @override
  late final GeneratedColumn<bool> encryptedMessaging = GeneratedColumn<bool>(
      'encrypted_messaging', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("encrypted_messaging" IN (0, 1))'));
  static const VerificationMeta _groupMessagingMeta =
      const VerificationMeta('groupMessaging');
  @override
  late final GeneratedColumn<bool> groupMessaging = GeneratedColumn<bool>(
      'group_messaging', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("group_messaging" IN (0, 1))'));
  static const VerificationMeta _customContactListsMeta =
      const VerificationMeta('customContactLists');
  @override
  late final GeneratedColumn<bool> customContactLists = GeneratedColumn<bool>(
      'custom_contact_lists', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("custom_contact_lists" IN (0, 1))'));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _revenueCatProductIdMeta =
      const VerificationMeta('revenueCatProductId');
  @override
  late final GeneratedColumn<String> revenueCatProductId =
      GeneratedColumn<String>('revenue_cat_product_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _revenueCatEntitlementIdMeta =
      const VerificationMeta('revenueCatEntitlementId');
  @override
  late final GeneratedColumn<String> revenueCatEntitlementId =
      GeneratedColumn<String>('revenue_cat_entitlement_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _featuresJsonMeta =
      const VerificationMeta('featuresJson');
  @override
  late final GeneratedColumn<String> featuresJson = GeneratedColumn<String>(
      'features_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        planId,
        planName,
        type,
        price,
        formattedPriceLabel,
        tier,
        monthlyMessageLimit,
        monthlyCallMinutesLimit,
        videoCallMinutesLimit,
        maxFileSizeMB,
        storageQuotaMB,
        monthlyDownloadQuotaMB,
        devicesAllowed,
        monthlyReferralLimit,
        monthlyEarningsCapUSD,
        withdrawalMaxAmountUSD,
        withdrawalMaxFrequencyPerMonth,
        withdrawalMinPoints,
        giftsCanSend,
        giftsCanReceive,
        giftLevel,
        customizationLevel,
        supportLevel,
        earlyAccess,
        contestAccessLevel,
        noAds,
        noDataSelling,
        minimalDataCollection,
        dataOwnershipCompliance,
        encryptedMessaging,
        groupMessaging,
        customContactLists,
        isActive,
        revenueCatProductId,
        revenueCatEntitlementId,
        featuresJson,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_subscription_plans';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalSubscriptionPlan> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(_planIdMeta,
          planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta));
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('plan_name')) {
      context.handle(_planNameMeta,
          planName.isAcceptableOrUnknown(data['plan_name']!, _planNameMeta));
    } else if (isInserting) {
      context.missing(_planNameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('formatted_price_label')) {
      context.handle(
          _formattedPriceLabelMeta,
          formattedPriceLabel.isAcceptableOrUnknown(
              data['formatted_price_label']!, _formattedPriceLabelMeta));
    }
    if (data.containsKey('tier')) {
      context.handle(
          _tierMeta, tier.isAcceptableOrUnknown(data['tier']!, _tierMeta));
    }
    if (data.containsKey('monthly_message_limit')) {
      context.handle(
          _monthlyMessageLimitMeta,
          monthlyMessageLimit.isAcceptableOrUnknown(
              data['monthly_message_limit']!, _monthlyMessageLimitMeta));
    }
    if (data.containsKey('monthly_call_minutes_limit')) {
      context.handle(
          _monthlyCallMinutesLimitMeta,
          monthlyCallMinutesLimit.isAcceptableOrUnknown(
              data['monthly_call_minutes_limit']!,
              _monthlyCallMinutesLimitMeta));
    }
    if (data.containsKey('video_call_minutes_limit')) {
      context.handle(
          _videoCallMinutesLimitMeta,
          videoCallMinutesLimit.isAcceptableOrUnknown(
              data['video_call_minutes_limit']!, _videoCallMinutesLimitMeta));
    }
    if (data.containsKey('max_file_size_m_b')) {
      context.handle(
          _maxFileSizeMBMeta,
          maxFileSizeMB.isAcceptableOrUnknown(
              data['max_file_size_m_b']!, _maxFileSizeMBMeta));
    }
    if (data.containsKey('storage_quota_m_b')) {
      context.handle(
          _storageQuotaMBMeta,
          storageQuotaMB.isAcceptableOrUnknown(
              data['storage_quota_m_b']!, _storageQuotaMBMeta));
    }
    if (data.containsKey('monthly_download_quota_m_b')) {
      context.handle(
          _monthlyDownloadQuotaMBMeta,
          monthlyDownloadQuotaMB.isAcceptableOrUnknown(
              data['monthly_download_quota_m_b']!,
              _monthlyDownloadQuotaMBMeta));
    }
    if (data.containsKey('devices_allowed')) {
      context.handle(
          _devicesAllowedMeta,
          devicesAllowed.isAcceptableOrUnknown(
              data['devices_allowed']!, _devicesAllowedMeta));
    }
    if (data.containsKey('monthly_referral_limit')) {
      context.handle(
          _monthlyReferralLimitMeta,
          monthlyReferralLimit.isAcceptableOrUnknown(
              data['monthly_referral_limit']!, _monthlyReferralLimitMeta));
    }
    if (data.containsKey('monthly_earnings_cap_u_s_d')) {
      context.handle(
          _monthlyEarningsCapUSDMeta,
          monthlyEarningsCapUSD.isAcceptableOrUnknown(
              data['monthly_earnings_cap_u_s_d']!, _monthlyEarningsCapUSDMeta));
    }
    if (data.containsKey('withdrawal_max_amount_u_s_d')) {
      context.handle(
          _withdrawalMaxAmountUSDMeta,
          withdrawalMaxAmountUSD.isAcceptableOrUnknown(
              data['withdrawal_max_amount_u_s_d']!,
              _withdrawalMaxAmountUSDMeta));
    }
    if (data.containsKey('withdrawal_max_frequency_per_month')) {
      context.handle(
          _withdrawalMaxFrequencyPerMonthMeta,
          withdrawalMaxFrequencyPerMonth.isAcceptableOrUnknown(
              data['withdrawal_max_frequency_per_month']!,
              _withdrawalMaxFrequencyPerMonthMeta));
    }
    if (data.containsKey('withdrawal_min_points')) {
      context.handle(
          _withdrawalMinPointsMeta,
          withdrawalMinPoints.isAcceptableOrUnknown(
              data['withdrawal_min_points']!, _withdrawalMinPointsMeta));
    }
    if (data.containsKey('gifts_can_send')) {
      context.handle(
          _giftsCanSendMeta,
          giftsCanSend.isAcceptableOrUnknown(
              data['gifts_can_send']!, _giftsCanSendMeta));
    }
    if (data.containsKey('gifts_can_receive')) {
      context.handle(
          _giftsCanReceiveMeta,
          giftsCanReceive.isAcceptableOrUnknown(
              data['gifts_can_receive']!, _giftsCanReceiveMeta));
    }
    if (data.containsKey('gift_level')) {
      context.handle(_giftLevelMeta,
          giftLevel.isAcceptableOrUnknown(data['gift_level']!, _giftLevelMeta));
    }
    if (data.containsKey('customization_level')) {
      context.handle(
          _customizationLevelMeta,
          customizationLevel.isAcceptableOrUnknown(
              data['customization_level']!, _customizationLevelMeta));
    }
    if (data.containsKey('support_level')) {
      context.handle(
          _supportLevelMeta,
          supportLevel.isAcceptableOrUnknown(
              data['support_level']!, _supportLevelMeta));
    }
    if (data.containsKey('early_access')) {
      context.handle(
          _earlyAccessMeta,
          earlyAccess.isAcceptableOrUnknown(
              data['early_access']!, _earlyAccessMeta));
    }
    if (data.containsKey('contest_access_level')) {
      context.handle(
          _contestAccessLevelMeta,
          contestAccessLevel.isAcceptableOrUnknown(
              data['contest_access_level']!, _contestAccessLevelMeta));
    }
    if (data.containsKey('no_ads')) {
      context.handle(
          _noAdsMeta, noAds.isAcceptableOrUnknown(data['no_ads']!, _noAdsMeta));
    }
    if (data.containsKey('no_data_selling')) {
      context.handle(
          _noDataSellingMeta,
          noDataSelling.isAcceptableOrUnknown(
              data['no_data_selling']!, _noDataSellingMeta));
    }
    if (data.containsKey('minimal_data_collection')) {
      context.handle(
          _minimalDataCollectionMeta,
          minimalDataCollection.isAcceptableOrUnknown(
              data['minimal_data_collection']!, _minimalDataCollectionMeta));
    }
    if (data.containsKey('data_ownership_compliance')) {
      context.handle(
          _dataOwnershipComplianceMeta,
          dataOwnershipCompliance.isAcceptableOrUnknown(
              data['data_ownership_compliance']!,
              _dataOwnershipComplianceMeta));
    }
    if (data.containsKey('encrypted_messaging')) {
      context.handle(
          _encryptedMessagingMeta,
          encryptedMessaging.isAcceptableOrUnknown(
              data['encrypted_messaging']!, _encryptedMessagingMeta));
    }
    if (data.containsKey('group_messaging')) {
      context.handle(
          _groupMessagingMeta,
          groupMessaging.isAcceptableOrUnknown(
              data['group_messaging']!, _groupMessagingMeta));
    }
    if (data.containsKey('custom_contact_lists')) {
      context.handle(
          _customContactListsMeta,
          customContactLists.isAcceptableOrUnknown(
              data['custom_contact_lists']!, _customContactListsMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('revenue_cat_product_id')) {
      context.handle(
          _revenueCatProductIdMeta,
          revenueCatProductId.isAcceptableOrUnknown(
              data['revenue_cat_product_id']!, _revenueCatProductIdMeta));
    }
    if (data.containsKey('revenue_cat_entitlement_id')) {
      context.handle(
          _revenueCatEntitlementIdMeta,
          revenueCatEntitlementId.isAcceptableOrUnknown(
              data['revenue_cat_entitlement_id']!,
              _revenueCatEntitlementIdMeta));
    }
    if (data.containsKey('features_json')) {
      context.handle(
          _featuresJsonMeta,
          featuresJson.isAcceptableOrUnknown(
              data['features_json']!, _featuresJsonMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalSubscriptionPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSubscriptionPlan(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      planId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}plan_id'])!,
      planName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}plan_name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price'])!,
      formattedPriceLabel: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}formatted_price_label']),
      tier: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tier']),
      monthlyMessageLimit: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}monthly_message_limit']),
      monthlyCallMinutesLimit: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}monthly_call_minutes_limit']),
      videoCallMinutesLimit: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}video_call_minutes_limit']),
      maxFileSizeMB: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}max_file_size_m_b']),
      storageQuotaMB: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}storage_quota_m_b']),
      monthlyDownloadQuotaMB: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}monthly_download_quota_m_b']),
      devicesAllowed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}devices_allowed']),
      monthlyReferralLimit: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}monthly_referral_limit']),
      monthlyEarningsCapUSD: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}monthly_earnings_cap_u_s_d']),
      withdrawalMaxAmountUSD: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}withdrawal_max_amount_u_s_d']),
      withdrawalMaxFrequencyPerMonth: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}withdrawal_max_frequency_per_month']),
      withdrawalMinPoints: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}withdrawal_min_points']),
      giftsCanSend: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}gifts_can_send']),
      giftsCanReceive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}gifts_can_receive']),
      giftLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gift_level']),
      customizationLevel: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}customization_level']),
      supportLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}support_level']),
      earlyAccess: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}early_access']),
      contestAccessLevel: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}contest_access_level']),
      noAds: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}no_ads']),
      noDataSelling: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}no_data_selling']),
      minimalDataCollection: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}minimal_data_collection']),
      dataOwnershipCompliance: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}data_ownership_compliance']),
      encryptedMessaging: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}encrypted_messaging']),
      groupMessaging: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}group_messaging']),
      customContactLists: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}custom_contact_lists']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      revenueCatProductId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}revenue_cat_product_id']),
      revenueCatEntitlementId: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}revenue_cat_entitlement_id']),
      featuresJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}features_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $LocalSubscriptionPlansTable createAlias(String alias) {
    return $LocalSubscriptionPlansTable(attachedDatabase, alias);
  }
}

class LocalSubscriptionPlan extends DataClass
    implements Insertable<LocalSubscriptionPlan> {
  final int isarId;
  final String planId;
  final String planName;
  final String type;
  final double price;
  final String? formattedPriceLabel;
  final String? tier;
  final int? monthlyMessageLimit;
  final int? monthlyCallMinutesLimit;
  final int? videoCallMinutesLimit;
  final int? maxFileSizeMB;
  final int? storageQuotaMB;
  final int? monthlyDownloadQuotaMB;
  final int? devicesAllowed;
  final int? monthlyReferralLimit;
  final double? monthlyEarningsCapUSD;
  final double? withdrawalMaxAmountUSD;
  final int? withdrawalMaxFrequencyPerMonth;
  final int? withdrawalMinPoints;
  final bool? giftsCanSend;
  final bool? giftsCanReceive;
  final String? giftLevel;
  final String? customizationLevel;
  final String? supportLevel;
  final bool? earlyAccess;
  final String? contestAccessLevel;
  final bool? noAds;
  final bool? noDataSelling;
  final bool? minimalDataCollection;
  final bool? dataOwnershipCompliance;
  final bool? encryptedMessaging;
  final bool? groupMessaging;
  final bool? customContactLists;
  final bool isActive;
  final String? revenueCatProductId;
  final String? revenueCatEntitlementId;
  final String featuresJson;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  const LocalSubscriptionPlan(
      {required this.isarId,
      required this.planId,
      required this.planName,
      required this.type,
      required this.price,
      this.formattedPriceLabel,
      this.tier,
      this.monthlyMessageLimit,
      this.monthlyCallMinutesLimit,
      this.videoCallMinutesLimit,
      this.maxFileSizeMB,
      this.storageQuotaMB,
      this.monthlyDownloadQuotaMB,
      this.devicesAllowed,
      this.monthlyReferralLimit,
      this.monthlyEarningsCapUSD,
      this.withdrawalMaxAmountUSD,
      this.withdrawalMaxFrequencyPerMonth,
      this.withdrawalMinPoints,
      this.giftsCanSend,
      this.giftsCanReceive,
      this.giftLevel,
      this.customizationLevel,
      this.supportLevel,
      this.earlyAccess,
      this.contestAccessLevel,
      this.noAds,
      this.noDataSelling,
      this.minimalDataCollection,
      this.dataOwnershipCompliance,
      this.encryptedMessaging,
      this.groupMessaging,
      this.customContactLists,
      required this.isActive,
      this.revenueCatProductId,
      this.revenueCatEntitlementId,
      required this.featuresJson,
      this.createdAt,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['plan_id'] = Variable<String>(planId);
    map['plan_name'] = Variable<String>(planName);
    map['type'] = Variable<String>(type);
    map['price'] = Variable<double>(price);
    if (!nullToAbsent || formattedPriceLabel != null) {
      map['formatted_price_label'] = Variable<String>(formattedPriceLabel);
    }
    if (!nullToAbsent || tier != null) {
      map['tier'] = Variable<String>(tier);
    }
    if (!nullToAbsent || monthlyMessageLimit != null) {
      map['monthly_message_limit'] = Variable<int>(monthlyMessageLimit);
    }
    if (!nullToAbsent || monthlyCallMinutesLimit != null) {
      map['monthly_call_minutes_limit'] =
          Variable<int>(monthlyCallMinutesLimit);
    }
    if (!nullToAbsent || videoCallMinutesLimit != null) {
      map['video_call_minutes_limit'] = Variable<int>(videoCallMinutesLimit);
    }
    if (!nullToAbsent || maxFileSizeMB != null) {
      map['max_file_size_m_b'] = Variable<int>(maxFileSizeMB);
    }
    if (!nullToAbsent || storageQuotaMB != null) {
      map['storage_quota_m_b'] = Variable<int>(storageQuotaMB);
    }
    if (!nullToAbsent || monthlyDownloadQuotaMB != null) {
      map['monthly_download_quota_m_b'] = Variable<int>(monthlyDownloadQuotaMB);
    }
    if (!nullToAbsent || devicesAllowed != null) {
      map['devices_allowed'] = Variable<int>(devicesAllowed);
    }
    if (!nullToAbsent || monthlyReferralLimit != null) {
      map['monthly_referral_limit'] = Variable<int>(monthlyReferralLimit);
    }
    if (!nullToAbsent || monthlyEarningsCapUSD != null) {
      map['monthly_earnings_cap_u_s_d'] =
          Variable<double>(monthlyEarningsCapUSD);
    }
    if (!nullToAbsent || withdrawalMaxAmountUSD != null) {
      map['withdrawal_max_amount_u_s_d'] =
          Variable<double>(withdrawalMaxAmountUSD);
    }
    if (!nullToAbsent || withdrawalMaxFrequencyPerMonth != null) {
      map['withdrawal_max_frequency_per_month'] =
          Variable<int>(withdrawalMaxFrequencyPerMonth);
    }
    if (!nullToAbsent || withdrawalMinPoints != null) {
      map['withdrawal_min_points'] = Variable<int>(withdrawalMinPoints);
    }
    if (!nullToAbsent || giftsCanSend != null) {
      map['gifts_can_send'] = Variable<bool>(giftsCanSend);
    }
    if (!nullToAbsent || giftsCanReceive != null) {
      map['gifts_can_receive'] = Variable<bool>(giftsCanReceive);
    }
    if (!nullToAbsent || giftLevel != null) {
      map['gift_level'] = Variable<String>(giftLevel);
    }
    if (!nullToAbsent || customizationLevel != null) {
      map['customization_level'] = Variable<String>(customizationLevel);
    }
    if (!nullToAbsent || supportLevel != null) {
      map['support_level'] = Variable<String>(supportLevel);
    }
    if (!nullToAbsent || earlyAccess != null) {
      map['early_access'] = Variable<bool>(earlyAccess);
    }
    if (!nullToAbsent || contestAccessLevel != null) {
      map['contest_access_level'] = Variable<String>(contestAccessLevel);
    }
    if (!nullToAbsent || noAds != null) {
      map['no_ads'] = Variable<bool>(noAds);
    }
    if (!nullToAbsent || noDataSelling != null) {
      map['no_data_selling'] = Variable<bool>(noDataSelling);
    }
    if (!nullToAbsent || minimalDataCollection != null) {
      map['minimal_data_collection'] = Variable<bool>(minimalDataCollection);
    }
    if (!nullToAbsent || dataOwnershipCompliance != null) {
      map['data_ownership_compliance'] =
          Variable<bool>(dataOwnershipCompliance);
    }
    if (!nullToAbsent || encryptedMessaging != null) {
      map['encrypted_messaging'] = Variable<bool>(encryptedMessaging);
    }
    if (!nullToAbsent || groupMessaging != null) {
      map['group_messaging'] = Variable<bool>(groupMessaging);
    }
    if (!nullToAbsent || customContactLists != null) {
      map['custom_contact_lists'] = Variable<bool>(customContactLists);
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || revenueCatProductId != null) {
      map['revenue_cat_product_id'] = Variable<String>(revenueCatProductId);
    }
    if (!nullToAbsent || revenueCatEntitlementId != null) {
      map['revenue_cat_entitlement_id'] =
          Variable<String>(revenueCatEntitlementId);
    }
    map['features_json'] = Variable<String>(featuresJson);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  LocalSubscriptionPlansCompanion toCompanion(bool nullToAbsent) {
    return LocalSubscriptionPlansCompanion(
      isarId: Value(isarId),
      planId: Value(planId),
      planName: Value(planName),
      type: Value(type),
      price: Value(price),
      formattedPriceLabel: formattedPriceLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(formattedPriceLabel),
      tier: tier == null && nullToAbsent ? const Value.absent() : Value(tier),
      monthlyMessageLimit: monthlyMessageLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyMessageLimit),
      monthlyCallMinutesLimit: monthlyCallMinutesLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyCallMinutesLimit),
      videoCallMinutesLimit: videoCallMinutesLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(videoCallMinutesLimit),
      maxFileSizeMB: maxFileSizeMB == null && nullToAbsent
          ? const Value.absent()
          : Value(maxFileSizeMB),
      storageQuotaMB: storageQuotaMB == null && nullToAbsent
          ? const Value.absent()
          : Value(storageQuotaMB),
      monthlyDownloadQuotaMB: monthlyDownloadQuotaMB == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyDownloadQuotaMB),
      devicesAllowed: devicesAllowed == null && nullToAbsent
          ? const Value.absent()
          : Value(devicesAllowed),
      monthlyReferralLimit: monthlyReferralLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyReferralLimit),
      monthlyEarningsCapUSD: monthlyEarningsCapUSD == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyEarningsCapUSD),
      withdrawalMaxAmountUSD: withdrawalMaxAmountUSD == null && nullToAbsent
          ? const Value.absent()
          : Value(withdrawalMaxAmountUSD),
      withdrawalMaxFrequencyPerMonth:
          withdrawalMaxFrequencyPerMonth == null && nullToAbsent
              ? const Value.absent()
              : Value(withdrawalMaxFrequencyPerMonth),
      withdrawalMinPoints: withdrawalMinPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(withdrawalMinPoints),
      giftsCanSend: giftsCanSend == null && nullToAbsent
          ? const Value.absent()
          : Value(giftsCanSend),
      giftsCanReceive: giftsCanReceive == null && nullToAbsent
          ? const Value.absent()
          : Value(giftsCanReceive),
      giftLevel: giftLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(giftLevel),
      customizationLevel: customizationLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(customizationLevel),
      supportLevel: supportLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(supportLevel),
      earlyAccess: earlyAccess == null && nullToAbsent
          ? const Value.absent()
          : Value(earlyAccess),
      contestAccessLevel: contestAccessLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(contestAccessLevel),
      noAds:
          noAds == null && nullToAbsent ? const Value.absent() : Value(noAds),
      noDataSelling: noDataSelling == null && nullToAbsent
          ? const Value.absent()
          : Value(noDataSelling),
      minimalDataCollection: minimalDataCollection == null && nullToAbsent
          ? const Value.absent()
          : Value(minimalDataCollection),
      dataOwnershipCompliance: dataOwnershipCompliance == null && nullToAbsent
          ? const Value.absent()
          : Value(dataOwnershipCompliance),
      encryptedMessaging: encryptedMessaging == null && nullToAbsent
          ? const Value.absent()
          : Value(encryptedMessaging),
      groupMessaging: groupMessaging == null && nullToAbsent
          ? const Value.absent()
          : Value(groupMessaging),
      customContactLists: customContactLists == null && nullToAbsent
          ? const Value.absent()
          : Value(customContactLists),
      isActive: Value(isActive),
      revenueCatProductId: revenueCatProductId == null && nullToAbsent
          ? const Value.absent()
          : Value(revenueCatProductId),
      revenueCatEntitlementId: revenueCatEntitlementId == null && nullToAbsent
          ? const Value.absent()
          : Value(revenueCatEntitlementId),
      featuresJson: Value(featuresJson),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory LocalSubscriptionPlan.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSubscriptionPlan(
      isarId: serializer.fromJson<int>(json['isarId']),
      planId: serializer.fromJson<String>(json['planId']),
      planName: serializer.fromJson<String>(json['planName']),
      type: serializer.fromJson<String>(json['type']),
      price: serializer.fromJson<double>(json['price']),
      formattedPriceLabel:
          serializer.fromJson<String?>(json['formattedPriceLabel']),
      tier: serializer.fromJson<String?>(json['tier']),
      monthlyMessageLimit:
          serializer.fromJson<int?>(json['monthlyMessageLimit']),
      monthlyCallMinutesLimit:
          serializer.fromJson<int?>(json['monthlyCallMinutesLimit']),
      videoCallMinutesLimit:
          serializer.fromJson<int?>(json['videoCallMinutesLimit']),
      maxFileSizeMB: serializer.fromJson<int?>(json['maxFileSizeMB']),
      storageQuotaMB: serializer.fromJson<int?>(json['storageQuotaMB']),
      monthlyDownloadQuotaMB:
          serializer.fromJson<int?>(json['monthlyDownloadQuotaMB']),
      devicesAllowed: serializer.fromJson<int?>(json['devicesAllowed']),
      monthlyReferralLimit:
          serializer.fromJson<int?>(json['monthlyReferralLimit']),
      monthlyEarningsCapUSD:
          serializer.fromJson<double?>(json['monthlyEarningsCapUSD']),
      withdrawalMaxAmountUSD:
          serializer.fromJson<double?>(json['withdrawalMaxAmountUSD']),
      withdrawalMaxFrequencyPerMonth:
          serializer.fromJson<int?>(json['withdrawalMaxFrequencyPerMonth']),
      withdrawalMinPoints:
          serializer.fromJson<int?>(json['withdrawalMinPoints']),
      giftsCanSend: serializer.fromJson<bool?>(json['giftsCanSend']),
      giftsCanReceive: serializer.fromJson<bool?>(json['giftsCanReceive']),
      giftLevel: serializer.fromJson<String?>(json['giftLevel']),
      customizationLevel:
          serializer.fromJson<String?>(json['customizationLevel']),
      supportLevel: serializer.fromJson<String?>(json['supportLevel']),
      earlyAccess: serializer.fromJson<bool?>(json['earlyAccess']),
      contestAccessLevel:
          serializer.fromJson<String?>(json['contestAccessLevel']),
      noAds: serializer.fromJson<bool?>(json['noAds']),
      noDataSelling: serializer.fromJson<bool?>(json['noDataSelling']),
      minimalDataCollection:
          serializer.fromJson<bool?>(json['minimalDataCollection']),
      dataOwnershipCompliance:
          serializer.fromJson<bool?>(json['dataOwnershipCompliance']),
      encryptedMessaging:
          serializer.fromJson<bool?>(json['encryptedMessaging']),
      groupMessaging: serializer.fromJson<bool?>(json['groupMessaging']),
      customContactLists:
          serializer.fromJson<bool?>(json['customContactLists']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      revenueCatProductId:
          serializer.fromJson<String?>(json['revenueCatProductId']),
      revenueCatEntitlementId:
          serializer.fromJson<String?>(json['revenueCatEntitlementId']),
      featuresJson: serializer.fromJson<String>(json['featuresJson']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'planId': serializer.toJson<String>(planId),
      'planName': serializer.toJson<String>(planName),
      'type': serializer.toJson<String>(type),
      'price': serializer.toJson<double>(price),
      'formattedPriceLabel': serializer.toJson<String?>(formattedPriceLabel),
      'tier': serializer.toJson<String?>(tier),
      'monthlyMessageLimit': serializer.toJson<int?>(monthlyMessageLimit),
      'monthlyCallMinutesLimit':
          serializer.toJson<int?>(monthlyCallMinutesLimit),
      'videoCallMinutesLimit': serializer.toJson<int?>(videoCallMinutesLimit),
      'maxFileSizeMB': serializer.toJson<int?>(maxFileSizeMB),
      'storageQuotaMB': serializer.toJson<int?>(storageQuotaMB),
      'monthlyDownloadQuotaMB': serializer.toJson<int?>(monthlyDownloadQuotaMB),
      'devicesAllowed': serializer.toJson<int?>(devicesAllowed),
      'monthlyReferralLimit': serializer.toJson<int?>(monthlyReferralLimit),
      'monthlyEarningsCapUSD':
          serializer.toJson<double?>(monthlyEarningsCapUSD),
      'withdrawalMaxAmountUSD':
          serializer.toJson<double?>(withdrawalMaxAmountUSD),
      'withdrawalMaxFrequencyPerMonth':
          serializer.toJson<int?>(withdrawalMaxFrequencyPerMonth),
      'withdrawalMinPoints': serializer.toJson<int?>(withdrawalMinPoints),
      'giftsCanSend': serializer.toJson<bool?>(giftsCanSend),
      'giftsCanReceive': serializer.toJson<bool?>(giftsCanReceive),
      'giftLevel': serializer.toJson<String?>(giftLevel),
      'customizationLevel': serializer.toJson<String?>(customizationLevel),
      'supportLevel': serializer.toJson<String?>(supportLevel),
      'earlyAccess': serializer.toJson<bool?>(earlyAccess),
      'contestAccessLevel': serializer.toJson<String?>(contestAccessLevel),
      'noAds': serializer.toJson<bool?>(noAds),
      'noDataSelling': serializer.toJson<bool?>(noDataSelling),
      'minimalDataCollection': serializer.toJson<bool?>(minimalDataCollection),
      'dataOwnershipCompliance':
          serializer.toJson<bool?>(dataOwnershipCompliance),
      'encryptedMessaging': serializer.toJson<bool?>(encryptedMessaging),
      'groupMessaging': serializer.toJson<bool?>(groupMessaging),
      'customContactLists': serializer.toJson<bool?>(customContactLists),
      'isActive': serializer.toJson<bool>(isActive),
      'revenueCatProductId': serializer.toJson<String?>(revenueCatProductId),
      'revenueCatEntitlementId':
          serializer.toJson<String?>(revenueCatEntitlementId),
      'featuresJson': serializer.toJson<String>(featuresJson),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  LocalSubscriptionPlan copyWith(
          {int? isarId,
          String? planId,
          String? planName,
          String? type,
          double? price,
          Value<String?> formattedPriceLabel = const Value.absent(),
          Value<String?> tier = const Value.absent(),
          Value<int?> monthlyMessageLimit = const Value.absent(),
          Value<int?> monthlyCallMinutesLimit = const Value.absent(),
          Value<int?> videoCallMinutesLimit = const Value.absent(),
          Value<int?> maxFileSizeMB = const Value.absent(),
          Value<int?> storageQuotaMB = const Value.absent(),
          Value<int?> monthlyDownloadQuotaMB = const Value.absent(),
          Value<int?> devicesAllowed = const Value.absent(),
          Value<int?> monthlyReferralLimit = const Value.absent(),
          Value<double?> monthlyEarningsCapUSD = const Value.absent(),
          Value<double?> withdrawalMaxAmountUSD = const Value.absent(),
          Value<int?> withdrawalMaxFrequencyPerMonth = const Value.absent(),
          Value<int?> withdrawalMinPoints = const Value.absent(),
          Value<bool?> giftsCanSend = const Value.absent(),
          Value<bool?> giftsCanReceive = const Value.absent(),
          Value<String?> giftLevel = const Value.absent(),
          Value<String?> customizationLevel = const Value.absent(),
          Value<String?> supportLevel = const Value.absent(),
          Value<bool?> earlyAccess = const Value.absent(),
          Value<String?> contestAccessLevel = const Value.absent(),
          Value<bool?> noAds = const Value.absent(),
          Value<bool?> noDataSelling = const Value.absent(),
          Value<bool?> minimalDataCollection = const Value.absent(),
          Value<bool?> dataOwnershipCompliance = const Value.absent(),
          Value<bool?> encryptedMessaging = const Value.absent(),
          Value<bool?> groupMessaging = const Value.absent(),
          Value<bool?> customContactLists = const Value.absent(),
          bool? isActive,
          Value<String?> revenueCatProductId = const Value.absent(),
          Value<String?> revenueCatEntitlementId = const Value.absent(),
          String? featuresJson,
          Value<DateTime?> createdAt = const Value.absent(),
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      LocalSubscriptionPlan(
        isarId: isarId ?? this.isarId,
        planId: planId ?? this.planId,
        planName: planName ?? this.planName,
        type: type ?? this.type,
        price: price ?? this.price,
        formattedPriceLabel: formattedPriceLabel.present
            ? formattedPriceLabel.value
            : this.formattedPriceLabel,
        tier: tier.present ? tier.value : this.tier,
        monthlyMessageLimit: monthlyMessageLimit.present
            ? monthlyMessageLimit.value
            : this.monthlyMessageLimit,
        monthlyCallMinutesLimit: monthlyCallMinutesLimit.present
            ? monthlyCallMinutesLimit.value
            : this.monthlyCallMinutesLimit,
        videoCallMinutesLimit: videoCallMinutesLimit.present
            ? videoCallMinutesLimit.value
            : this.videoCallMinutesLimit,
        maxFileSizeMB:
            maxFileSizeMB.present ? maxFileSizeMB.value : this.maxFileSizeMB,
        storageQuotaMB:
            storageQuotaMB.present ? storageQuotaMB.value : this.storageQuotaMB,
        monthlyDownloadQuotaMB: monthlyDownloadQuotaMB.present
            ? monthlyDownloadQuotaMB.value
            : this.monthlyDownloadQuotaMB,
        devicesAllowed:
            devicesAllowed.present ? devicesAllowed.value : this.devicesAllowed,
        monthlyReferralLimit: monthlyReferralLimit.present
            ? monthlyReferralLimit.value
            : this.monthlyReferralLimit,
        monthlyEarningsCapUSD: monthlyEarningsCapUSD.present
            ? monthlyEarningsCapUSD.value
            : this.monthlyEarningsCapUSD,
        withdrawalMaxAmountUSD: withdrawalMaxAmountUSD.present
            ? withdrawalMaxAmountUSD.value
            : this.withdrawalMaxAmountUSD,
        withdrawalMaxFrequencyPerMonth: withdrawalMaxFrequencyPerMonth.present
            ? withdrawalMaxFrequencyPerMonth.value
            : this.withdrawalMaxFrequencyPerMonth,
        withdrawalMinPoints: withdrawalMinPoints.present
            ? withdrawalMinPoints.value
            : this.withdrawalMinPoints,
        giftsCanSend:
            giftsCanSend.present ? giftsCanSend.value : this.giftsCanSend,
        giftsCanReceive: giftsCanReceive.present
            ? giftsCanReceive.value
            : this.giftsCanReceive,
        giftLevel: giftLevel.present ? giftLevel.value : this.giftLevel,
        customizationLevel: customizationLevel.present
            ? customizationLevel.value
            : this.customizationLevel,
        supportLevel:
            supportLevel.present ? supportLevel.value : this.supportLevel,
        earlyAccess: earlyAccess.present ? earlyAccess.value : this.earlyAccess,
        contestAccessLevel: contestAccessLevel.present
            ? contestAccessLevel.value
            : this.contestAccessLevel,
        noAds: noAds.present ? noAds.value : this.noAds,
        noDataSelling:
            noDataSelling.present ? noDataSelling.value : this.noDataSelling,
        minimalDataCollection: minimalDataCollection.present
            ? minimalDataCollection.value
            : this.minimalDataCollection,
        dataOwnershipCompliance: dataOwnershipCompliance.present
            ? dataOwnershipCompliance.value
            : this.dataOwnershipCompliance,
        encryptedMessaging: encryptedMessaging.present
            ? encryptedMessaging.value
            : this.encryptedMessaging,
        groupMessaging:
            groupMessaging.present ? groupMessaging.value : this.groupMessaging,
        customContactLists: customContactLists.present
            ? customContactLists.value
            : this.customContactLists,
        isActive: isActive ?? this.isActive,
        revenueCatProductId: revenueCatProductId.present
            ? revenueCatProductId.value
            : this.revenueCatProductId,
        revenueCatEntitlementId: revenueCatEntitlementId.present
            ? revenueCatEntitlementId.value
            : this.revenueCatEntitlementId,
        featuresJson: featuresJson ?? this.featuresJson,
        createdAt: createdAt.present ? createdAt.value : this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  LocalSubscriptionPlan copyWithCompanion(
      LocalSubscriptionPlansCompanion data) {
    return LocalSubscriptionPlan(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      planId: data.planId.present ? data.planId.value : this.planId,
      planName: data.planName.present ? data.planName.value : this.planName,
      type: data.type.present ? data.type.value : this.type,
      price: data.price.present ? data.price.value : this.price,
      formattedPriceLabel: data.formattedPriceLabel.present
          ? data.formattedPriceLabel.value
          : this.formattedPriceLabel,
      tier: data.tier.present ? data.tier.value : this.tier,
      monthlyMessageLimit: data.monthlyMessageLimit.present
          ? data.monthlyMessageLimit.value
          : this.monthlyMessageLimit,
      monthlyCallMinutesLimit: data.monthlyCallMinutesLimit.present
          ? data.monthlyCallMinutesLimit.value
          : this.monthlyCallMinutesLimit,
      videoCallMinutesLimit: data.videoCallMinutesLimit.present
          ? data.videoCallMinutesLimit.value
          : this.videoCallMinutesLimit,
      maxFileSizeMB: data.maxFileSizeMB.present
          ? data.maxFileSizeMB.value
          : this.maxFileSizeMB,
      storageQuotaMB: data.storageQuotaMB.present
          ? data.storageQuotaMB.value
          : this.storageQuotaMB,
      monthlyDownloadQuotaMB: data.monthlyDownloadQuotaMB.present
          ? data.monthlyDownloadQuotaMB.value
          : this.monthlyDownloadQuotaMB,
      devicesAllowed: data.devicesAllowed.present
          ? data.devicesAllowed.value
          : this.devicesAllowed,
      monthlyReferralLimit: data.monthlyReferralLimit.present
          ? data.monthlyReferralLimit.value
          : this.monthlyReferralLimit,
      monthlyEarningsCapUSD: data.monthlyEarningsCapUSD.present
          ? data.monthlyEarningsCapUSD.value
          : this.monthlyEarningsCapUSD,
      withdrawalMaxAmountUSD: data.withdrawalMaxAmountUSD.present
          ? data.withdrawalMaxAmountUSD.value
          : this.withdrawalMaxAmountUSD,
      withdrawalMaxFrequencyPerMonth:
          data.withdrawalMaxFrequencyPerMonth.present
              ? data.withdrawalMaxFrequencyPerMonth.value
              : this.withdrawalMaxFrequencyPerMonth,
      withdrawalMinPoints: data.withdrawalMinPoints.present
          ? data.withdrawalMinPoints.value
          : this.withdrawalMinPoints,
      giftsCanSend: data.giftsCanSend.present
          ? data.giftsCanSend.value
          : this.giftsCanSend,
      giftsCanReceive: data.giftsCanReceive.present
          ? data.giftsCanReceive.value
          : this.giftsCanReceive,
      giftLevel: data.giftLevel.present ? data.giftLevel.value : this.giftLevel,
      customizationLevel: data.customizationLevel.present
          ? data.customizationLevel.value
          : this.customizationLevel,
      supportLevel: data.supportLevel.present
          ? data.supportLevel.value
          : this.supportLevel,
      earlyAccess:
          data.earlyAccess.present ? data.earlyAccess.value : this.earlyAccess,
      contestAccessLevel: data.contestAccessLevel.present
          ? data.contestAccessLevel.value
          : this.contestAccessLevel,
      noAds: data.noAds.present ? data.noAds.value : this.noAds,
      noDataSelling: data.noDataSelling.present
          ? data.noDataSelling.value
          : this.noDataSelling,
      minimalDataCollection: data.minimalDataCollection.present
          ? data.minimalDataCollection.value
          : this.minimalDataCollection,
      dataOwnershipCompliance: data.dataOwnershipCompliance.present
          ? data.dataOwnershipCompliance.value
          : this.dataOwnershipCompliance,
      encryptedMessaging: data.encryptedMessaging.present
          ? data.encryptedMessaging.value
          : this.encryptedMessaging,
      groupMessaging: data.groupMessaging.present
          ? data.groupMessaging.value
          : this.groupMessaging,
      customContactLists: data.customContactLists.present
          ? data.customContactLists.value
          : this.customContactLists,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      revenueCatProductId: data.revenueCatProductId.present
          ? data.revenueCatProductId.value
          : this.revenueCatProductId,
      revenueCatEntitlementId: data.revenueCatEntitlementId.present
          ? data.revenueCatEntitlementId.value
          : this.revenueCatEntitlementId,
      featuresJson: data.featuresJson.present
          ? data.featuresJson.value
          : this.featuresJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSubscriptionPlan(')
          ..write('isarId: $isarId, ')
          ..write('planId: $planId, ')
          ..write('planName: $planName, ')
          ..write('type: $type, ')
          ..write('price: $price, ')
          ..write('formattedPriceLabel: $formattedPriceLabel, ')
          ..write('tier: $tier, ')
          ..write('monthlyMessageLimit: $monthlyMessageLimit, ')
          ..write('monthlyCallMinutesLimit: $monthlyCallMinutesLimit, ')
          ..write('videoCallMinutesLimit: $videoCallMinutesLimit, ')
          ..write('maxFileSizeMB: $maxFileSizeMB, ')
          ..write('storageQuotaMB: $storageQuotaMB, ')
          ..write('monthlyDownloadQuotaMB: $monthlyDownloadQuotaMB, ')
          ..write('devicesAllowed: $devicesAllowed, ')
          ..write('monthlyReferralLimit: $monthlyReferralLimit, ')
          ..write('monthlyEarningsCapUSD: $monthlyEarningsCapUSD, ')
          ..write('withdrawalMaxAmountUSD: $withdrawalMaxAmountUSD, ')
          ..write(
              'withdrawalMaxFrequencyPerMonth: $withdrawalMaxFrequencyPerMonth, ')
          ..write('withdrawalMinPoints: $withdrawalMinPoints, ')
          ..write('giftsCanSend: $giftsCanSend, ')
          ..write('giftsCanReceive: $giftsCanReceive, ')
          ..write('giftLevel: $giftLevel, ')
          ..write('customizationLevel: $customizationLevel, ')
          ..write('supportLevel: $supportLevel, ')
          ..write('earlyAccess: $earlyAccess, ')
          ..write('contestAccessLevel: $contestAccessLevel, ')
          ..write('noAds: $noAds, ')
          ..write('noDataSelling: $noDataSelling, ')
          ..write('minimalDataCollection: $minimalDataCollection, ')
          ..write('dataOwnershipCompliance: $dataOwnershipCompliance, ')
          ..write('encryptedMessaging: $encryptedMessaging, ')
          ..write('groupMessaging: $groupMessaging, ')
          ..write('customContactLists: $customContactLists, ')
          ..write('isActive: $isActive, ')
          ..write('revenueCatProductId: $revenueCatProductId, ')
          ..write('revenueCatEntitlementId: $revenueCatEntitlementId, ')
          ..write('featuresJson: $featuresJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        isarId,
        planId,
        planName,
        type,
        price,
        formattedPriceLabel,
        tier,
        monthlyMessageLimit,
        monthlyCallMinutesLimit,
        videoCallMinutesLimit,
        maxFileSizeMB,
        storageQuotaMB,
        monthlyDownloadQuotaMB,
        devicesAllowed,
        monthlyReferralLimit,
        monthlyEarningsCapUSD,
        withdrawalMaxAmountUSD,
        withdrawalMaxFrequencyPerMonth,
        withdrawalMinPoints,
        giftsCanSend,
        giftsCanReceive,
        giftLevel,
        customizationLevel,
        supportLevel,
        earlyAccess,
        contestAccessLevel,
        noAds,
        noDataSelling,
        minimalDataCollection,
        dataOwnershipCompliance,
        encryptedMessaging,
        groupMessaging,
        customContactLists,
        isActive,
        revenueCatProductId,
        revenueCatEntitlementId,
        featuresJson,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSubscriptionPlan &&
          other.isarId == this.isarId &&
          other.planId == this.planId &&
          other.planName == this.planName &&
          other.type == this.type &&
          other.price == this.price &&
          other.formattedPriceLabel == this.formattedPriceLabel &&
          other.tier == this.tier &&
          other.monthlyMessageLimit == this.monthlyMessageLimit &&
          other.monthlyCallMinutesLimit == this.monthlyCallMinutesLimit &&
          other.videoCallMinutesLimit == this.videoCallMinutesLimit &&
          other.maxFileSizeMB == this.maxFileSizeMB &&
          other.storageQuotaMB == this.storageQuotaMB &&
          other.monthlyDownloadQuotaMB == this.monthlyDownloadQuotaMB &&
          other.devicesAllowed == this.devicesAllowed &&
          other.monthlyReferralLimit == this.monthlyReferralLimit &&
          other.monthlyEarningsCapUSD == this.monthlyEarningsCapUSD &&
          other.withdrawalMaxAmountUSD == this.withdrawalMaxAmountUSD &&
          other.withdrawalMaxFrequencyPerMonth ==
              this.withdrawalMaxFrequencyPerMonth &&
          other.withdrawalMinPoints == this.withdrawalMinPoints &&
          other.giftsCanSend == this.giftsCanSend &&
          other.giftsCanReceive == this.giftsCanReceive &&
          other.giftLevel == this.giftLevel &&
          other.customizationLevel == this.customizationLevel &&
          other.supportLevel == this.supportLevel &&
          other.earlyAccess == this.earlyAccess &&
          other.contestAccessLevel == this.contestAccessLevel &&
          other.noAds == this.noAds &&
          other.noDataSelling == this.noDataSelling &&
          other.minimalDataCollection == this.minimalDataCollection &&
          other.dataOwnershipCompliance == this.dataOwnershipCompliance &&
          other.encryptedMessaging == this.encryptedMessaging &&
          other.groupMessaging == this.groupMessaging &&
          other.customContactLists == this.customContactLists &&
          other.isActive == this.isActive &&
          other.revenueCatProductId == this.revenueCatProductId &&
          other.revenueCatEntitlementId == this.revenueCatEntitlementId &&
          other.featuresJson == this.featuresJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalSubscriptionPlansCompanion
    extends UpdateCompanion<LocalSubscriptionPlan> {
  final Value<int> isarId;
  final Value<String> planId;
  final Value<String> planName;
  final Value<String> type;
  final Value<double> price;
  final Value<String?> formattedPriceLabel;
  final Value<String?> tier;
  final Value<int?> monthlyMessageLimit;
  final Value<int?> monthlyCallMinutesLimit;
  final Value<int?> videoCallMinutesLimit;
  final Value<int?> maxFileSizeMB;
  final Value<int?> storageQuotaMB;
  final Value<int?> monthlyDownloadQuotaMB;
  final Value<int?> devicesAllowed;
  final Value<int?> monthlyReferralLimit;
  final Value<double?> monthlyEarningsCapUSD;
  final Value<double?> withdrawalMaxAmountUSD;
  final Value<int?> withdrawalMaxFrequencyPerMonth;
  final Value<int?> withdrawalMinPoints;
  final Value<bool?> giftsCanSend;
  final Value<bool?> giftsCanReceive;
  final Value<String?> giftLevel;
  final Value<String?> customizationLevel;
  final Value<String?> supportLevel;
  final Value<bool?> earlyAccess;
  final Value<String?> contestAccessLevel;
  final Value<bool?> noAds;
  final Value<bool?> noDataSelling;
  final Value<bool?> minimalDataCollection;
  final Value<bool?> dataOwnershipCompliance;
  final Value<bool?> encryptedMessaging;
  final Value<bool?> groupMessaging;
  final Value<bool?> customContactLists;
  final Value<bool> isActive;
  final Value<String?> revenueCatProductId;
  final Value<String?> revenueCatEntitlementId;
  final Value<String> featuresJson;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  const LocalSubscriptionPlansCompanion({
    this.isarId = const Value.absent(),
    this.planId = const Value.absent(),
    this.planName = const Value.absent(),
    this.type = const Value.absent(),
    this.price = const Value.absent(),
    this.formattedPriceLabel = const Value.absent(),
    this.tier = const Value.absent(),
    this.monthlyMessageLimit = const Value.absent(),
    this.monthlyCallMinutesLimit = const Value.absent(),
    this.videoCallMinutesLimit = const Value.absent(),
    this.maxFileSizeMB = const Value.absent(),
    this.storageQuotaMB = const Value.absent(),
    this.monthlyDownloadQuotaMB = const Value.absent(),
    this.devicesAllowed = const Value.absent(),
    this.monthlyReferralLimit = const Value.absent(),
    this.monthlyEarningsCapUSD = const Value.absent(),
    this.withdrawalMaxAmountUSD = const Value.absent(),
    this.withdrawalMaxFrequencyPerMonth = const Value.absent(),
    this.withdrawalMinPoints = const Value.absent(),
    this.giftsCanSend = const Value.absent(),
    this.giftsCanReceive = const Value.absent(),
    this.giftLevel = const Value.absent(),
    this.customizationLevel = const Value.absent(),
    this.supportLevel = const Value.absent(),
    this.earlyAccess = const Value.absent(),
    this.contestAccessLevel = const Value.absent(),
    this.noAds = const Value.absent(),
    this.noDataSelling = const Value.absent(),
    this.minimalDataCollection = const Value.absent(),
    this.dataOwnershipCompliance = const Value.absent(),
    this.encryptedMessaging = const Value.absent(),
    this.groupMessaging = const Value.absent(),
    this.customContactLists = const Value.absent(),
    this.isActive = const Value.absent(),
    this.revenueCatProductId = const Value.absent(),
    this.revenueCatEntitlementId = const Value.absent(),
    this.featuresJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LocalSubscriptionPlansCompanion.insert({
    this.isarId = const Value.absent(),
    required String planId,
    required String planName,
    required String type,
    required double price,
    this.formattedPriceLabel = const Value.absent(),
    this.tier = const Value.absent(),
    this.monthlyMessageLimit = const Value.absent(),
    this.monthlyCallMinutesLimit = const Value.absent(),
    this.videoCallMinutesLimit = const Value.absent(),
    this.maxFileSizeMB = const Value.absent(),
    this.storageQuotaMB = const Value.absent(),
    this.monthlyDownloadQuotaMB = const Value.absent(),
    this.devicesAllowed = const Value.absent(),
    this.monthlyReferralLimit = const Value.absent(),
    this.monthlyEarningsCapUSD = const Value.absent(),
    this.withdrawalMaxAmountUSD = const Value.absent(),
    this.withdrawalMaxFrequencyPerMonth = const Value.absent(),
    this.withdrawalMinPoints = const Value.absent(),
    this.giftsCanSend = const Value.absent(),
    this.giftsCanReceive = const Value.absent(),
    this.giftLevel = const Value.absent(),
    this.customizationLevel = const Value.absent(),
    this.supportLevel = const Value.absent(),
    this.earlyAccess = const Value.absent(),
    this.contestAccessLevel = const Value.absent(),
    this.noAds = const Value.absent(),
    this.noDataSelling = const Value.absent(),
    this.minimalDataCollection = const Value.absent(),
    this.dataOwnershipCompliance = const Value.absent(),
    this.encryptedMessaging = const Value.absent(),
    this.groupMessaging = const Value.absent(),
    this.customContactLists = const Value.absent(),
    this.isActive = const Value.absent(),
    this.revenueCatProductId = const Value.absent(),
    this.revenueCatEntitlementId = const Value.absent(),
    this.featuresJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : planId = Value(planId),
        planName = Value(planName),
        type = Value(type),
        price = Value(price);
  static Insertable<LocalSubscriptionPlan> custom({
    Expression<int>? isarId,
    Expression<String>? planId,
    Expression<String>? planName,
    Expression<String>? type,
    Expression<double>? price,
    Expression<String>? formattedPriceLabel,
    Expression<String>? tier,
    Expression<int>? monthlyMessageLimit,
    Expression<int>? monthlyCallMinutesLimit,
    Expression<int>? videoCallMinutesLimit,
    Expression<int>? maxFileSizeMB,
    Expression<int>? storageQuotaMB,
    Expression<int>? monthlyDownloadQuotaMB,
    Expression<int>? devicesAllowed,
    Expression<int>? monthlyReferralLimit,
    Expression<double>? monthlyEarningsCapUSD,
    Expression<double>? withdrawalMaxAmountUSD,
    Expression<int>? withdrawalMaxFrequencyPerMonth,
    Expression<int>? withdrawalMinPoints,
    Expression<bool>? giftsCanSend,
    Expression<bool>? giftsCanReceive,
    Expression<String>? giftLevel,
    Expression<String>? customizationLevel,
    Expression<String>? supportLevel,
    Expression<bool>? earlyAccess,
    Expression<String>? contestAccessLevel,
    Expression<bool>? noAds,
    Expression<bool>? noDataSelling,
    Expression<bool>? minimalDataCollection,
    Expression<bool>? dataOwnershipCompliance,
    Expression<bool>? encryptedMessaging,
    Expression<bool>? groupMessaging,
    Expression<bool>? customContactLists,
    Expression<bool>? isActive,
    Expression<String>? revenueCatProductId,
    Expression<String>? revenueCatEntitlementId,
    Expression<String>? featuresJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (planId != null) 'plan_id': planId,
      if (planName != null) 'plan_name': planName,
      if (type != null) 'type': type,
      if (price != null) 'price': price,
      if (formattedPriceLabel != null)
        'formatted_price_label': formattedPriceLabel,
      if (tier != null) 'tier': tier,
      if (monthlyMessageLimit != null)
        'monthly_message_limit': monthlyMessageLimit,
      if (monthlyCallMinutesLimit != null)
        'monthly_call_minutes_limit': monthlyCallMinutesLimit,
      if (videoCallMinutesLimit != null)
        'video_call_minutes_limit': videoCallMinutesLimit,
      if (maxFileSizeMB != null) 'max_file_size_m_b': maxFileSizeMB,
      if (storageQuotaMB != null) 'storage_quota_m_b': storageQuotaMB,
      if (monthlyDownloadQuotaMB != null)
        'monthly_download_quota_m_b': monthlyDownloadQuotaMB,
      if (devicesAllowed != null) 'devices_allowed': devicesAllowed,
      if (monthlyReferralLimit != null)
        'monthly_referral_limit': monthlyReferralLimit,
      if (monthlyEarningsCapUSD != null)
        'monthly_earnings_cap_u_s_d': monthlyEarningsCapUSD,
      if (withdrawalMaxAmountUSD != null)
        'withdrawal_max_amount_u_s_d': withdrawalMaxAmountUSD,
      if (withdrawalMaxFrequencyPerMonth != null)
        'withdrawal_max_frequency_per_month': withdrawalMaxFrequencyPerMonth,
      if (withdrawalMinPoints != null)
        'withdrawal_min_points': withdrawalMinPoints,
      if (giftsCanSend != null) 'gifts_can_send': giftsCanSend,
      if (giftsCanReceive != null) 'gifts_can_receive': giftsCanReceive,
      if (giftLevel != null) 'gift_level': giftLevel,
      if (customizationLevel != null) 'customization_level': customizationLevel,
      if (supportLevel != null) 'support_level': supportLevel,
      if (earlyAccess != null) 'early_access': earlyAccess,
      if (contestAccessLevel != null)
        'contest_access_level': contestAccessLevel,
      if (noAds != null) 'no_ads': noAds,
      if (noDataSelling != null) 'no_data_selling': noDataSelling,
      if (minimalDataCollection != null)
        'minimal_data_collection': minimalDataCollection,
      if (dataOwnershipCompliance != null)
        'data_ownership_compliance': dataOwnershipCompliance,
      if (encryptedMessaging != null) 'encrypted_messaging': encryptedMessaging,
      if (groupMessaging != null) 'group_messaging': groupMessaging,
      if (customContactLists != null)
        'custom_contact_lists': customContactLists,
      if (isActive != null) 'is_active': isActive,
      if (revenueCatProductId != null)
        'revenue_cat_product_id': revenueCatProductId,
      if (revenueCatEntitlementId != null)
        'revenue_cat_entitlement_id': revenueCatEntitlementId,
      if (featuresJson != null) 'features_json': featuresJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LocalSubscriptionPlansCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? planId,
      Value<String>? planName,
      Value<String>? type,
      Value<double>? price,
      Value<String?>? formattedPriceLabel,
      Value<String?>? tier,
      Value<int?>? monthlyMessageLimit,
      Value<int?>? monthlyCallMinutesLimit,
      Value<int?>? videoCallMinutesLimit,
      Value<int?>? maxFileSizeMB,
      Value<int?>? storageQuotaMB,
      Value<int?>? monthlyDownloadQuotaMB,
      Value<int?>? devicesAllowed,
      Value<int?>? monthlyReferralLimit,
      Value<double?>? monthlyEarningsCapUSD,
      Value<double?>? withdrawalMaxAmountUSD,
      Value<int?>? withdrawalMaxFrequencyPerMonth,
      Value<int?>? withdrawalMinPoints,
      Value<bool?>? giftsCanSend,
      Value<bool?>? giftsCanReceive,
      Value<String?>? giftLevel,
      Value<String?>? customizationLevel,
      Value<String?>? supportLevel,
      Value<bool?>? earlyAccess,
      Value<String?>? contestAccessLevel,
      Value<bool?>? noAds,
      Value<bool?>? noDataSelling,
      Value<bool?>? minimalDataCollection,
      Value<bool?>? dataOwnershipCompliance,
      Value<bool?>? encryptedMessaging,
      Value<bool?>? groupMessaging,
      Value<bool?>? customContactLists,
      Value<bool>? isActive,
      Value<String?>? revenueCatProductId,
      Value<String?>? revenueCatEntitlementId,
      Value<String>? featuresJson,
      Value<DateTime?>? createdAt,
      Value<DateTime?>? updatedAt}) {
    return LocalSubscriptionPlansCompanion(
      isarId: isarId ?? this.isarId,
      planId: planId ?? this.planId,
      planName: planName ?? this.planName,
      type: type ?? this.type,
      price: price ?? this.price,
      formattedPriceLabel: formattedPriceLabel ?? this.formattedPriceLabel,
      tier: tier ?? this.tier,
      monthlyMessageLimit: monthlyMessageLimit ?? this.monthlyMessageLimit,
      monthlyCallMinutesLimit:
          monthlyCallMinutesLimit ?? this.monthlyCallMinutesLimit,
      videoCallMinutesLimit:
          videoCallMinutesLimit ?? this.videoCallMinutesLimit,
      maxFileSizeMB: maxFileSizeMB ?? this.maxFileSizeMB,
      storageQuotaMB: storageQuotaMB ?? this.storageQuotaMB,
      monthlyDownloadQuotaMB:
          monthlyDownloadQuotaMB ?? this.monthlyDownloadQuotaMB,
      devicesAllowed: devicesAllowed ?? this.devicesAllowed,
      monthlyReferralLimit: monthlyReferralLimit ?? this.monthlyReferralLimit,
      monthlyEarningsCapUSD:
          monthlyEarningsCapUSD ?? this.monthlyEarningsCapUSD,
      withdrawalMaxAmountUSD:
          withdrawalMaxAmountUSD ?? this.withdrawalMaxAmountUSD,
      withdrawalMaxFrequencyPerMonth:
          withdrawalMaxFrequencyPerMonth ?? this.withdrawalMaxFrequencyPerMonth,
      withdrawalMinPoints: withdrawalMinPoints ?? this.withdrawalMinPoints,
      giftsCanSend: giftsCanSend ?? this.giftsCanSend,
      giftsCanReceive: giftsCanReceive ?? this.giftsCanReceive,
      giftLevel: giftLevel ?? this.giftLevel,
      customizationLevel: customizationLevel ?? this.customizationLevel,
      supportLevel: supportLevel ?? this.supportLevel,
      earlyAccess: earlyAccess ?? this.earlyAccess,
      contestAccessLevel: contestAccessLevel ?? this.contestAccessLevel,
      noAds: noAds ?? this.noAds,
      noDataSelling: noDataSelling ?? this.noDataSelling,
      minimalDataCollection:
          minimalDataCollection ?? this.minimalDataCollection,
      dataOwnershipCompliance:
          dataOwnershipCompliance ?? this.dataOwnershipCompliance,
      encryptedMessaging: encryptedMessaging ?? this.encryptedMessaging,
      groupMessaging: groupMessaging ?? this.groupMessaging,
      customContactLists: customContactLists ?? this.customContactLists,
      isActive: isActive ?? this.isActive,
      revenueCatProductId: revenueCatProductId ?? this.revenueCatProductId,
      revenueCatEntitlementId:
          revenueCatEntitlementId ?? this.revenueCatEntitlementId,
      featuresJson: featuresJson ?? this.featuresJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (planName.present) {
      map['plan_name'] = Variable<String>(planName.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (formattedPriceLabel.present) {
      map['formatted_price_label'] =
          Variable<String>(formattedPriceLabel.value);
    }
    if (tier.present) {
      map['tier'] = Variable<String>(tier.value);
    }
    if (monthlyMessageLimit.present) {
      map['monthly_message_limit'] = Variable<int>(monthlyMessageLimit.value);
    }
    if (monthlyCallMinutesLimit.present) {
      map['monthly_call_minutes_limit'] =
          Variable<int>(monthlyCallMinutesLimit.value);
    }
    if (videoCallMinutesLimit.present) {
      map['video_call_minutes_limit'] =
          Variable<int>(videoCallMinutesLimit.value);
    }
    if (maxFileSizeMB.present) {
      map['max_file_size_m_b'] = Variable<int>(maxFileSizeMB.value);
    }
    if (storageQuotaMB.present) {
      map['storage_quota_m_b'] = Variable<int>(storageQuotaMB.value);
    }
    if (monthlyDownloadQuotaMB.present) {
      map['monthly_download_quota_m_b'] =
          Variable<int>(monthlyDownloadQuotaMB.value);
    }
    if (devicesAllowed.present) {
      map['devices_allowed'] = Variable<int>(devicesAllowed.value);
    }
    if (monthlyReferralLimit.present) {
      map['monthly_referral_limit'] = Variable<int>(monthlyReferralLimit.value);
    }
    if (monthlyEarningsCapUSD.present) {
      map['monthly_earnings_cap_u_s_d'] =
          Variable<double>(monthlyEarningsCapUSD.value);
    }
    if (withdrawalMaxAmountUSD.present) {
      map['withdrawal_max_amount_u_s_d'] =
          Variable<double>(withdrawalMaxAmountUSD.value);
    }
    if (withdrawalMaxFrequencyPerMonth.present) {
      map['withdrawal_max_frequency_per_month'] =
          Variable<int>(withdrawalMaxFrequencyPerMonth.value);
    }
    if (withdrawalMinPoints.present) {
      map['withdrawal_min_points'] = Variable<int>(withdrawalMinPoints.value);
    }
    if (giftsCanSend.present) {
      map['gifts_can_send'] = Variable<bool>(giftsCanSend.value);
    }
    if (giftsCanReceive.present) {
      map['gifts_can_receive'] = Variable<bool>(giftsCanReceive.value);
    }
    if (giftLevel.present) {
      map['gift_level'] = Variable<String>(giftLevel.value);
    }
    if (customizationLevel.present) {
      map['customization_level'] = Variable<String>(customizationLevel.value);
    }
    if (supportLevel.present) {
      map['support_level'] = Variable<String>(supportLevel.value);
    }
    if (earlyAccess.present) {
      map['early_access'] = Variable<bool>(earlyAccess.value);
    }
    if (contestAccessLevel.present) {
      map['contest_access_level'] = Variable<String>(contestAccessLevel.value);
    }
    if (noAds.present) {
      map['no_ads'] = Variable<bool>(noAds.value);
    }
    if (noDataSelling.present) {
      map['no_data_selling'] = Variable<bool>(noDataSelling.value);
    }
    if (minimalDataCollection.present) {
      map['minimal_data_collection'] =
          Variable<bool>(minimalDataCollection.value);
    }
    if (dataOwnershipCompliance.present) {
      map['data_ownership_compliance'] =
          Variable<bool>(dataOwnershipCompliance.value);
    }
    if (encryptedMessaging.present) {
      map['encrypted_messaging'] = Variable<bool>(encryptedMessaging.value);
    }
    if (groupMessaging.present) {
      map['group_messaging'] = Variable<bool>(groupMessaging.value);
    }
    if (customContactLists.present) {
      map['custom_contact_lists'] = Variable<bool>(customContactLists.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (revenueCatProductId.present) {
      map['revenue_cat_product_id'] =
          Variable<String>(revenueCatProductId.value);
    }
    if (revenueCatEntitlementId.present) {
      map['revenue_cat_entitlement_id'] =
          Variable<String>(revenueCatEntitlementId.value);
    }
    if (featuresJson.present) {
      map['features_json'] = Variable<String>(featuresJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSubscriptionPlansCompanion(')
          ..write('isarId: $isarId, ')
          ..write('planId: $planId, ')
          ..write('planName: $planName, ')
          ..write('type: $type, ')
          ..write('price: $price, ')
          ..write('formattedPriceLabel: $formattedPriceLabel, ')
          ..write('tier: $tier, ')
          ..write('monthlyMessageLimit: $monthlyMessageLimit, ')
          ..write('monthlyCallMinutesLimit: $monthlyCallMinutesLimit, ')
          ..write('videoCallMinutesLimit: $videoCallMinutesLimit, ')
          ..write('maxFileSizeMB: $maxFileSizeMB, ')
          ..write('storageQuotaMB: $storageQuotaMB, ')
          ..write('monthlyDownloadQuotaMB: $monthlyDownloadQuotaMB, ')
          ..write('devicesAllowed: $devicesAllowed, ')
          ..write('monthlyReferralLimit: $monthlyReferralLimit, ')
          ..write('monthlyEarningsCapUSD: $monthlyEarningsCapUSD, ')
          ..write('withdrawalMaxAmountUSD: $withdrawalMaxAmountUSD, ')
          ..write(
              'withdrawalMaxFrequencyPerMonth: $withdrawalMaxFrequencyPerMonth, ')
          ..write('withdrawalMinPoints: $withdrawalMinPoints, ')
          ..write('giftsCanSend: $giftsCanSend, ')
          ..write('giftsCanReceive: $giftsCanReceive, ')
          ..write('giftLevel: $giftLevel, ')
          ..write('customizationLevel: $customizationLevel, ')
          ..write('supportLevel: $supportLevel, ')
          ..write('earlyAccess: $earlyAccess, ')
          ..write('contestAccessLevel: $contestAccessLevel, ')
          ..write('noAds: $noAds, ')
          ..write('noDataSelling: $noDataSelling, ')
          ..write('minimalDataCollection: $minimalDataCollection, ')
          ..write('dataOwnershipCompliance: $dataOwnershipCompliance, ')
          ..write('encryptedMessaging: $encryptedMessaging, ')
          ..write('groupMessaging: $groupMessaging, ')
          ..write('customContactLists: $customContactLists, ')
          ..write('isActive: $isActive, ')
          ..write('revenueCatProductId: $revenueCatProductId, ')
          ..write('revenueCatEntitlementId: $revenueCatEntitlementId, ')
          ..write('featuresJson: $featuresJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalDraftMessagesTable extends LocalDraftMessages
    with TableInfo<$LocalDraftMessagesTable, LocalDraftMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDraftMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chatRoomIdMeta =
      const VerificationMeta('chatRoomId');
  @override
  late final GeneratedColumn<String> chatRoomId = GeneratedColumn<String>(
      'chat_room_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isGroupMeta =
      const VerificationMeta('isGroup');
  @override
  late final GeneratedColumn<bool> isGroup = GeneratedColumn<bool>(
      'is_group', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_group" IN (0, 1))'));
  static const VerificationMeta _messageTextMeta =
      const VerificationMeta('messageText');
  @override
  late final GeneratedColumn<String> messageText = GeneratedColumn<String>(
      'message_text', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [isarId, chatRoomId, isGroup, messageText, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_draft_messages';
  @override
  VerificationContext validateIntegrity(Insertable<LocalDraftMessage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('chat_room_id')) {
      context.handle(
          _chatRoomIdMeta,
          chatRoomId.isAcceptableOrUnknown(
              data['chat_room_id']!, _chatRoomIdMeta));
    } else if (isInserting) {
      context.missing(_chatRoomIdMeta);
    }
    if (data.containsKey('is_group')) {
      context.handle(_isGroupMeta,
          isGroup.isAcceptableOrUnknown(data['is_group']!, _isGroupMeta));
    } else if (isInserting) {
      context.missing(_isGroupMeta);
    }
    if (data.containsKey('message_text')) {
      context.handle(
          _messageTextMeta,
          messageText.isAcceptableOrUnknown(
              data['message_text']!, _messageTextMeta));
    } else if (isInserting) {
      context.missing(_messageTextMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalDraftMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDraftMessage(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      chatRoomId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chat_room_id'])!,
      isGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_group'])!,
      messageText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message_text'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalDraftMessagesTable createAlias(String alias) {
    return $LocalDraftMessagesTable(attachedDatabase, alias);
  }
}

class LocalDraftMessage extends DataClass
    implements Insertable<LocalDraftMessage> {
  final int isarId;
  final String chatRoomId;
  final bool isGroup;
  final String messageText;
  final DateTime updatedAt;
  const LocalDraftMessage(
      {required this.isarId,
      required this.chatRoomId,
      required this.isGroup,
      required this.messageText,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['chat_room_id'] = Variable<String>(chatRoomId);
    map['is_group'] = Variable<bool>(isGroup);
    map['message_text'] = Variable<String>(messageText);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalDraftMessagesCompanion toCompanion(bool nullToAbsent) {
    return LocalDraftMessagesCompanion(
      isarId: Value(isarId),
      chatRoomId: Value(chatRoomId),
      isGroup: Value(isGroup),
      messageText: Value(messageText),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalDraftMessage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDraftMessage(
      isarId: serializer.fromJson<int>(json['isarId']),
      chatRoomId: serializer.fromJson<String>(json['chatRoomId']),
      isGroup: serializer.fromJson<bool>(json['isGroup']),
      messageText: serializer.fromJson<String>(json['messageText']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'chatRoomId': serializer.toJson<String>(chatRoomId),
      'isGroup': serializer.toJson<bool>(isGroup),
      'messageText': serializer.toJson<String>(messageText),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalDraftMessage copyWith(
          {int? isarId,
          String? chatRoomId,
          bool? isGroup,
          String? messageText,
          DateTime? updatedAt}) =>
      LocalDraftMessage(
        isarId: isarId ?? this.isarId,
        chatRoomId: chatRoomId ?? this.chatRoomId,
        isGroup: isGroup ?? this.isGroup,
        messageText: messageText ?? this.messageText,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalDraftMessage copyWithCompanion(LocalDraftMessagesCompanion data) {
    return LocalDraftMessage(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      chatRoomId:
          data.chatRoomId.present ? data.chatRoomId.value : this.chatRoomId,
      isGroup: data.isGroup.present ? data.isGroup.value : this.isGroup,
      messageText:
          data.messageText.present ? data.messageText.value : this.messageText,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDraftMessage(')
          ..write('isarId: $isarId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('isGroup: $isGroup, ')
          ..write('messageText: $messageText, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(isarId, chatRoomId, isGroup, messageText, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDraftMessage &&
          other.isarId == this.isarId &&
          other.chatRoomId == this.chatRoomId &&
          other.isGroup == this.isGroup &&
          other.messageText == this.messageText &&
          other.updatedAt == this.updatedAt);
}

class LocalDraftMessagesCompanion extends UpdateCompanion<LocalDraftMessage> {
  final Value<int> isarId;
  final Value<String> chatRoomId;
  final Value<bool> isGroup;
  final Value<String> messageText;
  final Value<DateTime> updatedAt;
  const LocalDraftMessagesCompanion({
    this.isarId = const Value.absent(),
    this.chatRoomId = const Value.absent(),
    this.isGroup = const Value.absent(),
    this.messageText = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LocalDraftMessagesCompanion.insert({
    this.isarId = const Value.absent(),
    required String chatRoomId,
    required bool isGroup,
    required String messageText,
    this.updatedAt = const Value.absent(),
  })  : chatRoomId = Value(chatRoomId),
        isGroup = Value(isGroup),
        messageText = Value(messageText);
  static Insertable<LocalDraftMessage> custom({
    Expression<int>? isarId,
    Expression<String>? chatRoomId,
    Expression<bool>? isGroup,
    Expression<String>? messageText,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (chatRoomId != null) 'chat_room_id': chatRoomId,
      if (isGroup != null) 'is_group': isGroup,
      if (messageText != null) 'message_text': messageText,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LocalDraftMessagesCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? chatRoomId,
      Value<bool>? isGroup,
      Value<String>? messageText,
      Value<DateTime>? updatedAt}) {
    return LocalDraftMessagesCompanion(
      isarId: isarId ?? this.isarId,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      isGroup: isGroup ?? this.isGroup,
      messageText: messageText ?? this.messageText,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (chatRoomId.present) {
      map['chat_room_id'] = Variable<String>(chatRoomId.value);
    }
    if (isGroup.present) {
      map['is_group'] = Variable<bool>(isGroup.value);
    }
    if (messageText.present) {
      map['message_text'] = Variable<String>(messageText.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDraftMessagesCompanion(')
          ..write('isarId: $isarId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('isGroup: $isGroup, ')
          ..write('messageText: $messageText, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalReferralModelsTable extends LocalReferralModels
    with TableInfo<$LocalReferralModelsTable, LocalReferralModel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalReferralModelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _referralIdMeta =
      const VerificationMeta('referralId');
  @override
  late final GeneratedColumn<String> referralId = GeneratedColumn<String>(
      'referral_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _inviterIdMeta =
      const VerificationMeta('inviterId');
  @override
  late final GeneratedColumn<String> inviterId = GeneratedColumn<String>(
      'inviter_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _inviteeIdMeta =
      const VerificationMeta('inviteeId');
  @override
  late final GeneratedColumn<String> inviteeId = GeneratedColumn<String>(
      'invitee_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _inviteeNameMeta =
      const VerificationMeta('inviteeName');
  @override
  late final GeneratedColumn<String> inviteeName = GeneratedColumn<String>(
      'invitee_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _referralCodeMeta =
      const VerificationMeta('referralCode');
  @override
  late final GeneratedColumn<String> referralCode = GeneratedColumn<String>(
      'referral_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rewardEarnedMeta =
      const VerificationMeta('rewardEarned');
  @override
  late final GeneratedColumn<double> rewardEarned = GeneratedColumn<double>(
      'reward_earned', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _pointsEarnedMeta =
      const VerificationMeta('pointsEarned');
  @override
  late final GeneratedColumn<double> pointsEarned = GeneratedColumn<double>(
      'points_earned', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _purchaseTypeMeta =
      const VerificationMeta('purchaseType');
  @override
  late final GeneratedColumn<String> purchaseType = GeneratedColumn<String>(
      'purchase_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fraudFlagMeta =
      const VerificationMeta('fraudFlag');
  @override
  late final GeneratedColumn<bool> fraudFlag = GeneratedColumn<bool>(
      'fraud_flag', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("fraud_flag" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _needsSyncMeta =
      const VerificationMeta('needsSync');
  @override
  late final GeneratedColumn<bool> needsSync = GeneratedColumn<bool>(
      'needs_sync', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("needs_sync" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        referralId,
        inviterId,
        inviteeId,
        inviteeName,
        referralCode,
        method,
        rewardEarned,
        pointsEarned,
        purchaseType,
        fraudFlag,
        createdAt,
        lastSyncedAt,
        needsSync
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_referral_models';
  @override
  VerificationContext validateIntegrity(Insertable<LocalReferralModel> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('referral_id')) {
      context.handle(
          _referralIdMeta,
          referralId.isAcceptableOrUnknown(
              data['referral_id']!, _referralIdMeta));
    } else if (isInserting) {
      context.missing(_referralIdMeta);
    }
    if (data.containsKey('inviter_id')) {
      context.handle(_inviterIdMeta,
          inviterId.isAcceptableOrUnknown(data['inviter_id']!, _inviterIdMeta));
    } else if (isInserting) {
      context.missing(_inviterIdMeta);
    }
    if (data.containsKey('invitee_id')) {
      context.handle(_inviteeIdMeta,
          inviteeId.isAcceptableOrUnknown(data['invitee_id']!, _inviteeIdMeta));
    } else if (isInserting) {
      context.missing(_inviteeIdMeta);
    }
    if (data.containsKey('invitee_name')) {
      context.handle(
          _inviteeNameMeta,
          inviteeName.isAcceptableOrUnknown(
              data['invitee_name']!, _inviteeNameMeta));
    } else if (isInserting) {
      context.missing(_inviteeNameMeta);
    }
    if (data.containsKey('referral_code')) {
      context.handle(
          _referralCodeMeta,
          referralCode.isAcceptableOrUnknown(
              data['referral_code']!, _referralCodeMeta));
    } else if (isInserting) {
      context.missing(_referralCodeMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('reward_earned')) {
      context.handle(
          _rewardEarnedMeta,
          rewardEarned.isAcceptableOrUnknown(
              data['reward_earned']!, _rewardEarnedMeta));
    } else if (isInserting) {
      context.missing(_rewardEarnedMeta);
    }
    if (data.containsKey('points_earned')) {
      context.handle(
          _pointsEarnedMeta,
          pointsEarned.isAcceptableOrUnknown(
              data['points_earned']!, _pointsEarnedMeta));
    } else if (isInserting) {
      context.missing(_pointsEarnedMeta);
    }
    if (data.containsKey('purchase_type')) {
      context.handle(
          _purchaseTypeMeta,
          purchaseType.isAcceptableOrUnknown(
              data['purchase_type']!, _purchaseTypeMeta));
    }
    if (data.containsKey('fraud_flag')) {
      context.handle(_fraudFlagMeta,
          fraudFlag.isAcceptableOrUnknown(data['fraud_flag']!, _fraudFlagMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('needs_sync')) {
      context.handle(_needsSyncMeta,
          needsSync.isAcceptableOrUnknown(data['needs_sync']!, _needsSyncMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalReferralModel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReferralModel(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      referralId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}referral_id'])!,
      inviterId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}inviter_id'])!,
      inviteeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invitee_id'])!,
      inviteeName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invitee_name'])!,
      referralCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}referral_code'])!,
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      rewardEarned: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}reward_earned'])!,
      pointsEarned: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}points_earned'])!,
      purchaseType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purchase_type']),
      fraudFlag: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}fraud_flag'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at'])!,
      needsSync: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}needs_sync'])!,
    );
  }

  @override
  $LocalReferralModelsTable createAlias(String alias) {
    return $LocalReferralModelsTable(attachedDatabase, alias);
  }
}

class LocalReferralModel extends DataClass
    implements Insertable<LocalReferralModel> {
  final int isarId;
  final String referralId;
  final String inviterId;
  final String inviteeId;
  final String inviteeName;
  final String referralCode;
  final String method;
  final double rewardEarned;
  final double pointsEarned;
  final String? purchaseType;
  final bool fraudFlag;
  final DateTime createdAt;
  final DateTime lastSyncedAt;
  final bool needsSync;
  const LocalReferralModel(
      {required this.isarId,
      required this.referralId,
      required this.inviterId,
      required this.inviteeId,
      required this.inviteeName,
      required this.referralCode,
      required this.method,
      required this.rewardEarned,
      required this.pointsEarned,
      this.purchaseType,
      required this.fraudFlag,
      required this.createdAt,
      required this.lastSyncedAt,
      required this.needsSync});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['referral_id'] = Variable<String>(referralId);
    map['inviter_id'] = Variable<String>(inviterId);
    map['invitee_id'] = Variable<String>(inviteeId);
    map['invitee_name'] = Variable<String>(inviteeName);
    map['referral_code'] = Variable<String>(referralCode);
    map['method'] = Variable<String>(method);
    map['reward_earned'] = Variable<double>(rewardEarned);
    map['points_earned'] = Variable<double>(pointsEarned);
    if (!nullToAbsent || purchaseType != null) {
      map['purchase_type'] = Variable<String>(purchaseType);
    }
    map['fraud_flag'] = Variable<bool>(fraudFlag);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    map['needs_sync'] = Variable<bool>(needsSync);
    return map;
  }

  LocalReferralModelsCompanion toCompanion(bool nullToAbsent) {
    return LocalReferralModelsCompanion(
      isarId: Value(isarId),
      referralId: Value(referralId),
      inviterId: Value(inviterId),
      inviteeId: Value(inviteeId),
      inviteeName: Value(inviteeName),
      referralCode: Value(referralCode),
      method: Value(method),
      rewardEarned: Value(rewardEarned),
      pointsEarned: Value(pointsEarned),
      purchaseType: purchaseType == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseType),
      fraudFlag: Value(fraudFlag),
      createdAt: Value(createdAt),
      lastSyncedAt: Value(lastSyncedAt),
      needsSync: Value(needsSync),
    );
  }

  factory LocalReferralModel.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReferralModel(
      isarId: serializer.fromJson<int>(json['isarId']),
      referralId: serializer.fromJson<String>(json['referralId']),
      inviterId: serializer.fromJson<String>(json['inviterId']),
      inviteeId: serializer.fromJson<String>(json['inviteeId']),
      inviteeName: serializer.fromJson<String>(json['inviteeName']),
      referralCode: serializer.fromJson<String>(json['referralCode']),
      method: serializer.fromJson<String>(json['method']),
      rewardEarned: serializer.fromJson<double>(json['rewardEarned']),
      pointsEarned: serializer.fromJson<double>(json['pointsEarned']),
      purchaseType: serializer.fromJson<String?>(json['purchaseType']),
      fraudFlag: serializer.fromJson<bool>(json['fraudFlag']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
      needsSync: serializer.fromJson<bool>(json['needsSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'referralId': serializer.toJson<String>(referralId),
      'inviterId': serializer.toJson<String>(inviterId),
      'inviteeId': serializer.toJson<String>(inviteeId),
      'inviteeName': serializer.toJson<String>(inviteeName),
      'referralCode': serializer.toJson<String>(referralCode),
      'method': serializer.toJson<String>(method),
      'rewardEarned': serializer.toJson<double>(rewardEarned),
      'pointsEarned': serializer.toJson<double>(pointsEarned),
      'purchaseType': serializer.toJson<String?>(purchaseType),
      'fraudFlag': serializer.toJson<bool>(fraudFlag),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
      'needsSync': serializer.toJson<bool>(needsSync),
    };
  }

  LocalReferralModel copyWith(
          {int? isarId,
          String? referralId,
          String? inviterId,
          String? inviteeId,
          String? inviteeName,
          String? referralCode,
          String? method,
          double? rewardEarned,
          double? pointsEarned,
          Value<String?> purchaseType = const Value.absent(),
          bool? fraudFlag,
          DateTime? createdAt,
          DateTime? lastSyncedAt,
          bool? needsSync}) =>
      LocalReferralModel(
        isarId: isarId ?? this.isarId,
        referralId: referralId ?? this.referralId,
        inviterId: inviterId ?? this.inviterId,
        inviteeId: inviteeId ?? this.inviteeId,
        inviteeName: inviteeName ?? this.inviteeName,
        referralCode: referralCode ?? this.referralCode,
        method: method ?? this.method,
        rewardEarned: rewardEarned ?? this.rewardEarned,
        pointsEarned: pointsEarned ?? this.pointsEarned,
        purchaseType:
            purchaseType.present ? purchaseType.value : this.purchaseType,
        fraudFlag: fraudFlag ?? this.fraudFlag,
        createdAt: createdAt ?? this.createdAt,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
        needsSync: needsSync ?? this.needsSync,
      );
  LocalReferralModel copyWithCompanion(LocalReferralModelsCompanion data) {
    return LocalReferralModel(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      referralId:
          data.referralId.present ? data.referralId.value : this.referralId,
      inviterId: data.inviterId.present ? data.inviterId.value : this.inviterId,
      inviteeId: data.inviteeId.present ? data.inviteeId.value : this.inviteeId,
      inviteeName:
          data.inviteeName.present ? data.inviteeName.value : this.inviteeName,
      referralCode: data.referralCode.present
          ? data.referralCode.value
          : this.referralCode,
      method: data.method.present ? data.method.value : this.method,
      rewardEarned: data.rewardEarned.present
          ? data.rewardEarned.value
          : this.rewardEarned,
      pointsEarned: data.pointsEarned.present
          ? data.pointsEarned.value
          : this.pointsEarned,
      purchaseType: data.purchaseType.present
          ? data.purchaseType.value
          : this.purchaseType,
      fraudFlag: data.fraudFlag.present ? data.fraudFlag.value : this.fraudFlag,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      needsSync: data.needsSync.present ? data.needsSync.value : this.needsSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReferralModel(')
          ..write('isarId: $isarId, ')
          ..write('referralId: $referralId, ')
          ..write('inviterId: $inviterId, ')
          ..write('inviteeId: $inviteeId, ')
          ..write('inviteeName: $inviteeName, ')
          ..write('referralCode: $referralCode, ')
          ..write('method: $method, ')
          ..write('rewardEarned: $rewardEarned, ')
          ..write('pointsEarned: $pointsEarned, ')
          ..write('purchaseType: $purchaseType, ')
          ..write('fraudFlag: $fraudFlag, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('needsSync: $needsSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      referralId,
      inviterId,
      inviteeId,
      inviteeName,
      referralCode,
      method,
      rewardEarned,
      pointsEarned,
      purchaseType,
      fraudFlag,
      createdAt,
      lastSyncedAt,
      needsSync);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReferralModel &&
          other.isarId == this.isarId &&
          other.referralId == this.referralId &&
          other.inviterId == this.inviterId &&
          other.inviteeId == this.inviteeId &&
          other.inviteeName == this.inviteeName &&
          other.referralCode == this.referralCode &&
          other.method == this.method &&
          other.rewardEarned == this.rewardEarned &&
          other.pointsEarned == this.pointsEarned &&
          other.purchaseType == this.purchaseType &&
          other.fraudFlag == this.fraudFlag &&
          other.createdAt == this.createdAt &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.needsSync == this.needsSync);
}

class LocalReferralModelsCompanion extends UpdateCompanion<LocalReferralModel> {
  final Value<int> isarId;
  final Value<String> referralId;
  final Value<String> inviterId;
  final Value<String> inviteeId;
  final Value<String> inviteeName;
  final Value<String> referralCode;
  final Value<String> method;
  final Value<double> rewardEarned;
  final Value<double> pointsEarned;
  final Value<String?> purchaseType;
  final Value<bool> fraudFlag;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastSyncedAt;
  final Value<bool> needsSync;
  const LocalReferralModelsCompanion({
    this.isarId = const Value.absent(),
    this.referralId = const Value.absent(),
    this.inviterId = const Value.absent(),
    this.inviteeId = const Value.absent(),
    this.inviteeName = const Value.absent(),
    this.referralCode = const Value.absent(),
    this.method = const Value.absent(),
    this.rewardEarned = const Value.absent(),
    this.pointsEarned = const Value.absent(),
    this.purchaseType = const Value.absent(),
    this.fraudFlag = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.needsSync = const Value.absent(),
  });
  LocalReferralModelsCompanion.insert({
    this.isarId = const Value.absent(),
    required String referralId,
    required String inviterId,
    required String inviteeId,
    required String inviteeName,
    required String referralCode,
    required String method,
    required double rewardEarned,
    required double pointsEarned,
    this.purchaseType = const Value.absent(),
    this.fraudFlag = const Value.absent(),
    required DateTime createdAt,
    this.lastSyncedAt = const Value.absent(),
    this.needsSync = const Value.absent(),
  })  : referralId = Value(referralId),
        inviterId = Value(inviterId),
        inviteeId = Value(inviteeId),
        inviteeName = Value(inviteeName),
        referralCode = Value(referralCode),
        method = Value(method),
        rewardEarned = Value(rewardEarned),
        pointsEarned = Value(pointsEarned),
        createdAt = Value(createdAt);
  static Insertable<LocalReferralModel> custom({
    Expression<int>? isarId,
    Expression<String>? referralId,
    Expression<String>? inviterId,
    Expression<String>? inviteeId,
    Expression<String>? inviteeName,
    Expression<String>? referralCode,
    Expression<String>? method,
    Expression<double>? rewardEarned,
    Expression<double>? pointsEarned,
    Expression<String>? purchaseType,
    Expression<bool>? fraudFlag,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastSyncedAt,
    Expression<bool>? needsSync,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (referralId != null) 'referral_id': referralId,
      if (inviterId != null) 'inviter_id': inviterId,
      if (inviteeId != null) 'invitee_id': inviteeId,
      if (inviteeName != null) 'invitee_name': inviteeName,
      if (referralCode != null) 'referral_code': referralCode,
      if (method != null) 'method': method,
      if (rewardEarned != null) 'reward_earned': rewardEarned,
      if (pointsEarned != null) 'points_earned': pointsEarned,
      if (purchaseType != null) 'purchase_type': purchaseType,
      if (fraudFlag != null) 'fraud_flag': fraudFlag,
      if (createdAt != null) 'created_at': createdAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (needsSync != null) 'needs_sync': needsSync,
    });
  }

  LocalReferralModelsCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? referralId,
      Value<String>? inviterId,
      Value<String>? inviteeId,
      Value<String>? inviteeName,
      Value<String>? referralCode,
      Value<String>? method,
      Value<double>? rewardEarned,
      Value<double>? pointsEarned,
      Value<String?>? purchaseType,
      Value<bool>? fraudFlag,
      Value<DateTime>? createdAt,
      Value<DateTime>? lastSyncedAt,
      Value<bool>? needsSync}) {
    return LocalReferralModelsCompanion(
      isarId: isarId ?? this.isarId,
      referralId: referralId ?? this.referralId,
      inviterId: inviterId ?? this.inviterId,
      inviteeId: inviteeId ?? this.inviteeId,
      inviteeName: inviteeName ?? this.inviteeName,
      referralCode: referralCode ?? this.referralCode,
      method: method ?? this.method,
      rewardEarned: rewardEarned ?? this.rewardEarned,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      purchaseType: purchaseType ?? this.purchaseType,
      fraudFlag: fraudFlag ?? this.fraudFlag,
      createdAt: createdAt ?? this.createdAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      needsSync: needsSync ?? this.needsSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (referralId.present) {
      map['referral_id'] = Variable<String>(referralId.value);
    }
    if (inviterId.present) {
      map['inviter_id'] = Variable<String>(inviterId.value);
    }
    if (inviteeId.present) {
      map['invitee_id'] = Variable<String>(inviteeId.value);
    }
    if (inviteeName.present) {
      map['invitee_name'] = Variable<String>(inviteeName.value);
    }
    if (referralCode.present) {
      map['referral_code'] = Variable<String>(referralCode.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (rewardEarned.present) {
      map['reward_earned'] = Variable<double>(rewardEarned.value);
    }
    if (pointsEarned.present) {
      map['points_earned'] = Variable<double>(pointsEarned.value);
    }
    if (purchaseType.present) {
      map['purchase_type'] = Variable<String>(purchaseType.value);
    }
    if (fraudFlag.present) {
      map['fraud_flag'] = Variable<bool>(fraudFlag.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (needsSync.present) {
      map['needs_sync'] = Variable<bool>(needsSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalReferralModelsCompanion(')
          ..write('isarId: $isarId, ')
          ..write('referralId: $referralId, ')
          ..write('inviterId: $inviterId, ')
          ..write('inviteeId: $inviteeId, ')
          ..write('inviteeName: $inviteeName, ')
          ..write('referralCode: $referralCode, ')
          ..write('method: $method, ')
          ..write('rewardEarned: $rewardEarned, ')
          ..write('pointsEarned: $pointsEarned, ')
          ..write('purchaseType: $purchaseType, ')
          ..write('fraudFlag: $fraudFlag, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('needsSync: $needsSync')
          ..write(')'))
        .toString();
  }
}

class $LocalRewardLedgersTable extends LocalRewardLedgers
    with TableInfo<$LocalRewardLedgersTable, LocalRewardLedger> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRewardLedgersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entryIdMeta =
      const VerificationMeta('entryId');
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
      'entry_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<double> points = GeneratedColumn<double>(
      'points', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceIdMeta =
      const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
      'source_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
      'expires_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _needsSyncMeta =
      const VerificationMeta('needsSync');
  @override
  late final GeneratedColumn<bool> needsSync = GeneratedColumn<bool>(
      'needs_sync', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("needs_sync" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        entryId,
        userId,
        points,
        source,
        sourceId,
        status,
        createdAt,
        expiresAt,
        lastSyncedAt,
        needsSync
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_reward_ledgers';
  @override
  VerificationContext validateIntegrity(Insertable<LocalRewardLedger> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('entry_id')) {
      context.handle(_entryIdMeta,
          entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta));
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta,
          points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(_sourceIdMeta,
          sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('needs_sync')) {
      context.handle(_needsSyncMeta,
          needsSync.isAcceptableOrUnknown(data['needs_sync']!, _needsSyncMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalRewardLedger map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRewardLedger(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      entryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      points: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}points'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      sourceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at']),
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at'])!,
      needsSync: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}needs_sync'])!,
    );
  }

  @override
  $LocalRewardLedgersTable createAlias(String alias) {
    return $LocalRewardLedgersTable(attachedDatabase, alias);
  }
}

class LocalRewardLedger extends DataClass
    implements Insertable<LocalRewardLedger> {
  final int isarId;
  final String entryId;
  final String userId;
  final double points;
  final String source;
  final String? sourceId;
  final String status;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final DateTime lastSyncedAt;
  final bool needsSync;
  const LocalRewardLedger(
      {required this.isarId,
      required this.entryId,
      required this.userId,
      required this.points,
      required this.source,
      this.sourceId,
      required this.status,
      required this.createdAt,
      this.expiresAt,
      required this.lastSyncedAt,
      required this.needsSync});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['entry_id'] = Variable<String>(entryId);
    map['user_id'] = Variable<String>(userId);
    map['points'] = Variable<double>(points);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    map['needs_sync'] = Variable<bool>(needsSync);
    return map;
  }

  LocalRewardLedgersCompanion toCompanion(bool nullToAbsent) {
    return LocalRewardLedgersCompanion(
      isarId: Value(isarId),
      entryId: Value(entryId),
      userId: Value(userId),
      points: Value(points),
      source: Value(source),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      status: Value(status),
      createdAt: Value(createdAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      lastSyncedAt: Value(lastSyncedAt),
      needsSync: Value(needsSync),
    );
  }

  factory LocalRewardLedger.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRewardLedger(
      isarId: serializer.fromJson<int>(json['isarId']),
      entryId: serializer.fromJson<String>(json['entryId']),
      userId: serializer.fromJson<String>(json['userId']),
      points: serializer.fromJson<double>(json['points']),
      source: serializer.fromJson<String>(json['source']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
      needsSync: serializer.fromJson<bool>(json['needsSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'entryId': serializer.toJson<String>(entryId),
      'userId': serializer.toJson<String>(userId),
      'points': serializer.toJson<double>(points),
      'source': serializer.toJson<String>(source),
      'sourceId': serializer.toJson<String?>(sourceId),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
      'needsSync': serializer.toJson<bool>(needsSync),
    };
  }

  LocalRewardLedger copyWith(
          {int? isarId,
          String? entryId,
          String? userId,
          double? points,
          String? source,
          Value<String?> sourceId = const Value.absent(),
          String? status,
          DateTime? createdAt,
          Value<DateTime?> expiresAt = const Value.absent(),
          DateTime? lastSyncedAt,
          bool? needsSync}) =>
      LocalRewardLedger(
        isarId: isarId ?? this.isarId,
        entryId: entryId ?? this.entryId,
        userId: userId ?? this.userId,
        points: points ?? this.points,
        source: source ?? this.source,
        sourceId: sourceId.present ? sourceId.value : this.sourceId,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
        needsSync: needsSync ?? this.needsSync,
      );
  LocalRewardLedger copyWithCompanion(LocalRewardLedgersCompanion data) {
    return LocalRewardLedger(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      userId: data.userId.present ? data.userId.value : this.userId,
      points: data.points.present ? data.points.value : this.points,
      source: data.source.present ? data.source.value : this.source,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      needsSync: data.needsSync.present ? data.needsSync.value : this.needsSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRewardLedger(')
          ..write('isarId: $isarId, ')
          ..write('entryId: $entryId, ')
          ..write('userId: $userId, ')
          ..write('points: $points, ')
          ..write('source: $source, ')
          ..write('sourceId: $sourceId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('needsSync: $needsSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(isarId, entryId, userId, points, source,
      sourceId, status, createdAt, expiresAt, lastSyncedAt, needsSync);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRewardLedger &&
          other.isarId == this.isarId &&
          other.entryId == this.entryId &&
          other.userId == this.userId &&
          other.points == this.points &&
          other.source == this.source &&
          other.sourceId == this.sourceId &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.needsSync == this.needsSync);
}

class LocalRewardLedgersCompanion extends UpdateCompanion<LocalRewardLedger> {
  final Value<int> isarId;
  final Value<String> entryId;
  final Value<String> userId;
  final Value<double> points;
  final Value<String> source;
  final Value<String?> sourceId;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime?> expiresAt;
  final Value<DateTime> lastSyncedAt;
  final Value<bool> needsSync;
  const LocalRewardLedgersCompanion({
    this.isarId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.userId = const Value.absent(),
    this.points = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.needsSync = const Value.absent(),
  });
  LocalRewardLedgersCompanion.insert({
    this.isarId = const Value.absent(),
    required String entryId,
    required String userId,
    required double points,
    required String source,
    this.sourceId = const Value.absent(),
    required String status,
    required DateTime createdAt,
    this.expiresAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.needsSync = const Value.absent(),
  })  : entryId = Value(entryId),
        userId = Value(userId),
        points = Value(points),
        source = Value(source),
        status = Value(status),
        createdAt = Value(createdAt);
  static Insertable<LocalRewardLedger> custom({
    Expression<int>? isarId,
    Expression<String>? entryId,
    Expression<String>? userId,
    Expression<double>? points,
    Expression<String>? source,
    Expression<String>? sourceId,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? lastSyncedAt,
    Expression<bool>? needsSync,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (entryId != null) 'entry_id': entryId,
      if (userId != null) 'user_id': userId,
      if (points != null) 'points': points,
      if (source != null) 'source': source,
      if (sourceId != null) 'source_id': sourceId,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (needsSync != null) 'needs_sync': needsSync,
    });
  }

  LocalRewardLedgersCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? entryId,
      Value<String>? userId,
      Value<double>? points,
      Value<String>? source,
      Value<String?>? sourceId,
      Value<String>? status,
      Value<DateTime>? createdAt,
      Value<DateTime?>? expiresAt,
      Value<DateTime>? lastSyncedAt,
      Value<bool>? needsSync}) {
    return LocalRewardLedgersCompanion(
      isarId: isarId ?? this.isarId,
      entryId: entryId ?? this.entryId,
      userId: userId ?? this.userId,
      points: points ?? this.points,
      source: source ?? this.source,
      sourceId: sourceId ?? this.sourceId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      needsSync: needsSync ?? this.needsSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (points.present) {
      map['points'] = Variable<double>(points.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (needsSync.present) {
      map['needs_sync'] = Variable<bool>(needsSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRewardLedgersCompanion(')
          ..write('isarId: $isarId, ')
          ..write('entryId: $entryId, ')
          ..write('userId: $userId, ')
          ..write('points: $points, ')
          ..write('source: $source, ')
          ..write('sourceId: $sourceId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('needsSync: $needsSync')
          ..write(')'))
        .toString();
  }
}

class $LocalReferralSummariesTable extends LocalReferralSummaries
    with TableInfo<$LocalReferralSummariesTable, LocalReferralSummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalReferralSummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _totalReferralsMeta =
      const VerificationMeta('totalReferrals');
  @override
  late final GeneratedColumn<int> totalReferrals = GeneratedColumn<int>(
      'total_referrals', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _successfulReferralsMeta =
      const VerificationMeta('successfulReferrals');
  @override
  late final GeneratedColumn<int> successfulReferrals = GeneratedColumn<int>(
      'successful_referrals', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _totalPointsEarnedMeta =
      const VerificationMeta('totalPointsEarned');
  @override
  late final GeneratedColumn<double> totalPointsEarned =
      GeneratedColumn<double>('total_points_earned', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _availablePointsBalanceMeta =
      const VerificationMeta('availablePointsBalance');
  @override
  late final GeneratedColumn<double> availablePointsBalance =
      GeneratedColumn<double>('available_points_balance', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _needsSyncMeta =
      const VerificationMeta('needsSync');
  @override
  late final GeneratedColumn<bool> needsSync = GeneratedColumn<bool>(
      'needs_sync', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("needs_sync" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        userId,
        totalReferrals,
        successfulReferrals,
        totalPointsEarned,
        availablePointsBalance,
        lastSyncedAt,
        needsSync
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_referral_summaries';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalReferralSummary> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('total_referrals')) {
      context.handle(
          _totalReferralsMeta,
          totalReferrals.isAcceptableOrUnknown(
              data['total_referrals']!, _totalReferralsMeta));
    }
    if (data.containsKey('successful_referrals')) {
      context.handle(
          _successfulReferralsMeta,
          successfulReferrals.isAcceptableOrUnknown(
              data['successful_referrals']!, _successfulReferralsMeta));
    }
    if (data.containsKey('total_points_earned')) {
      context.handle(
          _totalPointsEarnedMeta,
          totalPointsEarned.isAcceptableOrUnknown(
              data['total_points_earned']!, _totalPointsEarnedMeta));
    }
    if (data.containsKey('available_points_balance')) {
      context.handle(
          _availablePointsBalanceMeta,
          availablePointsBalance.isAcceptableOrUnknown(
              data['available_points_balance']!, _availablePointsBalanceMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('needs_sync')) {
      context.handle(_needsSyncMeta,
          needsSync.isAcceptableOrUnknown(data['needs_sync']!, _needsSyncMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalReferralSummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReferralSummary(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      totalReferrals: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_referrals'])!,
      successfulReferrals: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}successful_referrals'])!,
      totalPointsEarned: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}total_points_earned'])!,
      availablePointsBalance: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}available_points_balance'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at'])!,
      needsSync: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}needs_sync'])!,
    );
  }

  @override
  $LocalReferralSummariesTable createAlias(String alias) {
    return $LocalReferralSummariesTable(attachedDatabase, alias);
  }
}

class LocalReferralSummary extends DataClass
    implements Insertable<LocalReferralSummary> {
  final int isarId;
  final String userId;
  final int totalReferrals;
  final int successfulReferrals;
  final double totalPointsEarned;
  final double availablePointsBalance;
  final DateTime lastSyncedAt;
  final bool needsSync;
  const LocalReferralSummary(
      {required this.isarId,
      required this.userId,
      required this.totalReferrals,
      required this.successfulReferrals,
      required this.totalPointsEarned,
      required this.availablePointsBalance,
      required this.lastSyncedAt,
      required this.needsSync});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['user_id'] = Variable<String>(userId);
    map['total_referrals'] = Variable<int>(totalReferrals);
    map['successful_referrals'] = Variable<int>(successfulReferrals);
    map['total_points_earned'] = Variable<double>(totalPointsEarned);
    map['available_points_balance'] = Variable<double>(availablePointsBalance);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    map['needs_sync'] = Variable<bool>(needsSync);
    return map;
  }

  LocalReferralSummariesCompanion toCompanion(bool nullToAbsent) {
    return LocalReferralSummariesCompanion(
      isarId: Value(isarId),
      userId: Value(userId),
      totalReferrals: Value(totalReferrals),
      successfulReferrals: Value(successfulReferrals),
      totalPointsEarned: Value(totalPointsEarned),
      availablePointsBalance: Value(availablePointsBalance),
      lastSyncedAt: Value(lastSyncedAt),
      needsSync: Value(needsSync),
    );
  }

  factory LocalReferralSummary.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReferralSummary(
      isarId: serializer.fromJson<int>(json['isarId']),
      userId: serializer.fromJson<String>(json['userId']),
      totalReferrals: serializer.fromJson<int>(json['totalReferrals']),
      successfulReferrals:
          serializer.fromJson<int>(json['successfulReferrals']),
      totalPointsEarned: serializer.fromJson<double>(json['totalPointsEarned']),
      availablePointsBalance:
          serializer.fromJson<double>(json['availablePointsBalance']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
      needsSync: serializer.fromJson<bool>(json['needsSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'userId': serializer.toJson<String>(userId),
      'totalReferrals': serializer.toJson<int>(totalReferrals),
      'successfulReferrals': serializer.toJson<int>(successfulReferrals),
      'totalPointsEarned': serializer.toJson<double>(totalPointsEarned),
      'availablePointsBalance':
          serializer.toJson<double>(availablePointsBalance),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
      'needsSync': serializer.toJson<bool>(needsSync),
    };
  }

  LocalReferralSummary copyWith(
          {int? isarId,
          String? userId,
          int? totalReferrals,
          int? successfulReferrals,
          double? totalPointsEarned,
          double? availablePointsBalance,
          DateTime? lastSyncedAt,
          bool? needsSync}) =>
      LocalReferralSummary(
        isarId: isarId ?? this.isarId,
        userId: userId ?? this.userId,
        totalReferrals: totalReferrals ?? this.totalReferrals,
        successfulReferrals: successfulReferrals ?? this.successfulReferrals,
        totalPointsEarned: totalPointsEarned ?? this.totalPointsEarned,
        availablePointsBalance:
            availablePointsBalance ?? this.availablePointsBalance,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
        needsSync: needsSync ?? this.needsSync,
      );
  LocalReferralSummary copyWithCompanion(LocalReferralSummariesCompanion data) {
    return LocalReferralSummary(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      userId: data.userId.present ? data.userId.value : this.userId,
      totalReferrals: data.totalReferrals.present
          ? data.totalReferrals.value
          : this.totalReferrals,
      successfulReferrals: data.successfulReferrals.present
          ? data.successfulReferrals.value
          : this.successfulReferrals,
      totalPointsEarned: data.totalPointsEarned.present
          ? data.totalPointsEarned.value
          : this.totalPointsEarned,
      availablePointsBalance: data.availablePointsBalance.present
          ? data.availablePointsBalance.value
          : this.availablePointsBalance,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      needsSync: data.needsSync.present ? data.needsSync.value : this.needsSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReferralSummary(')
          ..write('isarId: $isarId, ')
          ..write('userId: $userId, ')
          ..write('totalReferrals: $totalReferrals, ')
          ..write('successfulReferrals: $successfulReferrals, ')
          ..write('totalPointsEarned: $totalPointsEarned, ')
          ..write('availablePointsBalance: $availablePointsBalance, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('needsSync: $needsSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      userId,
      totalReferrals,
      successfulReferrals,
      totalPointsEarned,
      availablePointsBalance,
      lastSyncedAt,
      needsSync);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReferralSummary &&
          other.isarId == this.isarId &&
          other.userId == this.userId &&
          other.totalReferrals == this.totalReferrals &&
          other.successfulReferrals == this.successfulReferrals &&
          other.totalPointsEarned == this.totalPointsEarned &&
          other.availablePointsBalance == this.availablePointsBalance &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.needsSync == this.needsSync);
}

class LocalReferralSummariesCompanion
    extends UpdateCompanion<LocalReferralSummary> {
  final Value<int> isarId;
  final Value<String> userId;
  final Value<int> totalReferrals;
  final Value<int> successfulReferrals;
  final Value<double> totalPointsEarned;
  final Value<double> availablePointsBalance;
  final Value<DateTime> lastSyncedAt;
  final Value<bool> needsSync;
  const LocalReferralSummariesCompanion({
    this.isarId = const Value.absent(),
    this.userId = const Value.absent(),
    this.totalReferrals = const Value.absent(),
    this.successfulReferrals = const Value.absent(),
    this.totalPointsEarned = const Value.absent(),
    this.availablePointsBalance = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.needsSync = const Value.absent(),
  });
  LocalReferralSummariesCompanion.insert({
    this.isarId = const Value.absent(),
    required String userId,
    this.totalReferrals = const Value.absent(),
    this.successfulReferrals = const Value.absent(),
    this.totalPointsEarned = const Value.absent(),
    this.availablePointsBalance = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.needsSync = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<LocalReferralSummary> custom({
    Expression<int>? isarId,
    Expression<String>? userId,
    Expression<int>? totalReferrals,
    Expression<int>? successfulReferrals,
    Expression<double>? totalPointsEarned,
    Expression<double>? availablePointsBalance,
    Expression<DateTime>? lastSyncedAt,
    Expression<bool>? needsSync,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (userId != null) 'user_id': userId,
      if (totalReferrals != null) 'total_referrals': totalReferrals,
      if (successfulReferrals != null)
        'successful_referrals': successfulReferrals,
      if (totalPointsEarned != null) 'total_points_earned': totalPointsEarned,
      if (availablePointsBalance != null)
        'available_points_balance': availablePointsBalance,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (needsSync != null) 'needs_sync': needsSync,
    });
  }

  LocalReferralSummariesCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? userId,
      Value<int>? totalReferrals,
      Value<int>? successfulReferrals,
      Value<double>? totalPointsEarned,
      Value<double>? availablePointsBalance,
      Value<DateTime>? lastSyncedAt,
      Value<bool>? needsSync}) {
    return LocalReferralSummariesCompanion(
      isarId: isarId ?? this.isarId,
      userId: userId ?? this.userId,
      totalReferrals: totalReferrals ?? this.totalReferrals,
      successfulReferrals: successfulReferrals ?? this.successfulReferrals,
      totalPointsEarned: totalPointsEarned ?? this.totalPointsEarned,
      availablePointsBalance:
          availablePointsBalance ?? this.availablePointsBalance,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      needsSync: needsSync ?? this.needsSync,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (totalReferrals.present) {
      map['total_referrals'] = Variable<int>(totalReferrals.value);
    }
    if (successfulReferrals.present) {
      map['successful_referrals'] = Variable<int>(successfulReferrals.value);
    }
    if (totalPointsEarned.present) {
      map['total_points_earned'] = Variable<double>(totalPointsEarned.value);
    }
    if (availablePointsBalance.present) {
      map['available_points_balance'] =
          Variable<double>(availablePointsBalance.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (needsSync.present) {
      map['needs_sync'] = Variable<bool>(needsSync.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalReferralSummariesCompanion(')
          ..write('isarId: $isarId, ')
          ..write('userId: $userId, ')
          ..write('totalReferrals: $totalReferrals, ')
          ..write('successfulReferrals: $successfulReferrals, ')
          ..write('totalPointsEarned: $totalPointsEarned, ')
          ..write('availablePointsBalance: $availablePointsBalance, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('needsSync: $needsSync')
          ..write(')'))
        .toString();
  }
}

class $LocalMessagesTable extends LocalMessages
    with TableInfo<$LocalMessagesTable, LocalMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _messageIdMeta =
      const VerificationMeta('messageId');
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
      'message_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _chatRoomIdMeta =
      const VerificationMeta('chatRoomId');
  @override
  late final GeneratedColumn<String> chatRoomId = GeneratedColumn<String>(
      'chat_room_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _messageMeta =
      const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
      'message', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _senderIdMeta =
      const VerificationMeta('senderId');
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
      'sender_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _receiverIdMeta =
      const VerificationMeta('receiverId');
  @override
  late final GeneratedColumn<String> receiverId = GeneratedColumn<String>(
      'receiver_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deletedByJsonMeta =
      const VerificationMeta('deletedByJson');
  @override
  late final GeneratedColumn<String> deletedByJson = GeneratedColumn<String>(
      'deleted_by_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isPinnedMeta =
      const VerificationMeta('isPinned');
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
      'is_pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_pinned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isStarredMeta =
      const VerificationMeta('isStarred');
  @override
  late final GeneratedColumn<bool> isStarred = GeneratedColumn<bool>(
      'is_starred', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_starred" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletionTimestampMeta =
      const VerificationMeta('deletionTimestamp');
  @override
  late final GeneratedColumn<int> deletionTimestamp = GeneratedColumn<int>(
      'deletion_timestamp', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _repliedMessageTextMeta =
      const VerificationMeta('repliedMessageText');
  @override
  late final GeneratedColumn<String> repliedMessageText =
      GeneratedColumn<String>('replied_message_text', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _repliedToMessageIdMeta =
      const VerificationMeta('repliedToMessageId');
  @override
  late final GeneratedColumn<String> repliedToMessageId =
      GeneratedColumn<String>('replied_to_message_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _repliedToSenderIdMeta =
      const VerificationMeta('repliedToSenderId');
  @override
  late final GeneratedColumn<String> repliedToSenderId =
      GeneratedColumn<String>('replied_to_sender_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _repliedToMessageTypeMeta =
      const VerificationMeta('repliedToMessageType');
  @override
  late final GeneratedColumn<String> repliedToMessageType =
      GeneratedColumn<String>('replied_to_message_type', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isReplyMeta =
      const VerificationMeta('isReply');
  @override
  late final GeneratedColumn<bool> isReply = GeneratedColumn<bool>(
      'is_reply', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_reply" IN (0, 1))'));
  static const VerificationMeta _mediaJsonMeta =
      const VerificationMeta('mediaJson');
  @override
  late final GeneratedColumn<String> mediaJson = GeneratedColumn<String>(
      'media_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _giftPointsMeta =
      const VerificationMeta('giftPoints');
  @override
  late final GeneratedColumn<int> giftPoints = GeneratedColumn<int>(
      'gift_points', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sharedChatSettingsJsonMeta =
      const VerificationMeta('sharedChatSettingsJson');
  @override
  late final GeneratedColumn<String> sharedChatSettingsJson =
      GeneratedColumn<String>('shared_chat_settings_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sharedSettingsVersionMeta =
      const VerificationMeta('sharedSettingsVersion');
  @override
  late final GeneratedColumn<int> sharedSettingsVersion = GeneratedColumn<int>(
      'shared_settings_version', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _reactionMeta =
      const VerificationMeta('reaction');
  @override
  late final GeneratedColumn<String> reaction = GeneratedColumn<String>(
      'reaction', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        messageId,
        chatRoomId,
        message,
        type,
        senderId,
        receiverId,
        status,
        deletedByJson,
        timestamp,
        updatedAt,
        isPinned,
        isStarred,
        deletionTimestamp,
        isSynced,
        version,
        repliedMessageText,
        repliedToMessageId,
        repliedToSenderId,
        repliedToMessageType,
        isReply,
        mediaJson,
        giftPoints,
        sharedChatSettingsJson,
        sharedSettingsVersion,
        reaction
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_messages';
  @override
  VerificationContext validateIntegrity(Insertable<LocalMessage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('message_id')) {
      context.handle(_messageIdMeta,
          messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta));
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('chat_room_id')) {
      context.handle(
          _chatRoomIdMeta,
          chatRoomId.isAcceptableOrUnknown(
              data['chat_room_id']!, _chatRoomIdMeta));
    } else if (isInserting) {
      context.missing(_chatRoomIdMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta,
          message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(_senderIdMeta,
          senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta));
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('receiver_id')) {
      context.handle(
          _receiverIdMeta,
          receiverId.isAcceptableOrUnknown(
              data['receiver_id']!, _receiverIdMeta));
    } else if (isInserting) {
      context.missing(_receiverIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('deleted_by_json')) {
      context.handle(
          _deletedByJsonMeta,
          deletedByJson.isAcceptableOrUnknown(
              data['deleted_by_json']!, _deletedByJsonMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_pinned')) {
      context.handle(_isPinnedMeta,
          isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta));
    }
    if (data.containsKey('is_starred')) {
      context.handle(_isStarredMeta,
          isStarred.isAcceptableOrUnknown(data['is_starred']!, _isStarredMeta));
    }
    if (data.containsKey('deletion_timestamp')) {
      context.handle(
          _deletionTimestampMeta,
          deletionTimestamp.isAcceptableOrUnknown(
              data['deletion_timestamp']!, _deletionTimestampMeta));
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('replied_message_text')) {
      context.handle(
          _repliedMessageTextMeta,
          repliedMessageText.isAcceptableOrUnknown(
              data['replied_message_text']!, _repliedMessageTextMeta));
    }
    if (data.containsKey('replied_to_message_id')) {
      context.handle(
          _repliedToMessageIdMeta,
          repliedToMessageId.isAcceptableOrUnknown(
              data['replied_to_message_id']!, _repliedToMessageIdMeta));
    }
    if (data.containsKey('replied_to_sender_id')) {
      context.handle(
          _repliedToSenderIdMeta,
          repliedToSenderId.isAcceptableOrUnknown(
              data['replied_to_sender_id']!, _repliedToSenderIdMeta));
    }
    if (data.containsKey('replied_to_message_type')) {
      context.handle(
          _repliedToMessageTypeMeta,
          repliedToMessageType.isAcceptableOrUnknown(
              data['replied_to_message_type']!, _repliedToMessageTypeMeta));
    }
    if (data.containsKey('is_reply')) {
      context.handle(_isReplyMeta,
          isReply.isAcceptableOrUnknown(data['is_reply']!, _isReplyMeta));
    }
    if (data.containsKey('media_json')) {
      context.handle(_mediaJsonMeta,
          mediaJson.isAcceptableOrUnknown(data['media_json']!, _mediaJsonMeta));
    }
    if (data.containsKey('gift_points')) {
      context.handle(
          _giftPointsMeta,
          giftPoints.isAcceptableOrUnknown(
              data['gift_points']!, _giftPointsMeta));
    }
    if (data.containsKey('shared_chat_settings_json')) {
      context.handle(
          _sharedChatSettingsJsonMeta,
          sharedChatSettingsJson.isAcceptableOrUnknown(
              data['shared_chat_settings_json']!, _sharedChatSettingsJsonMeta));
    }
    if (data.containsKey('shared_settings_version')) {
      context.handle(
          _sharedSettingsVersionMeta,
          sharedSettingsVersion.isAcceptableOrUnknown(
              data['shared_settings_version']!, _sharedSettingsVersionMeta));
    }
    if (data.containsKey('reaction')) {
      context.handle(_reactionMeta,
          reaction.isAcceptableOrUnknown(data['reaction']!, _reactionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMessage(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      messageId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message_id'])!,
      chatRoomId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chat_room_id'])!,
      message: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      senderId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender_id'])!,
      receiverId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}receiver_id'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      deletedByJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}deleted_by_json'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      isPinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_pinned'])!,
      isStarred: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_starred'])!,
      deletionTimestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deletion_timestamp']),
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      repliedMessageText: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}replied_message_text']),
      repliedToMessageId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}replied_to_message_id']),
      repliedToSenderId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}replied_to_sender_id']),
      repliedToMessageType: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}replied_to_message_type']),
      isReply: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_reply']),
      mediaJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}media_json']),
      giftPoints: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}gift_points']),
      sharedChatSettingsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}shared_chat_settings_json']),
      sharedSettingsVersion: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}shared_settings_version']),
      reaction: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reaction']),
    );
  }

  @override
  $LocalMessagesTable createAlias(String alias) {
    return $LocalMessagesTable(attachedDatabase, alias);
  }
}

class LocalMessage extends DataClass implements Insertable<LocalMessage> {
  final int isarId;
  final String messageId;
  final String chatRoomId;
  final String message;
  final String type;
  final String senderId;
  final String receiverId;
  final String status;
  final String deletedByJson;
  final DateTime timestamp;
  final DateTime updatedAt;
  final bool isPinned;
  final bool isStarred;
  final int? deletionTimestamp;
  final bool isSynced;
  final int version;
  final String? repliedMessageText;
  final String? repliedToMessageId;
  final String? repliedToSenderId;
  final String? repliedToMessageType;
  final bool? isReply;
  final String? mediaJson;
  final int? giftPoints;
  final String? sharedChatSettingsJson;
  final int? sharedSettingsVersion;
  final String? reaction;
  const LocalMessage(
      {required this.isarId,
      required this.messageId,
      required this.chatRoomId,
      required this.message,
      required this.type,
      required this.senderId,
      required this.receiverId,
      required this.status,
      required this.deletedByJson,
      required this.timestamp,
      required this.updatedAt,
      required this.isPinned,
      required this.isStarred,
      this.deletionTimestamp,
      required this.isSynced,
      required this.version,
      this.repliedMessageText,
      this.repliedToMessageId,
      this.repliedToSenderId,
      this.repliedToMessageType,
      this.isReply,
      this.mediaJson,
      this.giftPoints,
      this.sharedChatSettingsJson,
      this.sharedSettingsVersion,
      this.reaction});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['message_id'] = Variable<String>(messageId);
    map['chat_room_id'] = Variable<String>(chatRoomId);
    map['message'] = Variable<String>(message);
    map['type'] = Variable<String>(type);
    map['sender_id'] = Variable<String>(senderId);
    map['receiver_id'] = Variable<String>(receiverId);
    map['status'] = Variable<String>(status);
    map['deleted_by_json'] = Variable<String>(deletedByJson);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_starred'] = Variable<bool>(isStarred);
    if (!nullToAbsent || deletionTimestamp != null) {
      map['deletion_timestamp'] = Variable<int>(deletionTimestamp);
    }
    map['is_synced'] = Variable<bool>(isSynced);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || repliedMessageText != null) {
      map['replied_message_text'] = Variable<String>(repliedMessageText);
    }
    if (!nullToAbsent || repliedToMessageId != null) {
      map['replied_to_message_id'] = Variable<String>(repliedToMessageId);
    }
    if (!nullToAbsent || repliedToSenderId != null) {
      map['replied_to_sender_id'] = Variable<String>(repliedToSenderId);
    }
    if (!nullToAbsent || repliedToMessageType != null) {
      map['replied_to_message_type'] = Variable<String>(repliedToMessageType);
    }
    if (!nullToAbsent || isReply != null) {
      map['is_reply'] = Variable<bool>(isReply);
    }
    if (!nullToAbsent || mediaJson != null) {
      map['media_json'] = Variable<String>(mediaJson);
    }
    if (!nullToAbsent || giftPoints != null) {
      map['gift_points'] = Variable<int>(giftPoints);
    }
    if (!nullToAbsent || sharedChatSettingsJson != null) {
      map['shared_chat_settings_json'] =
          Variable<String>(sharedChatSettingsJson);
    }
    if (!nullToAbsent || sharedSettingsVersion != null) {
      map['shared_settings_version'] = Variable<int>(sharedSettingsVersion);
    }
    if (!nullToAbsent || reaction != null) {
      map['reaction'] = Variable<String>(reaction);
    }
    return map;
  }

  LocalMessagesCompanion toCompanion(bool nullToAbsent) {
    return LocalMessagesCompanion(
      isarId: Value(isarId),
      messageId: Value(messageId),
      chatRoomId: Value(chatRoomId),
      message: Value(message),
      type: Value(type),
      senderId: Value(senderId),
      receiverId: Value(receiverId),
      status: Value(status),
      deletedByJson: Value(deletedByJson),
      timestamp: Value(timestamp),
      updatedAt: Value(updatedAt),
      isPinned: Value(isPinned),
      isStarred: Value(isStarred),
      deletionTimestamp: deletionTimestamp == null && nullToAbsent
          ? const Value.absent()
          : Value(deletionTimestamp),
      isSynced: Value(isSynced),
      version: Value(version),
      repliedMessageText: repliedMessageText == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedMessageText),
      repliedToMessageId: repliedToMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedToMessageId),
      repliedToSenderId: repliedToSenderId == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedToSenderId),
      repliedToMessageType: repliedToMessageType == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedToMessageType),
      isReply: isReply == null && nullToAbsent
          ? const Value.absent()
          : Value(isReply),
      mediaJson: mediaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaJson),
      giftPoints: giftPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(giftPoints),
      sharedChatSettingsJson: sharedChatSettingsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedChatSettingsJson),
      sharedSettingsVersion: sharedSettingsVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedSettingsVersion),
      reaction: reaction == null && nullToAbsent
          ? const Value.absent()
          : Value(reaction),
    );
  }

  factory LocalMessage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMessage(
      isarId: serializer.fromJson<int>(json['isarId']),
      messageId: serializer.fromJson<String>(json['messageId']),
      chatRoomId: serializer.fromJson<String>(json['chatRoomId']),
      message: serializer.fromJson<String>(json['message']),
      type: serializer.fromJson<String>(json['type']),
      senderId: serializer.fromJson<String>(json['senderId']),
      receiverId: serializer.fromJson<String>(json['receiverId']),
      status: serializer.fromJson<String>(json['status']),
      deletedByJson: serializer.fromJson<String>(json['deletedByJson']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isStarred: serializer.fromJson<bool>(json['isStarred']),
      deletionTimestamp: serializer.fromJson<int?>(json['deletionTimestamp']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      version: serializer.fromJson<int>(json['version']),
      repliedMessageText:
          serializer.fromJson<String?>(json['repliedMessageText']),
      repliedToMessageId:
          serializer.fromJson<String?>(json['repliedToMessageId']),
      repliedToSenderId:
          serializer.fromJson<String?>(json['repliedToSenderId']),
      repliedToMessageType:
          serializer.fromJson<String?>(json['repliedToMessageType']),
      isReply: serializer.fromJson<bool?>(json['isReply']),
      mediaJson: serializer.fromJson<String?>(json['mediaJson']),
      giftPoints: serializer.fromJson<int?>(json['giftPoints']),
      sharedChatSettingsJson:
          serializer.fromJson<String?>(json['sharedChatSettingsJson']),
      sharedSettingsVersion:
          serializer.fromJson<int?>(json['sharedSettingsVersion']),
      reaction: serializer.fromJson<String?>(json['reaction']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'messageId': serializer.toJson<String>(messageId),
      'chatRoomId': serializer.toJson<String>(chatRoomId),
      'message': serializer.toJson<String>(message),
      'type': serializer.toJson<String>(type),
      'senderId': serializer.toJson<String>(senderId),
      'receiverId': serializer.toJson<String>(receiverId),
      'status': serializer.toJson<String>(status),
      'deletedByJson': serializer.toJson<String>(deletedByJson),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isStarred': serializer.toJson<bool>(isStarred),
      'deletionTimestamp': serializer.toJson<int?>(deletionTimestamp),
      'isSynced': serializer.toJson<bool>(isSynced),
      'version': serializer.toJson<int>(version),
      'repliedMessageText': serializer.toJson<String?>(repliedMessageText),
      'repliedToMessageId': serializer.toJson<String?>(repliedToMessageId),
      'repliedToSenderId': serializer.toJson<String?>(repliedToSenderId),
      'repliedToMessageType': serializer.toJson<String?>(repliedToMessageType),
      'isReply': serializer.toJson<bool?>(isReply),
      'mediaJson': serializer.toJson<String?>(mediaJson),
      'giftPoints': serializer.toJson<int?>(giftPoints),
      'sharedChatSettingsJson':
          serializer.toJson<String?>(sharedChatSettingsJson),
      'sharedSettingsVersion': serializer.toJson<int?>(sharedSettingsVersion),
      'reaction': serializer.toJson<String?>(reaction),
    };
  }

  LocalMessage copyWith(
          {int? isarId,
          String? messageId,
          String? chatRoomId,
          String? message,
          String? type,
          String? senderId,
          String? receiverId,
          String? status,
          String? deletedByJson,
          DateTime? timestamp,
          DateTime? updatedAt,
          bool? isPinned,
          bool? isStarred,
          Value<int?> deletionTimestamp = const Value.absent(),
          bool? isSynced,
          int? version,
          Value<String?> repliedMessageText = const Value.absent(),
          Value<String?> repliedToMessageId = const Value.absent(),
          Value<String?> repliedToSenderId = const Value.absent(),
          Value<String?> repliedToMessageType = const Value.absent(),
          Value<bool?> isReply = const Value.absent(),
          Value<String?> mediaJson = const Value.absent(),
          Value<int?> giftPoints = const Value.absent(),
          Value<String?> sharedChatSettingsJson = const Value.absent(),
          Value<int?> sharedSettingsVersion = const Value.absent(),
          Value<String?> reaction = const Value.absent()}) =>
      LocalMessage(
        isarId: isarId ?? this.isarId,
        messageId: messageId ?? this.messageId,
        chatRoomId: chatRoomId ?? this.chatRoomId,
        message: message ?? this.message,
        type: type ?? this.type,
        senderId: senderId ?? this.senderId,
        receiverId: receiverId ?? this.receiverId,
        status: status ?? this.status,
        deletedByJson: deletedByJson ?? this.deletedByJson,
        timestamp: timestamp ?? this.timestamp,
        updatedAt: updatedAt ?? this.updatedAt,
        isPinned: isPinned ?? this.isPinned,
        isStarred: isStarred ?? this.isStarred,
        deletionTimestamp: deletionTimestamp.present
            ? deletionTimestamp.value
            : this.deletionTimestamp,
        isSynced: isSynced ?? this.isSynced,
        version: version ?? this.version,
        repliedMessageText: repliedMessageText.present
            ? repliedMessageText.value
            : this.repliedMessageText,
        repliedToMessageId: repliedToMessageId.present
            ? repliedToMessageId.value
            : this.repliedToMessageId,
        repliedToSenderId: repliedToSenderId.present
            ? repliedToSenderId.value
            : this.repliedToSenderId,
        repliedToMessageType: repliedToMessageType.present
            ? repliedToMessageType.value
            : this.repliedToMessageType,
        isReply: isReply.present ? isReply.value : this.isReply,
        mediaJson: mediaJson.present ? mediaJson.value : this.mediaJson,
        giftPoints: giftPoints.present ? giftPoints.value : this.giftPoints,
        sharedChatSettingsJson: sharedChatSettingsJson.present
            ? sharedChatSettingsJson.value
            : this.sharedChatSettingsJson,
        sharedSettingsVersion: sharedSettingsVersion.present
            ? sharedSettingsVersion.value
            : this.sharedSettingsVersion,
        reaction: reaction.present ? reaction.value : this.reaction,
      );
  LocalMessage copyWithCompanion(LocalMessagesCompanion data) {
    return LocalMessage(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      chatRoomId:
          data.chatRoomId.present ? data.chatRoomId.value : this.chatRoomId,
      message: data.message.present ? data.message.value : this.message,
      type: data.type.present ? data.type.value : this.type,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      receiverId:
          data.receiverId.present ? data.receiverId.value : this.receiverId,
      status: data.status.present ? data.status.value : this.status,
      deletedByJson: data.deletedByJson.present
          ? data.deletedByJson.value
          : this.deletedByJson,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isStarred: data.isStarred.present ? data.isStarred.value : this.isStarred,
      deletionTimestamp: data.deletionTimestamp.present
          ? data.deletionTimestamp.value
          : this.deletionTimestamp,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      version: data.version.present ? data.version.value : this.version,
      repliedMessageText: data.repliedMessageText.present
          ? data.repliedMessageText.value
          : this.repliedMessageText,
      repliedToMessageId: data.repliedToMessageId.present
          ? data.repliedToMessageId.value
          : this.repliedToMessageId,
      repliedToSenderId: data.repliedToSenderId.present
          ? data.repliedToSenderId.value
          : this.repliedToSenderId,
      repliedToMessageType: data.repliedToMessageType.present
          ? data.repliedToMessageType.value
          : this.repliedToMessageType,
      isReply: data.isReply.present ? data.isReply.value : this.isReply,
      mediaJson: data.mediaJson.present ? data.mediaJson.value : this.mediaJson,
      giftPoints:
          data.giftPoints.present ? data.giftPoints.value : this.giftPoints,
      sharedChatSettingsJson: data.sharedChatSettingsJson.present
          ? data.sharedChatSettingsJson.value
          : this.sharedChatSettingsJson,
      sharedSettingsVersion: data.sharedSettingsVersion.present
          ? data.sharedSettingsVersion.value
          : this.sharedSettingsVersion,
      reaction: data.reaction.present ? data.reaction.value : this.reaction,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessage(')
          ..write('isarId: $isarId, ')
          ..write('messageId: $messageId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('message: $message, ')
          ..write('type: $type, ')
          ..write('senderId: $senderId, ')
          ..write('receiverId: $receiverId, ')
          ..write('status: $status, ')
          ..write('deletedByJson: $deletedByJson, ')
          ..write('timestamp: $timestamp, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isPinned: $isPinned, ')
          ..write('isStarred: $isStarred, ')
          ..write('deletionTimestamp: $deletionTimestamp, ')
          ..write('isSynced: $isSynced, ')
          ..write('version: $version, ')
          ..write('repliedMessageText: $repliedMessageText, ')
          ..write('repliedToMessageId: $repliedToMessageId, ')
          ..write('repliedToSenderId: $repliedToSenderId, ')
          ..write('repliedToMessageType: $repliedToMessageType, ')
          ..write('isReply: $isReply, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('giftPoints: $giftPoints, ')
          ..write('sharedChatSettingsJson: $sharedChatSettingsJson, ')
          ..write('sharedSettingsVersion: $sharedSettingsVersion, ')
          ..write('reaction: $reaction')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        isarId,
        messageId,
        chatRoomId,
        message,
        type,
        senderId,
        receiverId,
        status,
        deletedByJson,
        timestamp,
        updatedAt,
        isPinned,
        isStarred,
        deletionTimestamp,
        isSynced,
        version,
        repliedMessageText,
        repliedToMessageId,
        repliedToSenderId,
        repliedToMessageType,
        isReply,
        mediaJson,
        giftPoints,
        sharedChatSettingsJson,
        sharedSettingsVersion,
        reaction
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMessage &&
          other.isarId == this.isarId &&
          other.messageId == this.messageId &&
          other.chatRoomId == this.chatRoomId &&
          other.message == this.message &&
          other.type == this.type &&
          other.senderId == this.senderId &&
          other.receiverId == this.receiverId &&
          other.status == this.status &&
          other.deletedByJson == this.deletedByJson &&
          other.timestamp == this.timestamp &&
          other.updatedAt == this.updatedAt &&
          other.isPinned == this.isPinned &&
          other.isStarred == this.isStarred &&
          other.deletionTimestamp == this.deletionTimestamp &&
          other.isSynced == this.isSynced &&
          other.version == this.version &&
          other.repliedMessageText == this.repliedMessageText &&
          other.repliedToMessageId == this.repliedToMessageId &&
          other.repliedToSenderId == this.repliedToSenderId &&
          other.repliedToMessageType == this.repliedToMessageType &&
          other.isReply == this.isReply &&
          other.mediaJson == this.mediaJson &&
          other.giftPoints == this.giftPoints &&
          other.sharedChatSettingsJson == this.sharedChatSettingsJson &&
          other.sharedSettingsVersion == this.sharedSettingsVersion &&
          other.reaction == this.reaction);
}

class LocalMessagesCompanion extends UpdateCompanion<LocalMessage> {
  final Value<int> isarId;
  final Value<String> messageId;
  final Value<String> chatRoomId;
  final Value<String> message;
  final Value<String> type;
  final Value<String> senderId;
  final Value<String> receiverId;
  final Value<String> status;
  final Value<String> deletedByJson;
  final Value<DateTime> timestamp;
  final Value<DateTime> updatedAt;
  final Value<bool> isPinned;
  final Value<bool> isStarred;
  final Value<int?> deletionTimestamp;
  final Value<bool> isSynced;
  final Value<int> version;
  final Value<String?> repliedMessageText;
  final Value<String?> repliedToMessageId;
  final Value<String?> repliedToSenderId;
  final Value<String?> repliedToMessageType;
  final Value<bool?> isReply;
  final Value<String?> mediaJson;
  final Value<int?> giftPoints;
  final Value<String?> sharedChatSettingsJson;
  final Value<int?> sharedSettingsVersion;
  final Value<String?> reaction;
  const LocalMessagesCompanion({
    this.isarId = const Value.absent(),
    this.messageId = const Value.absent(),
    this.chatRoomId = const Value.absent(),
    this.message = const Value.absent(),
    this.type = const Value.absent(),
    this.senderId = const Value.absent(),
    this.receiverId = const Value.absent(),
    this.status = const Value.absent(),
    this.deletedByJson = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isStarred = const Value.absent(),
    this.deletionTimestamp = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.version = const Value.absent(),
    this.repliedMessageText = const Value.absent(),
    this.repliedToMessageId = const Value.absent(),
    this.repliedToSenderId = const Value.absent(),
    this.repliedToMessageType = const Value.absent(),
    this.isReply = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.giftPoints = const Value.absent(),
    this.sharedChatSettingsJson = const Value.absent(),
    this.sharedSettingsVersion = const Value.absent(),
    this.reaction = const Value.absent(),
  });
  LocalMessagesCompanion.insert({
    this.isarId = const Value.absent(),
    required String messageId,
    required String chatRoomId,
    required String message,
    required String type,
    required String senderId,
    required String receiverId,
    required String status,
    this.deletedByJson = const Value.absent(),
    required DateTime timestamp,
    required DateTime updatedAt,
    this.isPinned = const Value.absent(),
    this.isStarred = const Value.absent(),
    this.deletionTimestamp = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.version = const Value.absent(),
    this.repliedMessageText = const Value.absent(),
    this.repliedToMessageId = const Value.absent(),
    this.repliedToSenderId = const Value.absent(),
    this.repliedToMessageType = const Value.absent(),
    this.isReply = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.giftPoints = const Value.absent(),
    this.sharedChatSettingsJson = const Value.absent(),
    this.sharedSettingsVersion = const Value.absent(),
    this.reaction = const Value.absent(),
  })  : messageId = Value(messageId),
        chatRoomId = Value(chatRoomId),
        message = Value(message),
        type = Value(type),
        senderId = Value(senderId),
        receiverId = Value(receiverId),
        status = Value(status),
        timestamp = Value(timestamp),
        updatedAt = Value(updatedAt);
  static Insertable<LocalMessage> custom({
    Expression<int>? isarId,
    Expression<String>? messageId,
    Expression<String>? chatRoomId,
    Expression<String>? message,
    Expression<String>? type,
    Expression<String>? senderId,
    Expression<String>? receiverId,
    Expression<String>? status,
    Expression<String>? deletedByJson,
    Expression<DateTime>? timestamp,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isPinned,
    Expression<bool>? isStarred,
    Expression<int>? deletionTimestamp,
    Expression<bool>? isSynced,
    Expression<int>? version,
    Expression<String>? repliedMessageText,
    Expression<String>? repliedToMessageId,
    Expression<String>? repliedToSenderId,
    Expression<String>? repliedToMessageType,
    Expression<bool>? isReply,
    Expression<String>? mediaJson,
    Expression<int>? giftPoints,
    Expression<String>? sharedChatSettingsJson,
    Expression<int>? sharedSettingsVersion,
    Expression<String>? reaction,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (messageId != null) 'message_id': messageId,
      if (chatRoomId != null) 'chat_room_id': chatRoomId,
      if (message != null) 'message': message,
      if (type != null) 'type': type,
      if (senderId != null) 'sender_id': senderId,
      if (receiverId != null) 'receiver_id': receiverId,
      if (status != null) 'status': status,
      if (deletedByJson != null) 'deleted_by_json': deletedByJson,
      if (timestamp != null) 'timestamp': timestamp,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isStarred != null) 'is_starred': isStarred,
      if (deletionTimestamp != null) 'deletion_timestamp': deletionTimestamp,
      if (isSynced != null) 'is_synced': isSynced,
      if (version != null) 'version': version,
      if (repliedMessageText != null)
        'replied_message_text': repliedMessageText,
      if (repliedToMessageId != null)
        'replied_to_message_id': repliedToMessageId,
      if (repliedToSenderId != null) 'replied_to_sender_id': repliedToSenderId,
      if (repliedToMessageType != null)
        'replied_to_message_type': repliedToMessageType,
      if (isReply != null) 'is_reply': isReply,
      if (mediaJson != null) 'media_json': mediaJson,
      if (giftPoints != null) 'gift_points': giftPoints,
      if (sharedChatSettingsJson != null)
        'shared_chat_settings_json': sharedChatSettingsJson,
      if (sharedSettingsVersion != null)
        'shared_settings_version': sharedSettingsVersion,
      if (reaction != null) 'reaction': reaction,
    });
  }

  LocalMessagesCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? messageId,
      Value<String>? chatRoomId,
      Value<String>? message,
      Value<String>? type,
      Value<String>? senderId,
      Value<String>? receiverId,
      Value<String>? status,
      Value<String>? deletedByJson,
      Value<DateTime>? timestamp,
      Value<DateTime>? updatedAt,
      Value<bool>? isPinned,
      Value<bool>? isStarred,
      Value<int?>? deletionTimestamp,
      Value<bool>? isSynced,
      Value<int>? version,
      Value<String?>? repliedMessageText,
      Value<String?>? repliedToMessageId,
      Value<String?>? repliedToSenderId,
      Value<String?>? repliedToMessageType,
      Value<bool?>? isReply,
      Value<String?>? mediaJson,
      Value<int?>? giftPoints,
      Value<String?>? sharedChatSettingsJson,
      Value<int?>? sharedSettingsVersion,
      Value<String?>? reaction}) {
    return LocalMessagesCompanion(
      isarId: isarId ?? this.isarId,
      messageId: messageId ?? this.messageId,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      message: message ?? this.message,
      type: type ?? this.type,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      status: status ?? this.status,
      deletedByJson: deletedByJson ?? this.deletedByJson,
      timestamp: timestamp ?? this.timestamp,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      isStarred: isStarred ?? this.isStarred,
      deletionTimestamp: deletionTimestamp ?? this.deletionTimestamp,
      isSynced: isSynced ?? this.isSynced,
      version: version ?? this.version,
      repliedMessageText: repliedMessageText ?? this.repliedMessageText,
      repliedToMessageId: repliedToMessageId ?? this.repliedToMessageId,
      repliedToSenderId: repliedToSenderId ?? this.repliedToSenderId,
      repliedToMessageType: repliedToMessageType ?? this.repliedToMessageType,
      isReply: isReply ?? this.isReply,
      mediaJson: mediaJson ?? this.mediaJson,
      giftPoints: giftPoints ?? this.giftPoints,
      sharedChatSettingsJson:
          sharedChatSettingsJson ?? this.sharedChatSettingsJson,
      sharedSettingsVersion:
          sharedSettingsVersion ?? this.sharedSettingsVersion,
      reaction: reaction ?? this.reaction,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (chatRoomId.present) {
      map['chat_room_id'] = Variable<String>(chatRoomId.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (receiverId.present) {
      map['receiver_id'] = Variable<String>(receiverId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (deletedByJson.present) {
      map['deleted_by_json'] = Variable<String>(deletedByJson.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isStarred.present) {
      map['is_starred'] = Variable<bool>(isStarred.value);
    }
    if (deletionTimestamp.present) {
      map['deletion_timestamp'] = Variable<int>(deletionTimestamp.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (repliedMessageText.present) {
      map['replied_message_text'] = Variable<String>(repliedMessageText.value);
    }
    if (repliedToMessageId.present) {
      map['replied_to_message_id'] = Variable<String>(repliedToMessageId.value);
    }
    if (repliedToSenderId.present) {
      map['replied_to_sender_id'] = Variable<String>(repliedToSenderId.value);
    }
    if (repliedToMessageType.present) {
      map['replied_to_message_type'] =
          Variable<String>(repliedToMessageType.value);
    }
    if (isReply.present) {
      map['is_reply'] = Variable<bool>(isReply.value);
    }
    if (mediaJson.present) {
      map['media_json'] = Variable<String>(mediaJson.value);
    }
    if (giftPoints.present) {
      map['gift_points'] = Variable<int>(giftPoints.value);
    }
    if (sharedChatSettingsJson.present) {
      map['shared_chat_settings_json'] =
          Variable<String>(sharedChatSettingsJson.value);
    }
    if (sharedSettingsVersion.present) {
      map['shared_settings_version'] =
          Variable<int>(sharedSettingsVersion.value);
    }
    if (reaction.present) {
      map['reaction'] = Variable<String>(reaction.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMessagesCompanion(')
          ..write('isarId: $isarId, ')
          ..write('messageId: $messageId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('message: $message, ')
          ..write('type: $type, ')
          ..write('senderId: $senderId, ')
          ..write('receiverId: $receiverId, ')
          ..write('status: $status, ')
          ..write('deletedByJson: $deletedByJson, ')
          ..write('timestamp: $timestamp, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isPinned: $isPinned, ')
          ..write('isStarred: $isStarred, ')
          ..write('deletionTimestamp: $deletionTimestamp, ')
          ..write('isSynced: $isSynced, ')
          ..write('version: $version, ')
          ..write('repliedMessageText: $repliedMessageText, ')
          ..write('repliedToMessageId: $repliedToMessageId, ')
          ..write('repliedToSenderId: $repliedToSenderId, ')
          ..write('repliedToMessageType: $repliedToMessageType, ')
          ..write('isReply: $isReply, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('giftPoints: $giftPoints, ')
          ..write('sharedChatSettingsJson: $sharedChatSettingsJson, ')
          ..write('sharedSettingsVersion: $sharedSettingsVersion, ')
          ..write('reaction: $reaction')
          ..write(')'))
        .toString();
  }
}

class $LocalChatRoomsTable extends LocalChatRooms
    with TableInfo<$LocalChatRoomsTable, LocalChatRoom> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalChatRoomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chatRoomIdMeta =
      const VerificationMeta('chatRoomId');
  @override
  late final GeneratedColumn<String> chatRoomId = GeneratedColumn<String>(
      'chat_room_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _contactNicknameMeta =
      const VerificationMeta('contactNickname');
  @override
  late final GeneratedColumn<String> contactNickname = GeneratedColumn<String>(
      'contact_nickname', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _chatSettingsJsonMeta =
      const VerificationMeta('chatSettingsJson');
  @override
  late final GeneratedColumn<String> chatSettingsJson = GeneratedColumn<String>(
      'chat_settings_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sharedChatSettingsJsonMeta =
      const VerificationMeta('sharedChatSettingsJson');
  @override
  late final GeneratedColumn<String> sharedChatSettingsJson =
      GeneratedColumn<String>('shared_chat_settings_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sharedNotificationJsonMeta =
      const VerificationMeta('sharedNotificationJson');
  @override
  late final GeneratedColumn<String> sharedNotificationJson =
      GeneratedColumn<String>('shared_notification_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isPinnedMeta =
      const VerificationMeta('isPinned');
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
      'is_pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_pinned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isMutedMeta =
      const VerificationMeta('isMuted');
  @override
  late final GeneratedColumn<bool> isMuted = GeneratedColumn<bool>(
      'is_muted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_muted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        chatRoomId,
        contactNickname,
        chatSettingsJson,
        sharedChatSettingsJson,
        sharedNotificationJson,
        isPinned,
        isMuted,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_chat_rooms';
  @override
  VerificationContext validateIntegrity(Insertable<LocalChatRoom> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('chat_room_id')) {
      context.handle(
          _chatRoomIdMeta,
          chatRoomId.isAcceptableOrUnknown(
              data['chat_room_id']!, _chatRoomIdMeta));
    } else if (isInserting) {
      context.missing(_chatRoomIdMeta);
    }
    if (data.containsKey('contact_nickname')) {
      context.handle(
          _contactNicknameMeta,
          contactNickname.isAcceptableOrUnknown(
              data['contact_nickname']!, _contactNicknameMeta));
    }
    if (data.containsKey('chat_settings_json')) {
      context.handle(
          _chatSettingsJsonMeta,
          chatSettingsJson.isAcceptableOrUnknown(
              data['chat_settings_json']!, _chatSettingsJsonMeta));
    } else if (isInserting) {
      context.missing(_chatSettingsJsonMeta);
    }
    if (data.containsKey('shared_chat_settings_json')) {
      context.handle(
          _sharedChatSettingsJsonMeta,
          sharedChatSettingsJson.isAcceptableOrUnknown(
              data['shared_chat_settings_json']!, _sharedChatSettingsJsonMeta));
    } else if (isInserting) {
      context.missing(_sharedChatSettingsJsonMeta);
    }
    if (data.containsKey('shared_notification_json')) {
      context.handle(
          _sharedNotificationJsonMeta,
          sharedNotificationJson.isAcceptableOrUnknown(
              data['shared_notification_json']!, _sharedNotificationJsonMeta));
    } else if (isInserting) {
      context.missing(_sharedNotificationJsonMeta);
    }
    if (data.containsKey('is_pinned')) {
      context.handle(_isPinnedMeta,
          isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta));
    }
    if (data.containsKey('is_muted')) {
      context.handle(_isMutedMeta,
          isMuted.isAcceptableOrUnknown(data['is_muted']!, _isMutedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalChatRoom map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalChatRoom(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      chatRoomId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chat_room_id'])!,
      contactNickname: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}contact_nickname']),
      chatSettingsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}chat_settings_json'])!,
      sharedChatSettingsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}shared_chat_settings_json'])!,
      sharedNotificationJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}shared_notification_json'])!,
      isPinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_pinned'])!,
      isMuted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_muted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalChatRoomsTable createAlias(String alias) {
    return $LocalChatRoomsTable(attachedDatabase, alias);
  }
}

class LocalChatRoom extends DataClass implements Insertable<LocalChatRoom> {
  final int isarId;
  final String chatRoomId;
  final String? contactNickname;
  final String chatSettingsJson;
  final String sharedChatSettingsJson;
  final String sharedNotificationJson;
  final bool isPinned;
  final bool isMuted;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalChatRoom(
      {required this.isarId,
      required this.chatRoomId,
      this.contactNickname,
      required this.chatSettingsJson,
      required this.sharedChatSettingsJson,
      required this.sharedNotificationJson,
      required this.isPinned,
      required this.isMuted,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['chat_room_id'] = Variable<String>(chatRoomId);
    if (!nullToAbsent || contactNickname != null) {
      map['contact_nickname'] = Variable<String>(contactNickname);
    }
    map['chat_settings_json'] = Variable<String>(chatSettingsJson);
    map['shared_chat_settings_json'] = Variable<String>(sharedChatSettingsJson);
    map['shared_notification_json'] = Variable<String>(sharedNotificationJson);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_muted'] = Variable<bool>(isMuted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalChatRoomsCompanion toCompanion(bool nullToAbsent) {
    return LocalChatRoomsCompanion(
      isarId: Value(isarId),
      chatRoomId: Value(chatRoomId),
      contactNickname: contactNickname == null && nullToAbsent
          ? const Value.absent()
          : Value(contactNickname),
      chatSettingsJson: Value(chatSettingsJson),
      sharedChatSettingsJson: Value(sharedChatSettingsJson),
      sharedNotificationJson: Value(sharedNotificationJson),
      isPinned: Value(isPinned),
      isMuted: Value(isMuted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalChatRoom.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalChatRoom(
      isarId: serializer.fromJson<int>(json['isarId']),
      chatRoomId: serializer.fromJson<String>(json['chatRoomId']),
      contactNickname: serializer.fromJson<String?>(json['contactNickname']),
      chatSettingsJson: serializer.fromJson<String>(json['chatSettingsJson']),
      sharedChatSettingsJson:
          serializer.fromJson<String>(json['sharedChatSettingsJson']),
      sharedNotificationJson:
          serializer.fromJson<String>(json['sharedNotificationJson']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isMuted: serializer.fromJson<bool>(json['isMuted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'chatRoomId': serializer.toJson<String>(chatRoomId),
      'contactNickname': serializer.toJson<String?>(contactNickname),
      'chatSettingsJson': serializer.toJson<String>(chatSettingsJson),
      'sharedChatSettingsJson':
          serializer.toJson<String>(sharedChatSettingsJson),
      'sharedNotificationJson':
          serializer.toJson<String>(sharedNotificationJson),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isMuted': serializer.toJson<bool>(isMuted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalChatRoom copyWith(
          {int? isarId,
          String? chatRoomId,
          Value<String?> contactNickname = const Value.absent(),
          String? chatSettingsJson,
          String? sharedChatSettingsJson,
          String? sharedNotificationJson,
          bool? isPinned,
          bool? isMuted,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LocalChatRoom(
        isarId: isarId ?? this.isarId,
        chatRoomId: chatRoomId ?? this.chatRoomId,
        contactNickname: contactNickname.present
            ? contactNickname.value
            : this.contactNickname,
        chatSettingsJson: chatSettingsJson ?? this.chatSettingsJson,
        sharedChatSettingsJson:
            sharedChatSettingsJson ?? this.sharedChatSettingsJson,
        sharedNotificationJson:
            sharedNotificationJson ?? this.sharedNotificationJson,
        isPinned: isPinned ?? this.isPinned,
        isMuted: isMuted ?? this.isMuted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalChatRoom copyWithCompanion(LocalChatRoomsCompanion data) {
    return LocalChatRoom(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      chatRoomId:
          data.chatRoomId.present ? data.chatRoomId.value : this.chatRoomId,
      contactNickname: data.contactNickname.present
          ? data.contactNickname.value
          : this.contactNickname,
      chatSettingsJson: data.chatSettingsJson.present
          ? data.chatSettingsJson.value
          : this.chatSettingsJson,
      sharedChatSettingsJson: data.sharedChatSettingsJson.present
          ? data.sharedChatSettingsJson.value
          : this.sharedChatSettingsJson,
      sharedNotificationJson: data.sharedNotificationJson.present
          ? data.sharedNotificationJson.value
          : this.sharedNotificationJson,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isMuted: data.isMuted.present ? data.isMuted.value : this.isMuted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalChatRoom(')
          ..write('isarId: $isarId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('contactNickname: $contactNickname, ')
          ..write('chatSettingsJson: $chatSettingsJson, ')
          ..write('sharedChatSettingsJson: $sharedChatSettingsJson, ')
          ..write('sharedNotificationJson: $sharedNotificationJson, ')
          ..write('isPinned: $isPinned, ')
          ..write('isMuted: $isMuted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      chatRoomId,
      contactNickname,
      chatSettingsJson,
      sharedChatSettingsJson,
      sharedNotificationJson,
      isPinned,
      isMuted,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalChatRoom &&
          other.isarId == this.isarId &&
          other.chatRoomId == this.chatRoomId &&
          other.contactNickname == this.contactNickname &&
          other.chatSettingsJson == this.chatSettingsJson &&
          other.sharedChatSettingsJson == this.sharedChatSettingsJson &&
          other.sharedNotificationJson == this.sharedNotificationJson &&
          other.isPinned == this.isPinned &&
          other.isMuted == this.isMuted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalChatRoomsCompanion extends UpdateCompanion<LocalChatRoom> {
  final Value<int> isarId;
  final Value<String> chatRoomId;
  final Value<String?> contactNickname;
  final Value<String> chatSettingsJson;
  final Value<String> sharedChatSettingsJson;
  final Value<String> sharedNotificationJson;
  final Value<bool> isPinned;
  final Value<bool> isMuted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const LocalChatRoomsCompanion({
    this.isarId = const Value.absent(),
    this.chatRoomId = const Value.absent(),
    this.contactNickname = const Value.absent(),
    this.chatSettingsJson = const Value.absent(),
    this.sharedChatSettingsJson = const Value.absent(),
    this.sharedNotificationJson = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LocalChatRoomsCompanion.insert({
    this.isarId = const Value.absent(),
    required String chatRoomId,
    this.contactNickname = const Value.absent(),
    required String chatSettingsJson,
    required String sharedChatSettingsJson,
    required String sharedNotificationJson,
    this.isPinned = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : chatRoomId = Value(chatRoomId),
        chatSettingsJson = Value(chatSettingsJson),
        sharedChatSettingsJson = Value(sharedChatSettingsJson),
        sharedNotificationJson = Value(sharedNotificationJson);
  static Insertable<LocalChatRoom> custom({
    Expression<int>? isarId,
    Expression<String>? chatRoomId,
    Expression<String>? contactNickname,
    Expression<String>? chatSettingsJson,
    Expression<String>? sharedChatSettingsJson,
    Expression<String>? sharedNotificationJson,
    Expression<bool>? isPinned,
    Expression<bool>? isMuted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (chatRoomId != null) 'chat_room_id': chatRoomId,
      if (contactNickname != null) 'contact_nickname': contactNickname,
      if (chatSettingsJson != null) 'chat_settings_json': chatSettingsJson,
      if (sharedChatSettingsJson != null)
        'shared_chat_settings_json': sharedChatSettingsJson,
      if (sharedNotificationJson != null)
        'shared_notification_json': sharedNotificationJson,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isMuted != null) 'is_muted': isMuted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LocalChatRoomsCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? chatRoomId,
      Value<String?>? contactNickname,
      Value<String>? chatSettingsJson,
      Value<String>? sharedChatSettingsJson,
      Value<String>? sharedNotificationJson,
      Value<bool>? isPinned,
      Value<bool>? isMuted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return LocalChatRoomsCompanion(
      isarId: isarId ?? this.isarId,
      chatRoomId: chatRoomId ?? this.chatRoomId,
      contactNickname: contactNickname ?? this.contactNickname,
      chatSettingsJson: chatSettingsJson ?? this.chatSettingsJson,
      sharedChatSettingsJson:
          sharedChatSettingsJson ?? this.sharedChatSettingsJson,
      sharedNotificationJson:
          sharedNotificationJson ?? this.sharedNotificationJson,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (chatRoomId.present) {
      map['chat_room_id'] = Variable<String>(chatRoomId.value);
    }
    if (contactNickname.present) {
      map['contact_nickname'] = Variable<String>(contactNickname.value);
    }
    if (chatSettingsJson.present) {
      map['chat_settings_json'] = Variable<String>(chatSettingsJson.value);
    }
    if (sharedChatSettingsJson.present) {
      map['shared_chat_settings_json'] =
          Variable<String>(sharedChatSettingsJson.value);
    }
    if (sharedNotificationJson.present) {
      map['shared_notification_json'] =
          Variable<String>(sharedNotificationJson.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isMuted.present) {
      map['is_muted'] = Variable<bool>(isMuted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalChatRoomsCompanion(')
          ..write('isarId: $isarId, ')
          ..write('chatRoomId: $chatRoomId, ')
          ..write('contactNickname: $contactNickname, ')
          ..write('chatSettingsJson: $chatSettingsJson, ')
          ..write('sharedChatSettingsJson: $sharedChatSettingsJson, ')
          ..write('sharedNotificationJson: $sharedNotificationJson, ')
          ..write('isPinned: $isPinned, ')
          ..write('isMuted: $isMuted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalGroupChatRoomsTable extends LocalGroupChatRooms
    with TableInfo<$LocalGroupChatRoomsTable, LocalGroupChatRoom> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGroupChatRoomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _groupNameMeta =
      const VerificationMeta('groupName');
  @override
  late final GeneratedColumn<String> groupName = GeneratedColumn<String>(
      'group_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _groupDescriptionMeta =
      const VerificationMeta('groupDescription');
  @override
  late final GeneratedColumn<String> groupDescription = GeneratedColumn<String>(
      'group_description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _groupImageUrlMeta =
      const VerificationMeta('groupImageUrl');
  @override
  late final GeneratedColumn<String> groupImageUrl = GeneratedColumn<String>(
      'group_image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _groupImageLocalPathMeta =
      const VerificationMeta('groupImageLocalPath');
  @override
  late final GeneratedColumn<String> groupImageLocalPath =
      GeneratedColumn<String>('group_image_local_path', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ownerIdMeta =
      const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
      'owner_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chatSettingsJsonMeta =
      const VerificationMeta('chatSettingsJson');
  @override
  late final GeneratedColumn<String> chatSettingsJson = GeneratedColumn<String>(
      'chat_settings_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sharedChatSettingsJsonMeta =
      const VerificationMeta('sharedChatSettingsJson');
  @override
  late final GeneratedColumn<String> sharedChatSettingsJson =
      GeneratedColumn<String>('shared_chat_settings_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sharedNotificationJsonMeta =
      const VerificationMeta('sharedNotificationJson');
  @override
  late final GeneratedColumn<String> sharedNotificationJson =
      GeneratedColumn<String>('shared_notification_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isPinnedMeta =
      const VerificationMeta('isPinned');
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
      'is_pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_pinned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isMutedMeta =
      const VerificationMeta('isMuted');
  @override
  late final GeneratedColumn<bool> isMuted = GeneratedColumn<bool>(
      'is_muted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_muted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _lastMessageAtMeta =
      const VerificationMeta('lastMessageAt');
  @override
  late final GeneratedColumn<DateTime> lastMessageAt =
      GeneratedColumn<DateTime>('last_message_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        groupId,
        groupName,
        groupDescription,
        groupImageUrl,
        groupImageLocalPath,
        ownerId,
        chatSettingsJson,
        sharedChatSettingsJson,
        sharedNotificationJson,
        isPinned,
        isMuted,
        isArchived,
        createdAt,
        updatedAt,
        lastMessageAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_group_chat_rooms';
  @override
  VerificationContext validateIntegrity(Insertable<LocalGroupChatRoom> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('group_name')) {
      context.handle(_groupNameMeta,
          groupName.isAcceptableOrUnknown(data['group_name']!, _groupNameMeta));
    } else if (isInserting) {
      context.missing(_groupNameMeta);
    }
    if (data.containsKey('group_description')) {
      context.handle(
          _groupDescriptionMeta,
          groupDescription.isAcceptableOrUnknown(
              data['group_description']!, _groupDescriptionMeta));
    }
    if (data.containsKey('group_image_url')) {
      context.handle(
          _groupImageUrlMeta,
          groupImageUrl.isAcceptableOrUnknown(
              data['group_image_url']!, _groupImageUrlMeta));
    }
    if (data.containsKey('group_image_local_path')) {
      context.handle(
          _groupImageLocalPathMeta,
          groupImageLocalPath.isAcceptableOrUnknown(
              data['group_image_local_path']!, _groupImageLocalPathMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta,
          ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('chat_settings_json')) {
      context.handle(
          _chatSettingsJsonMeta,
          chatSettingsJson.isAcceptableOrUnknown(
              data['chat_settings_json']!, _chatSettingsJsonMeta));
    } else if (isInserting) {
      context.missing(_chatSettingsJsonMeta);
    }
    if (data.containsKey('shared_chat_settings_json')) {
      context.handle(
          _sharedChatSettingsJsonMeta,
          sharedChatSettingsJson.isAcceptableOrUnknown(
              data['shared_chat_settings_json']!, _sharedChatSettingsJsonMeta));
    } else if (isInserting) {
      context.missing(_sharedChatSettingsJsonMeta);
    }
    if (data.containsKey('shared_notification_json')) {
      context.handle(
          _sharedNotificationJsonMeta,
          sharedNotificationJson.isAcceptableOrUnknown(
              data['shared_notification_json']!, _sharedNotificationJsonMeta));
    } else if (isInserting) {
      context.missing(_sharedNotificationJsonMeta);
    }
    if (data.containsKey('is_pinned')) {
      context.handle(_isPinnedMeta,
          isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta));
    }
    if (data.containsKey('is_muted')) {
      context.handle(_isMutedMeta,
          isMuted.isAcceptableOrUnknown(data['is_muted']!, _isMutedMeta));
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('last_message_at')) {
      context.handle(
          _lastMessageAtMeta,
          lastMessageAt.isAcceptableOrUnknown(
              data['last_message_at']!, _lastMessageAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalGroupChatRoom map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGroupChatRoom(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      groupName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_name'])!,
      groupDescription: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}group_description']),
      groupImageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_image_url']),
      groupImageLocalPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}group_image_local_path']),
      ownerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      chatSettingsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}chat_settings_json'])!,
      sharedChatSettingsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}shared_chat_settings_json'])!,
      sharedNotificationJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}shared_notification_json'])!,
      isPinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_pinned'])!,
      isMuted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_muted'])!,
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      lastMessageAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_message_at']),
    );
  }

  @override
  $LocalGroupChatRoomsTable createAlias(String alias) {
    return $LocalGroupChatRoomsTable(attachedDatabase, alias);
  }
}

class LocalGroupChatRoom extends DataClass
    implements Insertable<LocalGroupChatRoom> {
  final int isarId;
  final String groupId;
  final String groupName;
  final String? groupDescription;
  final String? groupImageUrl;
  final String? groupImageLocalPath;
  final String ownerId;
  final String chatSettingsJson;
  final String sharedChatSettingsJson;
  final String sharedNotificationJson;
  final bool isPinned;
  final bool isMuted;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastMessageAt;
  const LocalGroupChatRoom(
      {required this.isarId,
      required this.groupId,
      required this.groupName,
      this.groupDescription,
      this.groupImageUrl,
      this.groupImageLocalPath,
      required this.ownerId,
      required this.chatSettingsJson,
      required this.sharedChatSettingsJson,
      required this.sharedNotificationJson,
      required this.isPinned,
      required this.isMuted,
      required this.isArchived,
      required this.createdAt,
      required this.updatedAt,
      this.lastMessageAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['group_id'] = Variable<String>(groupId);
    map['group_name'] = Variable<String>(groupName);
    if (!nullToAbsent || groupDescription != null) {
      map['group_description'] = Variable<String>(groupDescription);
    }
    if (!nullToAbsent || groupImageUrl != null) {
      map['group_image_url'] = Variable<String>(groupImageUrl);
    }
    if (!nullToAbsent || groupImageLocalPath != null) {
      map['group_image_local_path'] = Variable<String>(groupImageLocalPath);
    }
    map['owner_id'] = Variable<String>(ownerId);
    map['chat_settings_json'] = Variable<String>(chatSettingsJson);
    map['shared_chat_settings_json'] = Variable<String>(sharedChatSettingsJson);
    map['shared_notification_json'] = Variable<String>(sharedNotificationJson);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_muted'] = Variable<bool>(isMuted);
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastMessageAt != null) {
      map['last_message_at'] = Variable<DateTime>(lastMessageAt);
    }
    return map;
  }

  LocalGroupChatRoomsCompanion toCompanion(bool nullToAbsent) {
    return LocalGroupChatRoomsCompanion(
      isarId: Value(isarId),
      groupId: Value(groupId),
      groupName: Value(groupName),
      groupDescription: groupDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(groupDescription),
      groupImageUrl: groupImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(groupImageUrl),
      groupImageLocalPath: groupImageLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(groupImageLocalPath),
      ownerId: Value(ownerId),
      chatSettingsJson: Value(chatSettingsJson),
      sharedChatSettingsJson: Value(sharedChatSettingsJson),
      sharedNotificationJson: Value(sharedNotificationJson),
      isPinned: Value(isPinned),
      isMuted: Value(isMuted),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastMessageAt: lastMessageAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessageAt),
    );
  }

  factory LocalGroupChatRoom.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGroupChatRoom(
      isarId: serializer.fromJson<int>(json['isarId']),
      groupId: serializer.fromJson<String>(json['groupId']),
      groupName: serializer.fromJson<String>(json['groupName']),
      groupDescription: serializer.fromJson<String?>(json['groupDescription']),
      groupImageUrl: serializer.fromJson<String?>(json['groupImageUrl']),
      groupImageLocalPath:
          serializer.fromJson<String?>(json['groupImageLocalPath']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      chatSettingsJson: serializer.fromJson<String>(json['chatSettingsJson']),
      sharedChatSettingsJson:
          serializer.fromJson<String>(json['sharedChatSettingsJson']),
      sharedNotificationJson:
          serializer.fromJson<String>(json['sharedNotificationJson']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isMuted: serializer.fromJson<bool>(json['isMuted']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastMessageAt: serializer.fromJson<DateTime?>(json['lastMessageAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'groupId': serializer.toJson<String>(groupId),
      'groupName': serializer.toJson<String>(groupName),
      'groupDescription': serializer.toJson<String?>(groupDescription),
      'groupImageUrl': serializer.toJson<String?>(groupImageUrl),
      'groupImageLocalPath': serializer.toJson<String?>(groupImageLocalPath),
      'ownerId': serializer.toJson<String>(ownerId),
      'chatSettingsJson': serializer.toJson<String>(chatSettingsJson),
      'sharedChatSettingsJson':
          serializer.toJson<String>(sharedChatSettingsJson),
      'sharedNotificationJson':
          serializer.toJson<String>(sharedNotificationJson),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isMuted': serializer.toJson<bool>(isMuted),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastMessageAt': serializer.toJson<DateTime?>(lastMessageAt),
    };
  }

  LocalGroupChatRoom copyWith(
          {int? isarId,
          String? groupId,
          String? groupName,
          Value<String?> groupDescription = const Value.absent(),
          Value<String?> groupImageUrl = const Value.absent(),
          Value<String?> groupImageLocalPath = const Value.absent(),
          String? ownerId,
          String? chatSettingsJson,
          String? sharedChatSettingsJson,
          String? sharedNotificationJson,
          bool? isPinned,
          bool? isMuted,
          bool? isArchived,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> lastMessageAt = const Value.absent()}) =>
      LocalGroupChatRoom(
        isarId: isarId ?? this.isarId,
        groupId: groupId ?? this.groupId,
        groupName: groupName ?? this.groupName,
        groupDescription: groupDescription.present
            ? groupDescription.value
            : this.groupDescription,
        groupImageUrl:
            groupImageUrl.present ? groupImageUrl.value : this.groupImageUrl,
        groupImageLocalPath: groupImageLocalPath.present
            ? groupImageLocalPath.value
            : this.groupImageLocalPath,
        ownerId: ownerId ?? this.ownerId,
        chatSettingsJson: chatSettingsJson ?? this.chatSettingsJson,
        sharedChatSettingsJson:
            sharedChatSettingsJson ?? this.sharedChatSettingsJson,
        sharedNotificationJson:
            sharedNotificationJson ?? this.sharedNotificationJson,
        isPinned: isPinned ?? this.isPinned,
        isMuted: isMuted ?? this.isMuted,
        isArchived: isArchived ?? this.isArchived,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        lastMessageAt:
            lastMessageAt.present ? lastMessageAt.value : this.lastMessageAt,
      );
  LocalGroupChatRoom copyWithCompanion(LocalGroupChatRoomsCompanion data) {
    return LocalGroupChatRoom(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      groupName: data.groupName.present ? data.groupName.value : this.groupName,
      groupDescription: data.groupDescription.present
          ? data.groupDescription.value
          : this.groupDescription,
      groupImageUrl: data.groupImageUrl.present
          ? data.groupImageUrl.value
          : this.groupImageUrl,
      groupImageLocalPath: data.groupImageLocalPath.present
          ? data.groupImageLocalPath.value
          : this.groupImageLocalPath,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      chatSettingsJson: data.chatSettingsJson.present
          ? data.chatSettingsJson.value
          : this.chatSettingsJson,
      sharedChatSettingsJson: data.sharedChatSettingsJson.present
          ? data.sharedChatSettingsJson.value
          : this.sharedChatSettingsJson,
      sharedNotificationJson: data.sharedNotificationJson.present
          ? data.sharedNotificationJson.value
          : this.sharedNotificationJson,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isMuted: data.isMuted.present ? data.isMuted.value : this.isMuted,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastMessageAt: data.lastMessageAt.present
          ? data.lastMessageAt.value
          : this.lastMessageAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupChatRoom(')
          ..write('isarId: $isarId, ')
          ..write('groupId: $groupId, ')
          ..write('groupName: $groupName, ')
          ..write('groupDescription: $groupDescription, ')
          ..write('groupImageUrl: $groupImageUrl, ')
          ..write('groupImageLocalPath: $groupImageLocalPath, ')
          ..write('ownerId: $ownerId, ')
          ..write('chatSettingsJson: $chatSettingsJson, ')
          ..write('sharedChatSettingsJson: $sharedChatSettingsJson, ')
          ..write('sharedNotificationJson: $sharedNotificationJson, ')
          ..write('isPinned: $isPinned, ')
          ..write('isMuted: $isMuted, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastMessageAt: $lastMessageAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      groupId,
      groupName,
      groupDescription,
      groupImageUrl,
      groupImageLocalPath,
      ownerId,
      chatSettingsJson,
      sharedChatSettingsJson,
      sharedNotificationJson,
      isPinned,
      isMuted,
      isArchived,
      createdAt,
      updatedAt,
      lastMessageAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGroupChatRoom &&
          other.isarId == this.isarId &&
          other.groupId == this.groupId &&
          other.groupName == this.groupName &&
          other.groupDescription == this.groupDescription &&
          other.groupImageUrl == this.groupImageUrl &&
          other.groupImageLocalPath == this.groupImageLocalPath &&
          other.ownerId == this.ownerId &&
          other.chatSettingsJson == this.chatSettingsJson &&
          other.sharedChatSettingsJson == this.sharedChatSettingsJson &&
          other.sharedNotificationJson == this.sharedNotificationJson &&
          other.isPinned == this.isPinned &&
          other.isMuted == this.isMuted &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastMessageAt == this.lastMessageAt);
}

class LocalGroupChatRoomsCompanion extends UpdateCompanion<LocalGroupChatRoom> {
  final Value<int> isarId;
  final Value<String> groupId;
  final Value<String> groupName;
  final Value<String?> groupDescription;
  final Value<String?> groupImageUrl;
  final Value<String?> groupImageLocalPath;
  final Value<String> ownerId;
  final Value<String> chatSettingsJson;
  final Value<String> sharedChatSettingsJson;
  final Value<String> sharedNotificationJson;
  final Value<bool> isPinned;
  final Value<bool> isMuted;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastMessageAt;
  const LocalGroupChatRoomsCompanion({
    this.isarId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.groupName = const Value.absent(),
    this.groupDescription = const Value.absent(),
    this.groupImageUrl = const Value.absent(),
    this.groupImageLocalPath = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.chatSettingsJson = const Value.absent(),
    this.sharedChatSettingsJson = const Value.absent(),
    this.sharedNotificationJson = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastMessageAt = const Value.absent(),
  });
  LocalGroupChatRoomsCompanion.insert({
    this.isarId = const Value.absent(),
    required String groupId,
    required String groupName,
    this.groupDescription = const Value.absent(),
    this.groupImageUrl = const Value.absent(),
    this.groupImageLocalPath = const Value.absent(),
    required String ownerId,
    required String chatSettingsJson,
    required String sharedChatSettingsJson,
    required String sharedNotificationJson,
    this.isPinned = const Value.absent(),
    this.isMuted = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastMessageAt = const Value.absent(),
  })  : groupId = Value(groupId),
        groupName = Value(groupName),
        ownerId = Value(ownerId),
        chatSettingsJson = Value(chatSettingsJson),
        sharedChatSettingsJson = Value(sharedChatSettingsJson),
        sharedNotificationJson = Value(sharedNotificationJson);
  static Insertable<LocalGroupChatRoom> custom({
    Expression<int>? isarId,
    Expression<String>? groupId,
    Expression<String>? groupName,
    Expression<String>? groupDescription,
    Expression<String>? groupImageUrl,
    Expression<String>? groupImageLocalPath,
    Expression<String>? ownerId,
    Expression<String>? chatSettingsJson,
    Expression<String>? sharedChatSettingsJson,
    Expression<String>? sharedNotificationJson,
    Expression<bool>? isPinned,
    Expression<bool>? isMuted,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastMessageAt,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (groupId != null) 'group_id': groupId,
      if (groupName != null) 'group_name': groupName,
      if (groupDescription != null) 'group_description': groupDescription,
      if (groupImageUrl != null) 'group_image_url': groupImageUrl,
      if (groupImageLocalPath != null)
        'group_image_local_path': groupImageLocalPath,
      if (ownerId != null) 'owner_id': ownerId,
      if (chatSettingsJson != null) 'chat_settings_json': chatSettingsJson,
      if (sharedChatSettingsJson != null)
        'shared_chat_settings_json': sharedChatSettingsJson,
      if (sharedNotificationJson != null)
        'shared_notification_json': sharedNotificationJson,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isMuted != null) 'is_muted': isMuted,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastMessageAt != null) 'last_message_at': lastMessageAt,
    });
  }

  LocalGroupChatRoomsCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? groupId,
      Value<String>? groupName,
      Value<String?>? groupDescription,
      Value<String?>? groupImageUrl,
      Value<String?>? groupImageLocalPath,
      Value<String>? ownerId,
      Value<String>? chatSettingsJson,
      Value<String>? sharedChatSettingsJson,
      Value<String>? sharedNotificationJson,
      Value<bool>? isPinned,
      Value<bool>? isMuted,
      Value<bool>? isArchived,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? lastMessageAt}) {
    return LocalGroupChatRoomsCompanion(
      isarId: isarId ?? this.isarId,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      groupDescription: groupDescription ?? this.groupDescription,
      groupImageUrl: groupImageUrl ?? this.groupImageUrl,
      groupImageLocalPath: groupImageLocalPath ?? this.groupImageLocalPath,
      ownerId: ownerId ?? this.ownerId,
      chatSettingsJson: chatSettingsJson ?? this.chatSettingsJson,
      sharedChatSettingsJson:
          sharedChatSettingsJson ?? this.sharedChatSettingsJson,
      sharedNotificationJson:
          sharedNotificationJson ?? this.sharedNotificationJson,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (groupName.present) {
      map['group_name'] = Variable<String>(groupName.value);
    }
    if (groupDescription.present) {
      map['group_description'] = Variable<String>(groupDescription.value);
    }
    if (groupImageUrl.present) {
      map['group_image_url'] = Variable<String>(groupImageUrl.value);
    }
    if (groupImageLocalPath.present) {
      map['group_image_local_path'] =
          Variable<String>(groupImageLocalPath.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (chatSettingsJson.present) {
      map['chat_settings_json'] = Variable<String>(chatSettingsJson.value);
    }
    if (sharedChatSettingsJson.present) {
      map['shared_chat_settings_json'] =
          Variable<String>(sharedChatSettingsJson.value);
    }
    if (sharedNotificationJson.present) {
      map['shared_notification_json'] =
          Variable<String>(sharedNotificationJson.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isMuted.present) {
      map['is_muted'] = Variable<bool>(isMuted.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastMessageAt.present) {
      map['last_message_at'] = Variable<DateTime>(lastMessageAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupChatRoomsCompanion(')
          ..write('isarId: $isarId, ')
          ..write('groupId: $groupId, ')
          ..write('groupName: $groupName, ')
          ..write('groupDescription: $groupDescription, ')
          ..write('groupImageUrl: $groupImageUrl, ')
          ..write('groupImageLocalPath: $groupImageLocalPath, ')
          ..write('ownerId: $ownerId, ')
          ..write('chatSettingsJson: $chatSettingsJson, ')
          ..write('sharedChatSettingsJson: $sharedChatSettingsJson, ')
          ..write('sharedNotificationJson: $sharedNotificationJson, ')
          ..write('isPinned: $isPinned, ')
          ..write('isMuted: $isMuted, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastMessageAt: $lastMessageAt')
          ..write(')'))
        .toString();
  }
}

class $LocalGroupMessagesTable extends LocalGroupMessages
    with TableInfo<$LocalGroupMessagesTable, LocalGroupMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalGroupMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _messageMeta =
      const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
      'message', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _senderIdMeta =
      const VerificationMeta('senderId');
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
      'sender_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
      'group_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _messageIdMeta =
      const VerificationMeta('messageId');
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
      'message_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reactionMeta =
      const VerificationMeta('reaction');
  @override
  late final GeneratedColumn<String> reaction = GeneratedColumn<String>(
      'reaction', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reactionsJsonMeta =
      const VerificationMeta('reactionsJson');
  @override
  late final GeneratedColumn<String> reactionsJson = GeneratedColumn<String>(
      'reactions_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _memberStatusesJsonMeta =
      const VerificationMeta('memberStatusesJson');
  @override
  late final GeneratedColumn<String> memberStatusesJson =
      GeneratedColumn<String>('member_statuses_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _giftPointsMeta =
      const VerificationMeta('giftPoints');
  @override
  late final GeneratedColumn<int> giftPoints = GeneratedColumn<int>(
      'gift_points', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deletedByJsonMeta =
      const VerificationMeta('deletedByJson');
  @override
  late final GeneratedColumn<String> deletedByJson = GeneratedColumn<String>(
      'deleted_by_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletionTimestampMeta =
      const VerificationMeta('deletionTimestamp');
  @override
  late final GeneratedColumn<int> deletionTimestamp = GeneratedColumn<int>(
      'deletion_timestamp', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isPinnedMeta =
      const VerificationMeta('isPinned');
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
      'is_pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_pinned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isStarredMeta =
      const VerificationMeta('isStarred');
  @override
  late final GeneratedColumn<bool> isStarred = GeneratedColumn<bool>(
      'is_starred', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_starred" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _mediaJsonMeta =
      const VerificationMeta('mediaJson');
  @override
  late final GeneratedColumn<String> mediaJson = GeneratedColumn<String>(
      'media_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _repliedToMessageIdMeta =
      const VerificationMeta('repliedToMessageId');
  @override
  late final GeneratedColumn<String> repliedToMessageId =
      GeneratedColumn<String>('replied_to_message_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _repliedMessageTextMeta =
      const VerificationMeta('repliedMessageText');
  @override
  late final GeneratedColumn<String> repliedMessageText =
      GeneratedColumn<String>('replied_message_text', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _repliedToSenderIdMeta =
      const VerificationMeta('repliedToSenderId');
  @override
  late final GeneratedColumn<String> repliedToSenderId =
      GeneratedColumn<String>('replied_to_sender_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _repliedToMessageTypeMeta =
      const VerificationMeta('repliedToMessageType');
  @override
  late final GeneratedColumn<String> repliedToMessageType =
      GeneratedColumn<String>('replied_to_message_type', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isReplyMeta =
      const VerificationMeta('isReply');
  @override
  late final GeneratedColumn<bool> isReply = GeneratedColumn<bool>(
      'is_reply', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_reply" IN (0, 1))'));
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        message,
        type,
        senderId,
        groupId,
        messageId,
        reaction,
        reactionsJson,
        memberStatusesJson,
        giftPoints,
        status,
        deletedByJson,
        timestamp,
        deletionTimestamp,
        isPinned,
        isStarred,
        isSynced,
        version,
        updatedAt,
        mediaJson,
        repliedToMessageId,
        repliedMessageText,
        repliedToSenderId,
        repliedToMessageType,
        isReply
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_group_messages';
  @override
  VerificationContext validateIntegrity(Insertable<LocalGroupMessage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta,
          message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(_senderIdMeta,
          senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta));
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(_messageIdMeta,
          messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta));
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('reaction')) {
      context.handle(_reactionMeta,
          reaction.isAcceptableOrUnknown(data['reaction']!, _reactionMeta));
    }
    if (data.containsKey('reactions_json')) {
      context.handle(
          _reactionsJsonMeta,
          reactionsJson.isAcceptableOrUnknown(
              data['reactions_json']!, _reactionsJsonMeta));
    }
    if (data.containsKey('member_statuses_json')) {
      context.handle(
          _memberStatusesJsonMeta,
          memberStatusesJson.isAcceptableOrUnknown(
              data['member_statuses_json']!, _memberStatusesJsonMeta));
    }
    if (data.containsKey('gift_points')) {
      context.handle(
          _giftPointsMeta,
          giftPoints.isAcceptableOrUnknown(
              data['gift_points']!, _giftPointsMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('deleted_by_json')) {
      context.handle(
          _deletedByJsonMeta,
          deletedByJson.isAcceptableOrUnknown(
              data['deleted_by_json']!, _deletedByJsonMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('deletion_timestamp')) {
      context.handle(
          _deletionTimestampMeta,
          deletionTimestamp.isAcceptableOrUnknown(
              data['deletion_timestamp']!, _deletionTimestampMeta));
    }
    if (data.containsKey('is_pinned')) {
      context.handle(_isPinnedMeta,
          isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta));
    }
    if (data.containsKey('is_starred')) {
      context.handle(_isStarredMeta,
          isStarred.isAcceptableOrUnknown(data['is_starred']!, _isStarredMeta));
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('media_json')) {
      context.handle(_mediaJsonMeta,
          mediaJson.isAcceptableOrUnknown(data['media_json']!, _mediaJsonMeta));
    }
    if (data.containsKey('replied_to_message_id')) {
      context.handle(
          _repliedToMessageIdMeta,
          repliedToMessageId.isAcceptableOrUnknown(
              data['replied_to_message_id']!, _repliedToMessageIdMeta));
    }
    if (data.containsKey('replied_message_text')) {
      context.handle(
          _repliedMessageTextMeta,
          repliedMessageText.isAcceptableOrUnknown(
              data['replied_message_text']!, _repliedMessageTextMeta));
    }
    if (data.containsKey('replied_to_sender_id')) {
      context.handle(
          _repliedToSenderIdMeta,
          repliedToSenderId.isAcceptableOrUnknown(
              data['replied_to_sender_id']!, _repliedToSenderIdMeta));
    }
    if (data.containsKey('replied_to_message_type')) {
      context.handle(
          _repliedToMessageTypeMeta,
          repliedToMessageType.isAcceptableOrUnknown(
              data['replied_to_message_type']!, _repliedToMessageTypeMeta));
    }
    if (data.containsKey('is_reply')) {
      context.handle(_isReplyMeta,
          isReply.isAcceptableOrUnknown(data['is_reply']!, _isReplyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalGroupMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalGroupMessage(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      message: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      senderId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender_id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_id'])!,
      messageId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message_id'])!,
      reaction: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reaction']),
      reactionsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reactions_json']),
      memberStatusesJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}member_statuses_json']),
      giftPoints: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}gift_points']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      deletedByJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_by_json']),
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      deletionTimestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deletion_timestamp']),
      isPinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_pinned'])!,
      isStarred: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_starred'])!,
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      mediaJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}media_json']),
      repliedToMessageId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}replied_to_message_id']),
      repliedMessageText: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}replied_message_text']),
      repliedToSenderId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}replied_to_sender_id']),
      repliedToMessageType: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}replied_to_message_type']),
      isReply: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_reply']),
    );
  }

  @override
  $LocalGroupMessagesTable createAlias(String alias) {
    return $LocalGroupMessagesTable(attachedDatabase, alias);
  }
}

class LocalGroupMessage extends DataClass
    implements Insertable<LocalGroupMessage> {
  final int isarId;
  final String message;
  final String type;
  final String senderId;
  final String groupId;
  final String messageId;
  final String? reaction;
  final String? reactionsJson;
  final String? memberStatusesJson;
  final int? giftPoints;
  final String status;
  final String? deletedByJson;
  final DateTime timestamp;
  final int? deletionTimestamp;
  final bool isPinned;
  final bool isStarred;
  final bool isSynced;
  final int version;
  final DateTime updatedAt;
  final String? mediaJson;
  final String? repliedToMessageId;
  final String? repliedMessageText;
  final String? repliedToSenderId;
  final String? repliedToMessageType;
  final bool? isReply;
  const LocalGroupMessage(
      {required this.isarId,
      required this.message,
      required this.type,
      required this.senderId,
      required this.groupId,
      required this.messageId,
      this.reaction,
      this.reactionsJson,
      this.memberStatusesJson,
      this.giftPoints,
      required this.status,
      this.deletedByJson,
      required this.timestamp,
      this.deletionTimestamp,
      required this.isPinned,
      required this.isStarred,
      required this.isSynced,
      required this.version,
      required this.updatedAt,
      this.mediaJson,
      this.repliedToMessageId,
      this.repliedMessageText,
      this.repliedToSenderId,
      this.repliedToMessageType,
      this.isReply});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['message'] = Variable<String>(message);
    map['type'] = Variable<String>(type);
    map['sender_id'] = Variable<String>(senderId);
    map['group_id'] = Variable<String>(groupId);
    map['message_id'] = Variable<String>(messageId);
    if (!nullToAbsent || reaction != null) {
      map['reaction'] = Variable<String>(reaction);
    }
    if (!nullToAbsent || reactionsJson != null) {
      map['reactions_json'] = Variable<String>(reactionsJson);
    }
    if (!nullToAbsent || memberStatusesJson != null) {
      map['member_statuses_json'] = Variable<String>(memberStatusesJson);
    }
    if (!nullToAbsent || giftPoints != null) {
      map['gift_points'] = Variable<int>(giftPoints);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || deletedByJson != null) {
      map['deleted_by_json'] = Variable<String>(deletedByJson);
    }
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || deletionTimestamp != null) {
      map['deletion_timestamp'] = Variable<int>(deletionTimestamp);
    }
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_starred'] = Variable<bool>(isStarred);
    map['is_synced'] = Variable<bool>(isSynced);
    map['version'] = Variable<int>(version);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || mediaJson != null) {
      map['media_json'] = Variable<String>(mediaJson);
    }
    if (!nullToAbsent || repliedToMessageId != null) {
      map['replied_to_message_id'] = Variable<String>(repliedToMessageId);
    }
    if (!nullToAbsent || repliedMessageText != null) {
      map['replied_message_text'] = Variable<String>(repliedMessageText);
    }
    if (!nullToAbsent || repliedToSenderId != null) {
      map['replied_to_sender_id'] = Variable<String>(repliedToSenderId);
    }
    if (!nullToAbsent || repliedToMessageType != null) {
      map['replied_to_message_type'] = Variable<String>(repliedToMessageType);
    }
    if (!nullToAbsent || isReply != null) {
      map['is_reply'] = Variable<bool>(isReply);
    }
    return map;
  }

  LocalGroupMessagesCompanion toCompanion(bool nullToAbsent) {
    return LocalGroupMessagesCompanion(
      isarId: Value(isarId),
      message: Value(message),
      type: Value(type),
      senderId: Value(senderId),
      groupId: Value(groupId),
      messageId: Value(messageId),
      reaction: reaction == null && nullToAbsent
          ? const Value.absent()
          : Value(reaction),
      reactionsJson: reactionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(reactionsJson),
      memberStatusesJson: memberStatusesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(memberStatusesJson),
      giftPoints: giftPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(giftPoints),
      status: Value(status),
      deletedByJson: deletedByJson == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedByJson),
      timestamp: Value(timestamp),
      deletionTimestamp: deletionTimestamp == null && nullToAbsent
          ? const Value.absent()
          : Value(deletionTimestamp),
      isPinned: Value(isPinned),
      isStarred: Value(isStarred),
      isSynced: Value(isSynced),
      version: Value(version),
      updatedAt: Value(updatedAt),
      mediaJson: mediaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaJson),
      repliedToMessageId: repliedToMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedToMessageId),
      repliedMessageText: repliedMessageText == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedMessageText),
      repliedToSenderId: repliedToSenderId == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedToSenderId),
      repliedToMessageType: repliedToMessageType == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedToMessageType),
      isReply: isReply == null && nullToAbsent
          ? const Value.absent()
          : Value(isReply),
    );
  }

  factory LocalGroupMessage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalGroupMessage(
      isarId: serializer.fromJson<int>(json['isarId']),
      message: serializer.fromJson<String>(json['message']),
      type: serializer.fromJson<String>(json['type']),
      senderId: serializer.fromJson<String>(json['senderId']),
      groupId: serializer.fromJson<String>(json['groupId']),
      messageId: serializer.fromJson<String>(json['messageId']),
      reaction: serializer.fromJson<String?>(json['reaction']),
      reactionsJson: serializer.fromJson<String?>(json['reactionsJson']),
      memberStatusesJson:
          serializer.fromJson<String?>(json['memberStatusesJson']),
      giftPoints: serializer.fromJson<int?>(json['giftPoints']),
      status: serializer.fromJson<String>(json['status']),
      deletedByJson: serializer.fromJson<String?>(json['deletedByJson']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      deletionTimestamp: serializer.fromJson<int?>(json['deletionTimestamp']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isStarred: serializer.fromJson<bool>(json['isStarred']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      version: serializer.fromJson<int>(json['version']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      mediaJson: serializer.fromJson<String?>(json['mediaJson']),
      repliedToMessageId:
          serializer.fromJson<String?>(json['repliedToMessageId']),
      repliedMessageText:
          serializer.fromJson<String?>(json['repliedMessageText']),
      repliedToSenderId:
          serializer.fromJson<String?>(json['repliedToSenderId']),
      repliedToMessageType:
          serializer.fromJson<String?>(json['repliedToMessageType']),
      isReply: serializer.fromJson<bool?>(json['isReply']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'message': serializer.toJson<String>(message),
      'type': serializer.toJson<String>(type),
      'senderId': serializer.toJson<String>(senderId),
      'groupId': serializer.toJson<String>(groupId),
      'messageId': serializer.toJson<String>(messageId),
      'reaction': serializer.toJson<String?>(reaction),
      'reactionsJson': serializer.toJson<String?>(reactionsJson),
      'memberStatusesJson': serializer.toJson<String?>(memberStatusesJson),
      'giftPoints': serializer.toJson<int?>(giftPoints),
      'status': serializer.toJson<String>(status),
      'deletedByJson': serializer.toJson<String?>(deletedByJson),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'deletionTimestamp': serializer.toJson<int?>(deletionTimestamp),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isStarred': serializer.toJson<bool>(isStarred),
      'isSynced': serializer.toJson<bool>(isSynced),
      'version': serializer.toJson<int>(version),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'mediaJson': serializer.toJson<String?>(mediaJson),
      'repliedToMessageId': serializer.toJson<String?>(repliedToMessageId),
      'repliedMessageText': serializer.toJson<String?>(repliedMessageText),
      'repliedToSenderId': serializer.toJson<String?>(repliedToSenderId),
      'repliedToMessageType': serializer.toJson<String?>(repliedToMessageType),
      'isReply': serializer.toJson<bool?>(isReply),
    };
  }

  LocalGroupMessage copyWith(
          {int? isarId,
          String? message,
          String? type,
          String? senderId,
          String? groupId,
          String? messageId,
          Value<String?> reaction = const Value.absent(),
          Value<String?> reactionsJson = const Value.absent(),
          Value<String?> memberStatusesJson = const Value.absent(),
          Value<int?> giftPoints = const Value.absent(),
          String? status,
          Value<String?> deletedByJson = const Value.absent(),
          DateTime? timestamp,
          Value<int?> deletionTimestamp = const Value.absent(),
          bool? isPinned,
          bool? isStarred,
          bool? isSynced,
          int? version,
          DateTime? updatedAt,
          Value<String?> mediaJson = const Value.absent(),
          Value<String?> repliedToMessageId = const Value.absent(),
          Value<String?> repliedMessageText = const Value.absent(),
          Value<String?> repliedToSenderId = const Value.absent(),
          Value<String?> repliedToMessageType = const Value.absent(),
          Value<bool?> isReply = const Value.absent()}) =>
      LocalGroupMessage(
        isarId: isarId ?? this.isarId,
        message: message ?? this.message,
        type: type ?? this.type,
        senderId: senderId ?? this.senderId,
        groupId: groupId ?? this.groupId,
        messageId: messageId ?? this.messageId,
        reaction: reaction.present ? reaction.value : this.reaction,
        reactionsJson:
            reactionsJson.present ? reactionsJson.value : this.reactionsJson,
        memberStatusesJson: memberStatusesJson.present
            ? memberStatusesJson.value
            : this.memberStatusesJson,
        giftPoints: giftPoints.present ? giftPoints.value : this.giftPoints,
        status: status ?? this.status,
        deletedByJson:
            deletedByJson.present ? deletedByJson.value : this.deletedByJson,
        timestamp: timestamp ?? this.timestamp,
        deletionTimestamp: deletionTimestamp.present
            ? deletionTimestamp.value
            : this.deletionTimestamp,
        isPinned: isPinned ?? this.isPinned,
        isStarred: isStarred ?? this.isStarred,
        isSynced: isSynced ?? this.isSynced,
        version: version ?? this.version,
        updatedAt: updatedAt ?? this.updatedAt,
        mediaJson: mediaJson.present ? mediaJson.value : this.mediaJson,
        repliedToMessageId: repliedToMessageId.present
            ? repliedToMessageId.value
            : this.repliedToMessageId,
        repliedMessageText: repliedMessageText.present
            ? repliedMessageText.value
            : this.repliedMessageText,
        repliedToSenderId: repliedToSenderId.present
            ? repliedToSenderId.value
            : this.repliedToSenderId,
        repliedToMessageType: repliedToMessageType.present
            ? repliedToMessageType.value
            : this.repliedToMessageType,
        isReply: isReply.present ? isReply.value : this.isReply,
      );
  LocalGroupMessage copyWithCompanion(LocalGroupMessagesCompanion data) {
    return LocalGroupMessage(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      message: data.message.present ? data.message.value : this.message,
      type: data.type.present ? data.type.value : this.type,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      reaction: data.reaction.present ? data.reaction.value : this.reaction,
      reactionsJson: data.reactionsJson.present
          ? data.reactionsJson.value
          : this.reactionsJson,
      memberStatusesJson: data.memberStatusesJson.present
          ? data.memberStatusesJson.value
          : this.memberStatusesJson,
      giftPoints:
          data.giftPoints.present ? data.giftPoints.value : this.giftPoints,
      status: data.status.present ? data.status.value : this.status,
      deletedByJson: data.deletedByJson.present
          ? data.deletedByJson.value
          : this.deletedByJson,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      deletionTimestamp: data.deletionTimestamp.present
          ? data.deletionTimestamp.value
          : this.deletionTimestamp,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isStarred: data.isStarred.present ? data.isStarred.value : this.isStarred,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      version: data.version.present ? data.version.value : this.version,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      mediaJson: data.mediaJson.present ? data.mediaJson.value : this.mediaJson,
      repliedToMessageId: data.repliedToMessageId.present
          ? data.repliedToMessageId.value
          : this.repliedToMessageId,
      repliedMessageText: data.repliedMessageText.present
          ? data.repliedMessageText.value
          : this.repliedMessageText,
      repliedToSenderId: data.repliedToSenderId.present
          ? data.repliedToSenderId.value
          : this.repliedToSenderId,
      repliedToMessageType: data.repliedToMessageType.present
          ? data.repliedToMessageType.value
          : this.repliedToMessageType,
      isReply: data.isReply.present ? data.isReply.value : this.isReply,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupMessage(')
          ..write('isarId: $isarId, ')
          ..write('message: $message, ')
          ..write('type: $type, ')
          ..write('senderId: $senderId, ')
          ..write('groupId: $groupId, ')
          ..write('messageId: $messageId, ')
          ..write('reaction: $reaction, ')
          ..write('reactionsJson: $reactionsJson, ')
          ..write('memberStatusesJson: $memberStatusesJson, ')
          ..write('giftPoints: $giftPoints, ')
          ..write('status: $status, ')
          ..write('deletedByJson: $deletedByJson, ')
          ..write('timestamp: $timestamp, ')
          ..write('deletionTimestamp: $deletionTimestamp, ')
          ..write('isPinned: $isPinned, ')
          ..write('isStarred: $isStarred, ')
          ..write('isSynced: $isSynced, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('repliedToMessageId: $repliedToMessageId, ')
          ..write('repliedMessageText: $repliedMessageText, ')
          ..write('repliedToSenderId: $repliedToSenderId, ')
          ..write('repliedToMessageType: $repliedToMessageType, ')
          ..write('isReply: $isReply')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        isarId,
        message,
        type,
        senderId,
        groupId,
        messageId,
        reaction,
        reactionsJson,
        memberStatusesJson,
        giftPoints,
        status,
        deletedByJson,
        timestamp,
        deletionTimestamp,
        isPinned,
        isStarred,
        isSynced,
        version,
        updatedAt,
        mediaJson,
        repliedToMessageId,
        repliedMessageText,
        repliedToSenderId,
        repliedToMessageType,
        isReply
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalGroupMessage &&
          other.isarId == this.isarId &&
          other.message == this.message &&
          other.type == this.type &&
          other.senderId == this.senderId &&
          other.groupId == this.groupId &&
          other.messageId == this.messageId &&
          other.reaction == this.reaction &&
          other.reactionsJson == this.reactionsJson &&
          other.memberStatusesJson == this.memberStatusesJson &&
          other.giftPoints == this.giftPoints &&
          other.status == this.status &&
          other.deletedByJson == this.deletedByJson &&
          other.timestamp == this.timestamp &&
          other.deletionTimestamp == this.deletionTimestamp &&
          other.isPinned == this.isPinned &&
          other.isStarred == this.isStarred &&
          other.isSynced == this.isSynced &&
          other.version == this.version &&
          other.updatedAt == this.updatedAt &&
          other.mediaJson == this.mediaJson &&
          other.repliedToMessageId == this.repliedToMessageId &&
          other.repliedMessageText == this.repliedMessageText &&
          other.repliedToSenderId == this.repliedToSenderId &&
          other.repliedToMessageType == this.repliedToMessageType &&
          other.isReply == this.isReply);
}

class LocalGroupMessagesCompanion extends UpdateCompanion<LocalGroupMessage> {
  final Value<int> isarId;
  final Value<String> message;
  final Value<String> type;
  final Value<String> senderId;
  final Value<String> groupId;
  final Value<String> messageId;
  final Value<String?> reaction;
  final Value<String?> reactionsJson;
  final Value<String?> memberStatusesJson;
  final Value<int?> giftPoints;
  final Value<String> status;
  final Value<String?> deletedByJson;
  final Value<DateTime> timestamp;
  final Value<int?> deletionTimestamp;
  final Value<bool> isPinned;
  final Value<bool> isStarred;
  final Value<bool> isSynced;
  final Value<int> version;
  final Value<DateTime> updatedAt;
  final Value<String?> mediaJson;
  final Value<String?> repliedToMessageId;
  final Value<String?> repliedMessageText;
  final Value<String?> repliedToSenderId;
  final Value<String?> repliedToMessageType;
  final Value<bool?> isReply;
  const LocalGroupMessagesCompanion({
    this.isarId = const Value.absent(),
    this.message = const Value.absent(),
    this.type = const Value.absent(),
    this.senderId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.messageId = const Value.absent(),
    this.reaction = const Value.absent(),
    this.reactionsJson = const Value.absent(),
    this.memberStatusesJson = const Value.absent(),
    this.giftPoints = const Value.absent(),
    this.status = const Value.absent(),
    this.deletedByJson = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.deletionTimestamp = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isStarred = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.repliedToMessageId = const Value.absent(),
    this.repliedMessageText = const Value.absent(),
    this.repliedToSenderId = const Value.absent(),
    this.repliedToMessageType = const Value.absent(),
    this.isReply = const Value.absent(),
  });
  LocalGroupMessagesCompanion.insert({
    this.isarId = const Value.absent(),
    required String message,
    required String type,
    required String senderId,
    required String groupId,
    required String messageId,
    this.reaction = const Value.absent(),
    this.reactionsJson = const Value.absent(),
    this.memberStatusesJson = const Value.absent(),
    this.giftPoints = const Value.absent(),
    required String status,
    this.deletedByJson = const Value.absent(),
    required DateTime timestamp,
    this.deletionTimestamp = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isStarred = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.repliedToMessageId = const Value.absent(),
    this.repliedMessageText = const Value.absent(),
    this.repliedToSenderId = const Value.absent(),
    this.repliedToMessageType = const Value.absent(),
    this.isReply = const Value.absent(),
  })  : message = Value(message),
        type = Value(type),
        senderId = Value(senderId),
        groupId = Value(groupId),
        messageId = Value(messageId),
        status = Value(status),
        timestamp = Value(timestamp);
  static Insertable<LocalGroupMessage> custom({
    Expression<int>? isarId,
    Expression<String>? message,
    Expression<String>? type,
    Expression<String>? senderId,
    Expression<String>? groupId,
    Expression<String>? messageId,
    Expression<String>? reaction,
    Expression<String>? reactionsJson,
    Expression<String>? memberStatusesJson,
    Expression<int>? giftPoints,
    Expression<String>? status,
    Expression<String>? deletedByJson,
    Expression<DateTime>? timestamp,
    Expression<int>? deletionTimestamp,
    Expression<bool>? isPinned,
    Expression<bool>? isStarred,
    Expression<bool>? isSynced,
    Expression<int>? version,
    Expression<DateTime>? updatedAt,
    Expression<String>? mediaJson,
    Expression<String>? repliedToMessageId,
    Expression<String>? repliedMessageText,
    Expression<String>? repliedToSenderId,
    Expression<String>? repliedToMessageType,
    Expression<bool>? isReply,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (message != null) 'message': message,
      if (type != null) 'type': type,
      if (senderId != null) 'sender_id': senderId,
      if (groupId != null) 'group_id': groupId,
      if (messageId != null) 'message_id': messageId,
      if (reaction != null) 'reaction': reaction,
      if (reactionsJson != null) 'reactions_json': reactionsJson,
      if (memberStatusesJson != null)
        'member_statuses_json': memberStatusesJson,
      if (giftPoints != null) 'gift_points': giftPoints,
      if (status != null) 'status': status,
      if (deletedByJson != null) 'deleted_by_json': deletedByJson,
      if (timestamp != null) 'timestamp': timestamp,
      if (deletionTimestamp != null) 'deletion_timestamp': deletionTimestamp,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isStarred != null) 'is_starred': isStarred,
      if (isSynced != null) 'is_synced': isSynced,
      if (version != null) 'version': version,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (mediaJson != null) 'media_json': mediaJson,
      if (repliedToMessageId != null)
        'replied_to_message_id': repliedToMessageId,
      if (repliedMessageText != null)
        'replied_message_text': repliedMessageText,
      if (repliedToSenderId != null) 'replied_to_sender_id': repliedToSenderId,
      if (repliedToMessageType != null)
        'replied_to_message_type': repliedToMessageType,
      if (isReply != null) 'is_reply': isReply,
    });
  }

  LocalGroupMessagesCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? message,
      Value<String>? type,
      Value<String>? senderId,
      Value<String>? groupId,
      Value<String>? messageId,
      Value<String?>? reaction,
      Value<String?>? reactionsJson,
      Value<String?>? memberStatusesJson,
      Value<int?>? giftPoints,
      Value<String>? status,
      Value<String?>? deletedByJson,
      Value<DateTime>? timestamp,
      Value<int?>? deletionTimestamp,
      Value<bool>? isPinned,
      Value<bool>? isStarred,
      Value<bool>? isSynced,
      Value<int>? version,
      Value<DateTime>? updatedAt,
      Value<String?>? mediaJson,
      Value<String?>? repliedToMessageId,
      Value<String?>? repliedMessageText,
      Value<String?>? repliedToSenderId,
      Value<String?>? repliedToMessageType,
      Value<bool?>? isReply}) {
    return LocalGroupMessagesCompanion(
      isarId: isarId ?? this.isarId,
      message: message ?? this.message,
      type: type ?? this.type,
      senderId: senderId ?? this.senderId,
      groupId: groupId ?? this.groupId,
      messageId: messageId ?? this.messageId,
      reaction: reaction ?? this.reaction,
      reactionsJson: reactionsJson ?? this.reactionsJson,
      memberStatusesJson: memberStatusesJson ?? this.memberStatusesJson,
      giftPoints: giftPoints ?? this.giftPoints,
      status: status ?? this.status,
      deletedByJson: deletedByJson ?? this.deletedByJson,
      timestamp: timestamp ?? this.timestamp,
      deletionTimestamp: deletionTimestamp ?? this.deletionTimestamp,
      isPinned: isPinned ?? this.isPinned,
      isStarred: isStarred ?? this.isStarred,
      isSynced: isSynced ?? this.isSynced,
      version: version ?? this.version,
      updatedAt: updatedAt ?? this.updatedAt,
      mediaJson: mediaJson ?? this.mediaJson,
      repliedToMessageId: repliedToMessageId ?? this.repliedToMessageId,
      repliedMessageText: repliedMessageText ?? this.repliedMessageText,
      repliedToSenderId: repliedToSenderId ?? this.repliedToSenderId,
      repliedToMessageType: repliedToMessageType ?? this.repliedToMessageType,
      isReply: isReply ?? this.isReply,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (reaction.present) {
      map['reaction'] = Variable<String>(reaction.value);
    }
    if (reactionsJson.present) {
      map['reactions_json'] = Variable<String>(reactionsJson.value);
    }
    if (memberStatusesJson.present) {
      map['member_statuses_json'] = Variable<String>(memberStatusesJson.value);
    }
    if (giftPoints.present) {
      map['gift_points'] = Variable<int>(giftPoints.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (deletedByJson.present) {
      map['deleted_by_json'] = Variable<String>(deletedByJson.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (deletionTimestamp.present) {
      map['deletion_timestamp'] = Variable<int>(deletionTimestamp.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isStarred.present) {
      map['is_starred'] = Variable<bool>(isStarred.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (mediaJson.present) {
      map['media_json'] = Variable<String>(mediaJson.value);
    }
    if (repliedToMessageId.present) {
      map['replied_to_message_id'] = Variable<String>(repliedToMessageId.value);
    }
    if (repliedMessageText.present) {
      map['replied_message_text'] = Variable<String>(repliedMessageText.value);
    }
    if (repliedToSenderId.present) {
      map['replied_to_sender_id'] = Variable<String>(repliedToSenderId.value);
    }
    if (repliedToMessageType.present) {
      map['replied_to_message_type'] =
          Variable<String>(repliedToMessageType.value);
    }
    if (isReply.present) {
      map['is_reply'] = Variable<bool>(isReply.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalGroupMessagesCompanion(')
          ..write('isarId: $isarId, ')
          ..write('message: $message, ')
          ..write('type: $type, ')
          ..write('senderId: $senderId, ')
          ..write('groupId: $groupId, ')
          ..write('messageId: $messageId, ')
          ..write('reaction: $reaction, ')
          ..write('reactionsJson: $reactionsJson, ')
          ..write('memberStatusesJson: $memberStatusesJson, ')
          ..write('giftPoints: $giftPoints, ')
          ..write('status: $status, ')
          ..write('deletedByJson: $deletedByJson, ')
          ..write('timestamp: $timestamp, ')
          ..write('deletionTimestamp: $deletionTimestamp, ')
          ..write('isPinned: $isPinned, ')
          ..write('isStarred: $isStarred, ')
          ..write('isSynced: $isSynced, ')
          ..write('version: $version, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('repliedToMessageId: $repliedToMessageId, ')
          ..write('repliedMessageText: $repliedMessageText, ')
          ..write('repliedToSenderId: $repliedToSenderId, ')
          ..write('repliedToMessageType: $repliedToMessageType, ')
          ..write('isReply: $isReply')
          ..write(')'))
        .toString();
  }
}

class $LocalNotificationsTable extends LocalNotifications
    with TableInfo<$LocalNotificationsTable, LocalNotification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isarIdMeta = const VerificationMeta('isarId');
  @override
  late final GeneratedColumn<int> isarId = GeneratedColumn<int>(
      'isar_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _notificationIdMeta =
      const VerificationMeta('notificationId');
  @override
  late final GeneratedColumn<String> notificationId = GeneratedColumn<String>(
      'notification_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _imageUrlMeta =
      const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
      'image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
      'is_read', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_read" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _navigationRouteMeta =
      const VerificationMeta('navigationRoute');
  @override
  late final GeneratedColumn<String> navigationRoute = GeneratedColumn<String>(
      'navigation_route', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _navigationDataMeta =
      const VerificationMeta('navigationData');
  @override
  late final GeneratedColumn<String> navigationData = GeneratedColumn<String>(
      'navigation_data', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _senderIdMeta =
      const VerificationMeta('senderId');
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
      'sender_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _senderNameMeta =
      const VerificationMeta('senderName');
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
      'sender_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _senderImageUrlMeta =
      const VerificationMeta('senderImageUrl');
  @override
  late final GeneratedColumn<String> senderImageUrl = GeneratedColumn<String>(
      'sender_image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _actionDataMeta =
      const VerificationMeta('actionData');
  @override
  late final GeneratedColumn<String> actionData = GeneratedColumn<String>(
      'action_data', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        isarId,
        notificationId,
        title,
        body,
        imageUrl,
        category,
        type,
        timestamp,
        isRead,
        isDeleted,
        navigationRoute,
        navigationData,
        senderId,
        senderName,
        senderImageUrl,
        actionData
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_notifications';
  @override
  VerificationContext validateIntegrity(Insertable<LocalNotification> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('isar_id')) {
      context.handle(_isarIdMeta,
          isarId.isAcceptableOrUnknown(data['isar_id']!, _isarIdMeta));
    }
    if (data.containsKey('notification_id')) {
      context.handle(
          _notificationIdMeta,
          notificationId.isAcceptableOrUnknown(
              data['notification_id']!, _notificationIdMeta));
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(_imageUrlMeta,
          imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('is_read')) {
      context.handle(_isReadMeta,
          isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('navigation_route')) {
      context.handle(
          _navigationRouteMeta,
          navigationRoute.isAcceptableOrUnknown(
              data['navigation_route']!, _navigationRouteMeta));
    }
    if (data.containsKey('navigation_data')) {
      context.handle(
          _navigationDataMeta,
          navigationData.isAcceptableOrUnknown(
              data['navigation_data']!, _navigationDataMeta));
    }
    if (data.containsKey('sender_id')) {
      context.handle(_senderIdMeta,
          senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta));
    }
    if (data.containsKey('sender_name')) {
      context.handle(
          _senderNameMeta,
          senderName.isAcceptableOrUnknown(
              data['sender_name']!, _senderNameMeta));
    }
    if (data.containsKey('sender_image_url')) {
      context.handle(
          _senderImageUrlMeta,
          senderImageUrl.isAcceptableOrUnknown(
              data['sender_image_url']!, _senderImageUrlMeta));
    }
    if (data.containsKey('action_data')) {
      context.handle(
          _actionDataMeta,
          actionData.isAcceptableOrUnknown(
              data['action_data']!, _actionDataMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isarId};
  @override
  LocalNotification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalNotification(
      isarId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isar_id'])!,
      notificationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}notification_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      imageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_url']),
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      isRead: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_read'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      navigationRoute: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}navigation_route']),
      navigationData: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}navigation_data']),
      senderId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender_id']),
      senderName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender_name']),
      senderImageUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}sender_image_url']),
      actionData: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action_data']),
    );
  }

  @override
  $LocalNotificationsTable createAlias(String alias) {
    return $LocalNotificationsTable(attachedDatabase, alias);
  }
}

class LocalNotification extends DataClass
    implements Insertable<LocalNotification> {
  final int isarId;
  final String notificationId;
  final String title;
  final String body;
  final String? imageUrl;
  final String category;
  final String type;
  final DateTime timestamp;
  final bool isRead;
  final bool isDeleted;
  final String? navigationRoute;
  final String? navigationData;
  final String? senderId;
  final String? senderName;
  final String? senderImageUrl;
  final String? actionData;
  const LocalNotification(
      {required this.isarId,
      required this.notificationId,
      required this.title,
      required this.body,
      this.imageUrl,
      required this.category,
      required this.type,
      required this.timestamp,
      required this.isRead,
      required this.isDeleted,
      this.navigationRoute,
      this.navigationData,
      this.senderId,
      this.senderName,
      this.senderImageUrl,
      this.actionData});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['isar_id'] = Variable<int>(isarId);
    map['notification_id'] = Variable<String>(notificationId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['category'] = Variable<String>(category);
    map['type'] = Variable<String>(type);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['is_read'] = Variable<bool>(isRead);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || navigationRoute != null) {
      map['navigation_route'] = Variable<String>(navigationRoute);
    }
    if (!nullToAbsent || navigationData != null) {
      map['navigation_data'] = Variable<String>(navigationData);
    }
    if (!nullToAbsent || senderId != null) {
      map['sender_id'] = Variable<String>(senderId);
    }
    if (!nullToAbsent || senderName != null) {
      map['sender_name'] = Variable<String>(senderName);
    }
    if (!nullToAbsent || senderImageUrl != null) {
      map['sender_image_url'] = Variable<String>(senderImageUrl);
    }
    if (!nullToAbsent || actionData != null) {
      map['action_data'] = Variable<String>(actionData);
    }
    return map;
  }

  LocalNotificationsCompanion toCompanion(bool nullToAbsent) {
    return LocalNotificationsCompanion(
      isarId: Value(isarId),
      notificationId: Value(notificationId),
      title: Value(title),
      body: Value(body),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      category: Value(category),
      type: Value(type),
      timestamp: Value(timestamp),
      isRead: Value(isRead),
      isDeleted: Value(isDeleted),
      navigationRoute: navigationRoute == null && nullToAbsent
          ? const Value.absent()
          : Value(navigationRoute),
      navigationData: navigationData == null && nullToAbsent
          ? const Value.absent()
          : Value(navigationData),
      senderId: senderId == null && nullToAbsent
          ? const Value.absent()
          : Value(senderId),
      senderName: senderName == null && nullToAbsent
          ? const Value.absent()
          : Value(senderName),
      senderImageUrl: senderImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(senderImageUrl),
      actionData: actionData == null && nullToAbsent
          ? const Value.absent()
          : Value(actionData),
    );
  }

  factory LocalNotification.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalNotification(
      isarId: serializer.fromJson<int>(json['isarId']),
      notificationId: serializer.fromJson<String>(json['notificationId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      category: serializer.fromJson<String>(json['category']),
      type: serializer.fromJson<String>(json['type']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      navigationRoute: serializer.fromJson<String?>(json['navigationRoute']),
      navigationData: serializer.fromJson<String?>(json['navigationData']),
      senderId: serializer.fromJson<String?>(json['senderId']),
      senderName: serializer.fromJson<String?>(json['senderName']),
      senderImageUrl: serializer.fromJson<String?>(json['senderImageUrl']),
      actionData: serializer.fromJson<String?>(json['actionData']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isarId': serializer.toJson<int>(isarId),
      'notificationId': serializer.toJson<String>(notificationId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'category': serializer.toJson<String>(category),
      'type': serializer.toJson<String>(type),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'isRead': serializer.toJson<bool>(isRead),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'navigationRoute': serializer.toJson<String?>(navigationRoute),
      'navigationData': serializer.toJson<String?>(navigationData),
      'senderId': serializer.toJson<String?>(senderId),
      'senderName': serializer.toJson<String?>(senderName),
      'senderImageUrl': serializer.toJson<String?>(senderImageUrl),
      'actionData': serializer.toJson<String?>(actionData),
    };
  }

  LocalNotification copyWith(
          {int? isarId,
          String? notificationId,
          String? title,
          String? body,
          Value<String?> imageUrl = const Value.absent(),
          String? category,
          String? type,
          DateTime? timestamp,
          bool? isRead,
          bool? isDeleted,
          Value<String?> navigationRoute = const Value.absent(),
          Value<String?> navigationData = const Value.absent(),
          Value<String?> senderId = const Value.absent(),
          Value<String?> senderName = const Value.absent(),
          Value<String?> senderImageUrl = const Value.absent(),
          Value<String?> actionData = const Value.absent()}) =>
      LocalNotification(
        isarId: isarId ?? this.isarId,
        notificationId: notificationId ?? this.notificationId,
        title: title ?? this.title,
        body: body ?? this.body,
        imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
        category: category ?? this.category,
        type: type ?? this.type,
        timestamp: timestamp ?? this.timestamp,
        isRead: isRead ?? this.isRead,
        isDeleted: isDeleted ?? this.isDeleted,
        navigationRoute: navigationRoute.present
            ? navigationRoute.value
            : this.navigationRoute,
        navigationData:
            navigationData.present ? navigationData.value : this.navigationData,
        senderId: senderId.present ? senderId.value : this.senderId,
        senderName: senderName.present ? senderName.value : this.senderName,
        senderImageUrl:
            senderImageUrl.present ? senderImageUrl.value : this.senderImageUrl,
        actionData: actionData.present ? actionData.value : this.actionData,
      );
  LocalNotification copyWithCompanion(LocalNotificationsCompanion data) {
    return LocalNotification(
      isarId: data.isarId.present ? data.isarId.value : this.isarId,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      category: data.category.present ? data.category.value : this.category,
      type: data.type.present ? data.type.value : this.type,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      navigationRoute: data.navigationRoute.present
          ? data.navigationRoute.value
          : this.navigationRoute,
      navigationData: data.navigationData.present
          ? data.navigationData.value
          : this.navigationData,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      senderName:
          data.senderName.present ? data.senderName.value : this.senderName,
      senderImageUrl: data.senderImageUrl.present
          ? data.senderImageUrl.value
          : this.senderImageUrl,
      actionData:
          data.actionData.present ? data.actionData.value : this.actionData,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalNotification(')
          ..write('isarId: $isarId, ')
          ..write('notificationId: $notificationId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('timestamp: $timestamp, ')
          ..write('isRead: $isRead, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('navigationRoute: $navigationRoute, ')
          ..write('navigationData: $navigationData, ')
          ..write('senderId: $senderId, ')
          ..write('senderName: $senderName, ')
          ..write('senderImageUrl: $senderImageUrl, ')
          ..write('actionData: $actionData')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      isarId,
      notificationId,
      title,
      body,
      imageUrl,
      category,
      type,
      timestamp,
      isRead,
      isDeleted,
      navigationRoute,
      navigationData,
      senderId,
      senderName,
      senderImageUrl,
      actionData);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalNotification &&
          other.isarId == this.isarId &&
          other.notificationId == this.notificationId &&
          other.title == this.title &&
          other.body == this.body &&
          other.imageUrl == this.imageUrl &&
          other.category == this.category &&
          other.type == this.type &&
          other.timestamp == this.timestamp &&
          other.isRead == this.isRead &&
          other.isDeleted == this.isDeleted &&
          other.navigationRoute == this.navigationRoute &&
          other.navigationData == this.navigationData &&
          other.senderId == this.senderId &&
          other.senderName == this.senderName &&
          other.senderImageUrl == this.senderImageUrl &&
          other.actionData == this.actionData);
}

class LocalNotificationsCompanion extends UpdateCompanion<LocalNotification> {
  final Value<int> isarId;
  final Value<String> notificationId;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> imageUrl;
  final Value<String> category;
  final Value<String> type;
  final Value<DateTime> timestamp;
  final Value<bool> isRead;
  final Value<bool> isDeleted;
  final Value<String?> navigationRoute;
  final Value<String?> navigationData;
  final Value<String?> senderId;
  final Value<String?> senderName;
  final Value<String?> senderImageUrl;
  final Value<String?> actionData;
  const LocalNotificationsCompanion({
    this.isarId = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.category = const Value.absent(),
    this.type = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.isRead = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.navigationRoute = const Value.absent(),
    this.navigationData = const Value.absent(),
    this.senderId = const Value.absent(),
    this.senderName = const Value.absent(),
    this.senderImageUrl = const Value.absent(),
    this.actionData = const Value.absent(),
  });
  LocalNotificationsCompanion.insert({
    this.isarId = const Value.absent(),
    required String notificationId,
    required String title,
    required String body,
    this.imageUrl = const Value.absent(),
    required String category,
    required String type,
    required DateTime timestamp,
    this.isRead = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.navigationRoute = const Value.absent(),
    this.navigationData = const Value.absent(),
    this.senderId = const Value.absent(),
    this.senderName = const Value.absent(),
    this.senderImageUrl = const Value.absent(),
    this.actionData = const Value.absent(),
  })  : notificationId = Value(notificationId),
        title = Value(title),
        body = Value(body),
        category = Value(category),
        type = Value(type),
        timestamp = Value(timestamp);
  static Insertable<LocalNotification> custom({
    Expression<int>? isarId,
    Expression<String>? notificationId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? imageUrl,
    Expression<String>? category,
    Expression<String>? type,
    Expression<DateTime>? timestamp,
    Expression<bool>? isRead,
    Expression<bool>? isDeleted,
    Expression<String>? navigationRoute,
    Expression<String>? navigationData,
    Expression<String>? senderId,
    Expression<String>? senderName,
    Expression<String>? senderImageUrl,
    Expression<String>? actionData,
  }) {
    return RawValuesInsertable({
      if (isarId != null) 'isar_id': isarId,
      if (notificationId != null) 'notification_id': notificationId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (imageUrl != null) 'image_url': imageUrl,
      if (category != null) 'category': category,
      if (type != null) 'type': type,
      if (timestamp != null) 'timestamp': timestamp,
      if (isRead != null) 'is_read': isRead,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (navigationRoute != null) 'navigation_route': navigationRoute,
      if (navigationData != null) 'navigation_data': navigationData,
      if (senderId != null) 'sender_id': senderId,
      if (senderName != null) 'sender_name': senderName,
      if (senderImageUrl != null) 'sender_image_url': senderImageUrl,
      if (actionData != null) 'action_data': actionData,
    });
  }

  LocalNotificationsCompanion copyWith(
      {Value<int>? isarId,
      Value<String>? notificationId,
      Value<String>? title,
      Value<String>? body,
      Value<String?>? imageUrl,
      Value<String>? category,
      Value<String>? type,
      Value<DateTime>? timestamp,
      Value<bool>? isRead,
      Value<bool>? isDeleted,
      Value<String?>? navigationRoute,
      Value<String?>? navigationData,
      Value<String?>? senderId,
      Value<String?>? senderName,
      Value<String?>? senderImageUrl,
      Value<String?>? actionData}) {
    return LocalNotificationsCompanion(
      isarId: isarId ?? this.isarId,
      notificationId: notificationId ?? this.notificationId,
      title: title ?? this.title,
      body: body ?? this.body,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      isDeleted: isDeleted ?? this.isDeleted,
      navigationRoute: navigationRoute ?? this.navigationRoute,
      navigationData: navigationData ?? this.navigationData,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderImageUrl: senderImageUrl ?? this.senderImageUrl,
      actionData: actionData ?? this.actionData,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isarId.present) {
      map['isar_id'] = Variable<int>(isarId.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<String>(notificationId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (navigationRoute.present) {
      map['navigation_route'] = Variable<String>(navigationRoute.value);
    }
    if (navigationData.present) {
      map['navigation_data'] = Variable<String>(navigationData.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (senderImageUrl.present) {
      map['sender_image_url'] = Variable<String>(senderImageUrl.value);
    }
    if (actionData.present) {
      map['action_data'] = Variable<String>(actionData.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalNotificationsCompanion(')
          ..write('isarId: $isarId, ')
          ..write('notificationId: $notificationId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('timestamp: $timestamp, ')
          ..write('isRead: $isRead, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('navigationRoute: $navigationRoute, ')
          ..write('navigationData: $navigationData, ')
          ..write('senderId: $senderId, ')
          ..write('senderName: $senderName, ')
          ..write('senderImageUrl: $senderImageUrl, ')
          ..write('actionData: $actionData')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDriftDatabase extends GeneratedDatabase {
  _$AppDriftDatabase(QueryExecutor e) : super(e);
  $AppDriftDatabaseManager get managers => $AppDriftDatabaseManager(this);
  late final $LocalUserProfilesTable localUserProfiles =
      $LocalUserProfilesTable(this);
  late final $LocalStarredMessagesTable localStarredMessages =
      $LocalStarredMessagesTable(this);
  late final $LocalOutboxItemsTable localOutboxItems =
      $LocalOutboxItemsTable(this);
  late final $LocalAppSettingsTablesTable localAppSettingsTables =
      $LocalAppSettingsTablesTable(this);
  late final $LocalCallLogModelsTable localCallLogModels =
      $LocalCallLogModelsTable(this);
  late final $LocalChatParticipantsTable localChatParticipants =
      $LocalChatParticipantsTable(this);
  late final $LocalAuthUsersTable localAuthUsers = $LocalAuthUsersTable(this);
  late final $LocalSubscriptionPlansTable localSubscriptionPlans =
      $LocalSubscriptionPlansTable(this);
  late final $LocalDraftMessagesTable localDraftMessages =
      $LocalDraftMessagesTable(this);
  late final $LocalReferralModelsTable localReferralModels =
      $LocalReferralModelsTable(this);
  late final $LocalRewardLedgersTable localRewardLedgers =
      $LocalRewardLedgersTable(this);
  late final $LocalReferralSummariesTable localReferralSummaries =
      $LocalReferralSummariesTable(this);
  late final $LocalMessagesTable localMessages = $LocalMessagesTable(this);
  late final $LocalChatRoomsTable localChatRooms = $LocalChatRoomsTable(this);
  late final $LocalGroupChatRoomsTable localGroupChatRooms =
      $LocalGroupChatRoomsTable(this);
  late final $LocalGroupMessagesTable localGroupMessages =
      $LocalGroupMessagesTable(this);
  late final $LocalNotificationsTable localNotifications =
      $LocalNotificationsTable(this);
  late final LocalUserProfileDao localUserProfileDao =
      LocalUserProfileDao(this as AppDriftDatabase);
  late final LocalStarredMessagesDao localStarredMessagesDao =
      LocalStarredMessagesDao(this as AppDriftDatabase);
  late final LocalOutboxItemsDao localOutboxItemsDao =
      LocalOutboxItemsDao(this as AppDriftDatabase);
  late final LocalAppSettingsDao localAppSettingsDao =
      LocalAppSettingsDao(this as AppDriftDatabase);
  late final LocalCallLogsDao localCallLogsDao =
      LocalCallLogsDao(this as AppDriftDatabase);
  late final LocalChatParticipantsDao localChatParticipantsDao =
      LocalChatParticipantsDao(this as AppDriftDatabase);
  late final LocalAuthUsersDao localAuthUsersDao =
      LocalAuthUsersDao(this as AppDriftDatabase);
  late final LocalSubscriptionPlansDao localSubscriptionPlansDao =
      LocalSubscriptionPlansDao(this as AppDriftDatabase);
  late final LocalDraftMessagesDao localDraftMessagesDao =
      LocalDraftMessagesDao(this as AppDriftDatabase);
  late final LocalReferralModelsDao localReferralModelsDao =
      LocalReferralModelsDao(this as AppDriftDatabase);
  late final LocalRewardLedgersDao localRewardLedgersDao =
      LocalRewardLedgersDao(this as AppDriftDatabase);
  late final LocalReferralSummariesDao localReferralSummariesDao =
      LocalReferralSummariesDao(this as AppDriftDatabase);
  late final LocalMessagesDao localMessagesDao =
      LocalMessagesDao(this as AppDriftDatabase);
  late final LocalChatRoomsDao localChatRoomsDao =
      LocalChatRoomsDao(this as AppDriftDatabase);
  late final LocalGroupChatRoomsDao localGroupChatRoomsDao =
      LocalGroupChatRoomsDao(this as AppDriftDatabase);
  late final LocalGroupMessagesDao localGroupMessagesDao =
      LocalGroupMessagesDao(this as AppDriftDatabase);
  late final LocalNotificationsDao localNotificationsDao =
      LocalNotificationsDao(this as AppDriftDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        localUserProfiles,
        localStarredMessages,
        localOutboxItems,
        localAppSettingsTables,
        localCallLogModels,
        localChatParticipants,
        localAuthUsers,
        localSubscriptionPlans,
        localDraftMessages,
        localReferralModels,
        localRewardLedgers,
        localReferralSummaries,
        localMessages,
        localChatRooms,
        localGroupChatRooms,
        localGroupMessages,
        localNotifications
      ];
}

typedef $$LocalUserProfilesTableCreateCompanionBuilder
    = LocalUserProfilesCompanion Function({
  Value<int> isarId,
  required String userId,
  Value<String?> name,
  Value<String?> bio,
  Value<String?> avatarUrl,
  Value<bool> online,
  Value<DateTime?> lastSeen,
  Value<int> profileVersion,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastSyncedAt,
  Value<String?> username,
  Value<String?> status,
  Value<int?> points,
  Value<DateTime?> createdAt,
  Value<int?> messageCount,
  Value<int?> callMinutes,
  Value<String?> emailEncrypted,
  Value<String?> emailPrivacy,
  Value<bool?> emailIsVerified,
  Value<bool?> emailCanFind,
  Value<String?> phoneNumber,
  Value<String?> phoneDialCode,
  Value<bool?> phoneCanFind,
  Value<String?> fullName,
  Value<String?> namePrivacy,
  Value<String?> addressEncrypted,
  Value<String?> addressPrivacy,
  Value<String?> bioEncrypted,
  Value<String?> bioPrivacy,
  Value<String?> dobEncrypted,
  Value<String?> dobPrivacy,
  Value<String?> profileImageUrl,
  Value<String?> profileImageIv,
  Value<String?> profileImagePrivacy,
  Value<String?> profileImageLocalPath,
  Value<String?> gender,
  Value<bool?> subscriptionStatus,
  Value<String?> subscriptionPlanJson,
  Value<String?> contactRequestPermission,
  Value<bool?> mfaEnabled,
  Value<String?> mfaFactorsJson,
});
typedef $$LocalUserProfilesTableUpdateCompanionBuilder
    = LocalUserProfilesCompanion Function({
  Value<int> isarId,
  Value<String> userId,
  Value<String?> name,
  Value<String?> bio,
  Value<String?> avatarUrl,
  Value<bool> online,
  Value<DateTime?> lastSeen,
  Value<int> profileVersion,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastSyncedAt,
  Value<String?> username,
  Value<String?> status,
  Value<int?> points,
  Value<DateTime?> createdAt,
  Value<int?> messageCount,
  Value<int?> callMinutes,
  Value<String?> emailEncrypted,
  Value<String?> emailPrivacy,
  Value<bool?> emailIsVerified,
  Value<bool?> emailCanFind,
  Value<String?> phoneNumber,
  Value<String?> phoneDialCode,
  Value<bool?> phoneCanFind,
  Value<String?> fullName,
  Value<String?> namePrivacy,
  Value<String?> addressEncrypted,
  Value<String?> addressPrivacy,
  Value<String?> bioEncrypted,
  Value<String?> bioPrivacy,
  Value<String?> dobEncrypted,
  Value<String?> dobPrivacy,
  Value<String?> profileImageUrl,
  Value<String?> profileImageIv,
  Value<String?> profileImagePrivacy,
  Value<String?> profileImageLocalPath,
  Value<String?> gender,
  Value<bool?> subscriptionStatus,
  Value<String?> subscriptionPlanJson,
  Value<String?> contactRequestPermission,
  Value<bool?> mfaEnabled,
  Value<String?> mfaFactorsJson,
});

class $$LocalUserProfilesTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalUserProfilesTable> {
  $$LocalUserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatarUrl => $composableBuilder(
      column: $table.avatarUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get online => $composableBuilder(
      column: $table.online, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSeen => $composableBuilder(
      column: $table.lastSeen, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get profileVersion => $composableBuilder(
      column: $table.profileVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get username => $composableBuilder(
      column: $table.username, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get messageCount => $composableBuilder(
      column: $table.messageCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get callMinutes => $composableBuilder(
      column: $table.callMinutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get emailEncrypted => $composableBuilder(
      column: $table.emailEncrypted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get emailPrivacy => $composableBuilder(
      column: $table.emailPrivacy, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get emailIsVerified => $composableBuilder(
      column: $table.emailIsVerified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get emailCanFind => $composableBuilder(
      column: $table.emailCanFind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneDialCode => $composableBuilder(
      column: $table.phoneDialCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get phoneCanFind => $composableBuilder(
      column: $table.phoneCanFind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get namePrivacy => $composableBuilder(
      column: $table.namePrivacy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressEncrypted => $composableBuilder(
      column: $table.addressEncrypted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressPrivacy => $composableBuilder(
      column: $table.addressPrivacy,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bioEncrypted => $composableBuilder(
      column: $table.bioEncrypted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bioPrivacy => $composableBuilder(
      column: $table.bioPrivacy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dobEncrypted => $composableBuilder(
      column: $table.dobEncrypted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dobPrivacy => $composableBuilder(
      column: $table.dobPrivacy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get profileImageUrl => $composableBuilder(
      column: $table.profileImageUrl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get profileImageIv => $composableBuilder(
      column: $table.profileImageIv,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get profileImagePrivacy => $composableBuilder(
      column: $table.profileImagePrivacy,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get profileImageLocalPath => $composableBuilder(
      column: $table.profileImageLocalPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get subscriptionStatus => $composableBuilder(
      column: $table.subscriptionStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subscriptionPlanJson => $composableBuilder(
      column: $table.subscriptionPlanJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contactRequestPermission => $composableBuilder(
      column: $table.contactRequestPermission,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get mfaEnabled => $composableBuilder(
      column: $table.mfaEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mfaFactorsJson => $composableBuilder(
      column: $table.mfaFactorsJson,
      builder: (column) => ColumnFilters(column));
}

class $$LocalUserProfilesTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalUserProfilesTable> {
  $$LocalUserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
      column: $table.avatarUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get online => $composableBuilder(
      column: $table.online, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSeen => $composableBuilder(
      column: $table.lastSeen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get profileVersion => $composableBuilder(
      column: $table.profileVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get username => $composableBuilder(
      column: $table.username, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get messageCount => $composableBuilder(
      column: $table.messageCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get callMinutes => $composableBuilder(
      column: $table.callMinutes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get emailEncrypted => $composableBuilder(
      column: $table.emailEncrypted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get emailPrivacy => $composableBuilder(
      column: $table.emailPrivacy,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get emailIsVerified => $composableBuilder(
      column: $table.emailIsVerified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get emailCanFind => $composableBuilder(
      column: $table.emailCanFind,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneDialCode => $composableBuilder(
      column: $table.phoneDialCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get phoneCanFind => $composableBuilder(
      column: $table.phoneCanFind,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get namePrivacy => $composableBuilder(
      column: $table.namePrivacy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressEncrypted => $composableBuilder(
      column: $table.addressEncrypted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressPrivacy => $composableBuilder(
      column: $table.addressPrivacy,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bioEncrypted => $composableBuilder(
      column: $table.bioEncrypted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bioPrivacy => $composableBuilder(
      column: $table.bioPrivacy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dobEncrypted => $composableBuilder(
      column: $table.dobEncrypted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dobPrivacy => $composableBuilder(
      column: $table.dobPrivacy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get profileImageUrl => $composableBuilder(
      column: $table.profileImageUrl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get profileImageIv => $composableBuilder(
      column: $table.profileImageIv,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get profileImagePrivacy => $composableBuilder(
      column: $table.profileImagePrivacy,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get profileImageLocalPath => $composableBuilder(
      column: $table.profileImageLocalPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get subscriptionStatus => $composableBuilder(
      column: $table.subscriptionStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subscriptionPlanJson => $composableBuilder(
      column: $table.subscriptionPlanJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contactRequestPermission => $composableBuilder(
      column: $table.contactRequestPermission,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get mfaEnabled => $composableBuilder(
      column: $table.mfaEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mfaFactorsJson => $composableBuilder(
      column: $table.mfaFactorsJson,
      builder: (column) => ColumnOrderings(column));
}

class $$LocalUserProfilesTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalUserProfilesTable> {
  $$LocalUserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<bool> get online =>
      $composableBuilder(column: $table.online, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<int> get profileVersion => $composableBuilder(
      column: $table.profileVersion, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get messageCount => $composableBuilder(
      column: $table.messageCount, builder: (column) => column);

  GeneratedColumn<int> get callMinutes => $composableBuilder(
      column: $table.callMinutes, builder: (column) => column);

  GeneratedColumn<String> get emailEncrypted => $composableBuilder(
      column: $table.emailEncrypted, builder: (column) => column);

  GeneratedColumn<String> get emailPrivacy => $composableBuilder(
      column: $table.emailPrivacy, builder: (column) => column);

  GeneratedColumn<bool> get emailIsVerified => $composableBuilder(
      column: $table.emailIsVerified, builder: (column) => column);

  GeneratedColumn<bool> get emailCanFind => $composableBuilder(
      column: $table.emailCanFind, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => column);

  GeneratedColumn<String> get phoneDialCode => $composableBuilder(
      column: $table.phoneDialCode, builder: (column) => column);

  GeneratedColumn<bool> get phoneCanFind => $composableBuilder(
      column: $table.phoneCanFind, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get namePrivacy => $composableBuilder(
      column: $table.namePrivacy, builder: (column) => column);

  GeneratedColumn<String> get addressEncrypted => $composableBuilder(
      column: $table.addressEncrypted, builder: (column) => column);

  GeneratedColumn<String> get addressPrivacy => $composableBuilder(
      column: $table.addressPrivacy, builder: (column) => column);

  GeneratedColumn<String> get bioEncrypted => $composableBuilder(
      column: $table.bioEncrypted, builder: (column) => column);

  GeneratedColumn<String> get bioPrivacy => $composableBuilder(
      column: $table.bioPrivacy, builder: (column) => column);

  GeneratedColumn<String> get dobEncrypted => $composableBuilder(
      column: $table.dobEncrypted, builder: (column) => column);

  GeneratedColumn<String> get dobPrivacy => $composableBuilder(
      column: $table.dobPrivacy, builder: (column) => column);

  GeneratedColumn<String> get profileImageUrl => $composableBuilder(
      column: $table.profileImageUrl, builder: (column) => column);

  GeneratedColumn<String> get profileImageIv => $composableBuilder(
      column: $table.profileImageIv, builder: (column) => column);

  GeneratedColumn<String> get profileImagePrivacy => $composableBuilder(
      column: $table.profileImagePrivacy, builder: (column) => column);

  GeneratedColumn<String> get profileImageLocalPath => $composableBuilder(
      column: $table.profileImageLocalPath, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<bool> get subscriptionStatus => $composableBuilder(
      column: $table.subscriptionStatus, builder: (column) => column);

  GeneratedColumn<String> get subscriptionPlanJson => $composableBuilder(
      column: $table.subscriptionPlanJson, builder: (column) => column);

  GeneratedColumn<String> get contactRequestPermission => $composableBuilder(
      column: $table.contactRequestPermission, builder: (column) => column);

  GeneratedColumn<bool> get mfaEnabled => $composableBuilder(
      column: $table.mfaEnabled, builder: (column) => column);

  GeneratedColumn<String> get mfaFactorsJson => $composableBuilder(
      column: $table.mfaFactorsJson, builder: (column) => column);
}

class $$LocalUserProfilesTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalUserProfilesTable,
    LocalUserProfile,
    $$LocalUserProfilesTableFilterComposer,
    $$LocalUserProfilesTableOrderingComposer,
    $$LocalUserProfilesTableAnnotationComposer,
    $$LocalUserProfilesTableCreateCompanionBuilder,
    $$LocalUserProfilesTableUpdateCompanionBuilder,
    (
      LocalUserProfile,
      BaseReferences<_$AppDriftDatabase, $LocalUserProfilesTable,
          LocalUserProfile>
    ),
    LocalUserProfile,
    PrefetchHooks Function()> {
  $$LocalUserProfilesTableTableManager(
      _$AppDriftDatabase db, $LocalUserProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalUserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalUserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalUserProfilesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<String?> bio = const Value.absent(),
            Value<String?> avatarUrl = const Value.absent(),
            Value<bool> online = const Value.absent(),
            Value<DateTime?> lastSeen = const Value.absent(),
            Value<int> profileVersion = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<String?> username = const Value.absent(),
            Value<String?> status = const Value.absent(),
            Value<int?> points = const Value.absent(),
            Value<DateTime?> createdAt = const Value.absent(),
            Value<int?> messageCount = const Value.absent(),
            Value<int?> callMinutes = const Value.absent(),
            Value<String?> emailEncrypted = const Value.absent(),
            Value<String?> emailPrivacy = const Value.absent(),
            Value<bool?> emailIsVerified = const Value.absent(),
            Value<bool?> emailCanFind = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String?> phoneDialCode = const Value.absent(),
            Value<bool?> phoneCanFind = const Value.absent(),
            Value<String?> fullName = const Value.absent(),
            Value<String?> namePrivacy = const Value.absent(),
            Value<String?> addressEncrypted = const Value.absent(),
            Value<String?> addressPrivacy = const Value.absent(),
            Value<String?> bioEncrypted = const Value.absent(),
            Value<String?> bioPrivacy = const Value.absent(),
            Value<String?> dobEncrypted = const Value.absent(),
            Value<String?> dobPrivacy = const Value.absent(),
            Value<String?> profileImageUrl = const Value.absent(),
            Value<String?> profileImageIv = const Value.absent(),
            Value<String?> profileImagePrivacy = const Value.absent(),
            Value<String?> profileImageLocalPath = const Value.absent(),
            Value<String?> gender = const Value.absent(),
            Value<bool?> subscriptionStatus = const Value.absent(),
            Value<String?> subscriptionPlanJson = const Value.absent(),
            Value<String?> contactRequestPermission = const Value.absent(),
            Value<bool?> mfaEnabled = const Value.absent(),
            Value<String?> mfaFactorsJson = const Value.absent(),
          }) =>
              LocalUserProfilesCompanion(
            isarId: isarId,
            userId: userId,
            name: name,
            bio: bio,
            avatarUrl: avatarUrl,
            online: online,
            lastSeen: lastSeen,
            profileVersion: profileVersion,
            updatedAt: updatedAt,
            lastSyncedAt: lastSyncedAt,
            username: username,
            status: status,
            points: points,
            createdAt: createdAt,
            messageCount: messageCount,
            callMinutes: callMinutes,
            emailEncrypted: emailEncrypted,
            emailPrivacy: emailPrivacy,
            emailIsVerified: emailIsVerified,
            emailCanFind: emailCanFind,
            phoneNumber: phoneNumber,
            phoneDialCode: phoneDialCode,
            phoneCanFind: phoneCanFind,
            fullName: fullName,
            namePrivacy: namePrivacy,
            addressEncrypted: addressEncrypted,
            addressPrivacy: addressPrivacy,
            bioEncrypted: bioEncrypted,
            bioPrivacy: bioPrivacy,
            dobEncrypted: dobEncrypted,
            dobPrivacy: dobPrivacy,
            profileImageUrl: profileImageUrl,
            profileImageIv: profileImageIv,
            profileImagePrivacy: profileImagePrivacy,
            profileImageLocalPath: profileImageLocalPath,
            gender: gender,
            subscriptionStatus: subscriptionStatus,
            subscriptionPlanJson: subscriptionPlanJson,
            contactRequestPermission: contactRequestPermission,
            mfaEnabled: mfaEnabled,
            mfaFactorsJson: mfaFactorsJson,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String userId,
            Value<String?> name = const Value.absent(),
            Value<String?> bio = const Value.absent(),
            Value<String?> avatarUrl = const Value.absent(),
            Value<bool> online = const Value.absent(),
            Value<DateTime?> lastSeen = const Value.absent(),
            Value<int> profileVersion = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<String?> username = const Value.absent(),
            Value<String?> status = const Value.absent(),
            Value<int?> points = const Value.absent(),
            Value<DateTime?> createdAt = const Value.absent(),
            Value<int?> messageCount = const Value.absent(),
            Value<int?> callMinutes = const Value.absent(),
            Value<String?> emailEncrypted = const Value.absent(),
            Value<String?> emailPrivacy = const Value.absent(),
            Value<bool?> emailIsVerified = const Value.absent(),
            Value<bool?> emailCanFind = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String?> phoneDialCode = const Value.absent(),
            Value<bool?> phoneCanFind = const Value.absent(),
            Value<String?> fullName = const Value.absent(),
            Value<String?> namePrivacy = const Value.absent(),
            Value<String?> addressEncrypted = const Value.absent(),
            Value<String?> addressPrivacy = const Value.absent(),
            Value<String?> bioEncrypted = const Value.absent(),
            Value<String?> bioPrivacy = const Value.absent(),
            Value<String?> dobEncrypted = const Value.absent(),
            Value<String?> dobPrivacy = const Value.absent(),
            Value<String?> profileImageUrl = const Value.absent(),
            Value<String?> profileImageIv = const Value.absent(),
            Value<String?> profileImagePrivacy = const Value.absent(),
            Value<String?> profileImageLocalPath = const Value.absent(),
            Value<String?> gender = const Value.absent(),
            Value<bool?> subscriptionStatus = const Value.absent(),
            Value<String?> subscriptionPlanJson = const Value.absent(),
            Value<String?> contactRequestPermission = const Value.absent(),
            Value<bool?> mfaEnabled = const Value.absent(),
            Value<String?> mfaFactorsJson = const Value.absent(),
          }) =>
              LocalUserProfilesCompanion.insert(
            isarId: isarId,
            userId: userId,
            name: name,
            bio: bio,
            avatarUrl: avatarUrl,
            online: online,
            lastSeen: lastSeen,
            profileVersion: profileVersion,
            updatedAt: updatedAt,
            lastSyncedAt: lastSyncedAt,
            username: username,
            status: status,
            points: points,
            createdAt: createdAt,
            messageCount: messageCount,
            callMinutes: callMinutes,
            emailEncrypted: emailEncrypted,
            emailPrivacy: emailPrivacy,
            emailIsVerified: emailIsVerified,
            emailCanFind: emailCanFind,
            phoneNumber: phoneNumber,
            phoneDialCode: phoneDialCode,
            phoneCanFind: phoneCanFind,
            fullName: fullName,
            namePrivacy: namePrivacy,
            addressEncrypted: addressEncrypted,
            addressPrivacy: addressPrivacy,
            bioEncrypted: bioEncrypted,
            bioPrivacy: bioPrivacy,
            dobEncrypted: dobEncrypted,
            dobPrivacy: dobPrivacy,
            profileImageUrl: profileImageUrl,
            profileImageIv: profileImageIv,
            profileImagePrivacy: profileImagePrivacy,
            profileImageLocalPath: profileImageLocalPath,
            gender: gender,
            subscriptionStatus: subscriptionStatus,
            subscriptionPlanJson: subscriptionPlanJson,
            contactRequestPermission: contactRequestPermission,
            mfaEnabled: mfaEnabled,
            mfaFactorsJson: mfaFactorsJson,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalUserProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalUserProfilesTable,
    LocalUserProfile,
    $$LocalUserProfilesTableFilterComposer,
    $$LocalUserProfilesTableOrderingComposer,
    $$LocalUserProfilesTableAnnotationComposer,
    $$LocalUserProfilesTableCreateCompanionBuilder,
    $$LocalUserProfilesTableUpdateCompanionBuilder,
    (
      LocalUserProfile,
      BaseReferences<_$AppDriftDatabase, $LocalUserProfilesTable,
          LocalUserProfile>
    ),
    LocalUserProfile,
    PrefetchHooks Function()>;
typedef $$LocalStarredMessagesTableCreateCompanionBuilder
    = LocalStarredMessagesCompanion Function({
  Value<int> isarId,
  required String userId,
  required String chatRoomId,
  required String messageId,
  required bool isGroup,
  required int starredAt,
  required String compositeKey,
});
typedef $$LocalStarredMessagesTableUpdateCompanionBuilder
    = LocalStarredMessagesCompanion Function({
  Value<int> isarId,
  Value<String> userId,
  Value<String> chatRoomId,
  Value<String> messageId,
  Value<bool> isGroup,
  Value<int> starredAt,
  Value<String> compositeKey,
});

class $$LocalStarredMessagesTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalStarredMessagesTable> {
  $$LocalStarredMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get messageId => $composableBuilder(
      column: $table.messageId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGroup => $composableBuilder(
      column: $table.isGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get starredAt => $composableBuilder(
      column: $table.starredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get compositeKey => $composableBuilder(
      column: $table.compositeKey, builder: (column) => ColumnFilters(column));
}

class $$LocalStarredMessagesTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalStarredMessagesTable> {
  $$LocalStarredMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get messageId => $composableBuilder(
      column: $table.messageId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGroup => $composableBuilder(
      column: $table.isGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get starredAt => $composableBuilder(
      column: $table.starredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get compositeKey => $composableBuilder(
      column: $table.compositeKey,
      builder: (column) => ColumnOrderings(column));
}

class $$LocalStarredMessagesTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalStarredMessagesTable> {
  $$LocalStarredMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<bool> get isGroup =>
      $composableBuilder(column: $table.isGroup, builder: (column) => column);

  GeneratedColumn<int> get starredAt =>
      $composableBuilder(column: $table.starredAt, builder: (column) => column);

  GeneratedColumn<String> get compositeKey => $composableBuilder(
      column: $table.compositeKey, builder: (column) => column);
}

class $$LocalStarredMessagesTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalStarredMessagesTable,
    LocalStarredMessage,
    $$LocalStarredMessagesTableFilterComposer,
    $$LocalStarredMessagesTableOrderingComposer,
    $$LocalStarredMessagesTableAnnotationComposer,
    $$LocalStarredMessagesTableCreateCompanionBuilder,
    $$LocalStarredMessagesTableUpdateCompanionBuilder,
    (
      LocalStarredMessage,
      BaseReferences<_$AppDriftDatabase, $LocalStarredMessagesTable,
          LocalStarredMessage>
    ),
    LocalStarredMessage,
    PrefetchHooks Function()> {
  $$LocalStarredMessagesTableTableManager(
      _$AppDriftDatabase db, $LocalStarredMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalStarredMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalStarredMessagesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalStarredMessagesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> chatRoomId = const Value.absent(),
            Value<String> messageId = const Value.absent(),
            Value<bool> isGroup = const Value.absent(),
            Value<int> starredAt = const Value.absent(),
            Value<String> compositeKey = const Value.absent(),
          }) =>
              LocalStarredMessagesCompanion(
            isarId: isarId,
            userId: userId,
            chatRoomId: chatRoomId,
            messageId: messageId,
            isGroup: isGroup,
            starredAt: starredAt,
            compositeKey: compositeKey,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String userId,
            required String chatRoomId,
            required String messageId,
            required bool isGroup,
            required int starredAt,
            required String compositeKey,
          }) =>
              LocalStarredMessagesCompanion.insert(
            isarId: isarId,
            userId: userId,
            chatRoomId: chatRoomId,
            messageId: messageId,
            isGroup: isGroup,
            starredAt: starredAt,
            compositeKey: compositeKey,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalStarredMessagesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDriftDatabase,
        $LocalStarredMessagesTable,
        LocalStarredMessage,
        $$LocalStarredMessagesTableFilterComposer,
        $$LocalStarredMessagesTableOrderingComposer,
        $$LocalStarredMessagesTableAnnotationComposer,
        $$LocalStarredMessagesTableCreateCompanionBuilder,
        $$LocalStarredMessagesTableUpdateCompanionBuilder,
        (
          LocalStarredMessage,
          BaseReferences<_$AppDriftDatabase, $LocalStarredMessagesTable,
              LocalStarredMessage>
        ),
        LocalStarredMessage,
        PrefetchHooks Function()>;
typedef $$LocalOutboxItemsTableCreateCompanionBuilder
    = LocalOutboxItemsCompanion Function({
  Value<int> isarId,
  required String entityType,
  Value<String?> entityId,
  required String payloadJson,
  Value<int> attemptCount,
  Value<DateTime> createdAt,
  Value<DateTime?> lastAttemptAt,
  Value<String?> lastError,
  Value<String?> preChangeSnapshotJson,
  Value<int> priority,
  Value<int> maxAttempts,
  Value<DateTime?> giveUpAt,
});
typedef $$LocalOutboxItemsTableUpdateCompanionBuilder
    = LocalOutboxItemsCompanion Function({
  Value<int> isarId,
  Value<String> entityType,
  Value<String?> entityId,
  Value<String> payloadJson,
  Value<int> attemptCount,
  Value<DateTime> createdAt,
  Value<DateTime?> lastAttemptAt,
  Value<String?> lastError,
  Value<String?> preChangeSnapshotJson,
  Value<int> priority,
  Value<int> maxAttempts,
  Value<DateTime?> giveUpAt,
});

class $$LocalOutboxItemsTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalOutboxItemsTable> {
  $$LocalOutboxItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get preChangeSnapshotJson => $composableBuilder(
      column: $table.preChangeSnapshotJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxAttempts => $composableBuilder(
      column: $table.maxAttempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get giveUpAt => $composableBuilder(
      column: $table.giveUpAt, builder: (column) => ColumnFilters(column));
}

class $$LocalOutboxItemsTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalOutboxItemsTable> {
  $$LocalOutboxItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get preChangeSnapshotJson => $composableBuilder(
      column: $table.preChangeSnapshotJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxAttempts => $composableBuilder(
      column: $table.maxAttempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get giveUpAt => $composableBuilder(
      column: $table.giveUpAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalOutboxItemsTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalOutboxItemsTable> {
  $$LocalOutboxItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get preChangeSnapshotJson => $composableBuilder(
      column: $table.preChangeSnapshotJson, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get maxAttempts => $composableBuilder(
      column: $table.maxAttempts, builder: (column) => column);

  GeneratedColumn<DateTime> get giveUpAt =>
      $composableBuilder(column: $table.giveUpAt, builder: (column) => column);
}

class $$LocalOutboxItemsTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalOutboxItemsTable,
    LocalOutboxItem,
    $$LocalOutboxItemsTableFilterComposer,
    $$LocalOutboxItemsTableOrderingComposer,
    $$LocalOutboxItemsTableAnnotationComposer,
    $$LocalOutboxItemsTableCreateCompanionBuilder,
    $$LocalOutboxItemsTableUpdateCompanionBuilder,
    (
      LocalOutboxItem,
      BaseReferences<_$AppDriftDatabase, $LocalOutboxItemsTable,
          LocalOutboxItem>
    ),
    LocalOutboxItem,
    PrefetchHooks Function()> {
  $$LocalOutboxItemsTableTableManager(
      _$AppDriftDatabase db, $LocalOutboxItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalOutboxItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalOutboxItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalOutboxItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String?> entityId = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<int> attemptCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> lastAttemptAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> preChangeSnapshotJson = const Value.absent(),
            Value<int> priority = const Value.absent(),
            Value<int> maxAttempts = const Value.absent(),
            Value<DateTime?> giveUpAt = const Value.absent(),
          }) =>
              LocalOutboxItemsCompanion(
            isarId: isarId,
            entityType: entityType,
            entityId: entityId,
            payloadJson: payloadJson,
            attemptCount: attemptCount,
            createdAt: createdAt,
            lastAttemptAt: lastAttemptAt,
            lastError: lastError,
            preChangeSnapshotJson: preChangeSnapshotJson,
            priority: priority,
            maxAttempts: maxAttempts,
            giveUpAt: giveUpAt,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String entityType,
            Value<String?> entityId = const Value.absent(),
            required String payloadJson,
            Value<int> attemptCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> lastAttemptAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> preChangeSnapshotJson = const Value.absent(),
            Value<int> priority = const Value.absent(),
            Value<int> maxAttempts = const Value.absent(),
            Value<DateTime?> giveUpAt = const Value.absent(),
          }) =>
              LocalOutboxItemsCompanion.insert(
            isarId: isarId,
            entityType: entityType,
            entityId: entityId,
            payloadJson: payloadJson,
            attemptCount: attemptCount,
            createdAt: createdAt,
            lastAttemptAt: lastAttemptAt,
            lastError: lastError,
            preChangeSnapshotJson: preChangeSnapshotJson,
            priority: priority,
            maxAttempts: maxAttempts,
            giveUpAt: giveUpAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalOutboxItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalOutboxItemsTable,
    LocalOutboxItem,
    $$LocalOutboxItemsTableFilterComposer,
    $$LocalOutboxItemsTableOrderingComposer,
    $$LocalOutboxItemsTableAnnotationComposer,
    $$LocalOutboxItemsTableCreateCompanionBuilder,
    $$LocalOutboxItemsTableUpdateCompanionBuilder,
    (
      LocalOutboxItem,
      BaseReferences<_$AppDriftDatabase, $LocalOutboxItemsTable,
          LocalOutboxItem>
    ),
    LocalOutboxItem,
    PrefetchHooks Function()>;
typedef $$LocalAppSettingsTablesTableCreateCompanionBuilder
    = LocalAppSettingsTablesCompanion Function({
  Value<int> isarId,
  required String userId,
  Value<bool> notificationsEnabled,
  Value<bool> messagePreviews,
  Value<bool> callNotifications,
  Value<bool> showLastSeen,
  Value<bool> showProfilePhoto,
  Value<bool> showStatus,
  Value<double> chatFontSize,
  Value<String> wallpaper,
  Value<int> version,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastSyncedAt,
});
typedef $$LocalAppSettingsTablesTableUpdateCompanionBuilder
    = LocalAppSettingsTablesCompanion Function({
  Value<int> isarId,
  Value<String> userId,
  Value<bool> notificationsEnabled,
  Value<bool> messagePreviews,
  Value<bool> callNotifications,
  Value<bool> showLastSeen,
  Value<bool> showProfilePhoto,
  Value<bool> showStatus,
  Value<double> chatFontSize,
  Value<String> wallpaper,
  Value<int> version,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastSyncedAt,
});

class $$LocalAppSettingsTablesTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalAppSettingsTablesTable> {
  $$LocalAppSettingsTablesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get messagePreviews => $composableBuilder(
      column: $table.messagePreviews,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get callNotifications => $composableBuilder(
      column: $table.callNotifications,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get showLastSeen => $composableBuilder(
      column: $table.showLastSeen, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get showProfilePhoto => $composableBuilder(
      column: $table.showProfilePhoto,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get showStatus => $composableBuilder(
      column: $table.showStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get chatFontSize => $composableBuilder(
      column: $table.chatFontSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wallpaper => $composableBuilder(
      column: $table.wallpaper, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalAppSettingsTablesTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalAppSettingsTablesTable> {
  $$LocalAppSettingsTablesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get messagePreviews => $composableBuilder(
      column: $table.messagePreviews,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get callNotifications => $composableBuilder(
      column: $table.callNotifications,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get showLastSeen => $composableBuilder(
      column: $table.showLastSeen,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get showProfilePhoto => $composableBuilder(
      column: $table.showProfilePhoto,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get showStatus => $composableBuilder(
      column: $table.showStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get chatFontSize => $composableBuilder(
      column: $table.chatFontSize,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wallpaper => $composableBuilder(
      column: $table.wallpaper, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$LocalAppSettingsTablesTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalAppSettingsTablesTable> {
  $$LocalAppSettingsTablesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled, builder: (column) => column);

  GeneratedColumn<bool> get messagePreviews => $composableBuilder(
      column: $table.messagePreviews, builder: (column) => column);

  GeneratedColumn<bool> get callNotifications => $composableBuilder(
      column: $table.callNotifications, builder: (column) => column);

  GeneratedColumn<bool> get showLastSeen => $composableBuilder(
      column: $table.showLastSeen, builder: (column) => column);

  GeneratedColumn<bool> get showProfilePhoto => $composableBuilder(
      column: $table.showProfilePhoto, builder: (column) => column);

  GeneratedColumn<bool> get showStatus => $composableBuilder(
      column: $table.showStatus, builder: (column) => column);

  GeneratedColumn<double> get chatFontSize => $composableBuilder(
      column: $table.chatFontSize, builder: (column) => column);

  GeneratedColumn<String> get wallpaper =>
      $composableBuilder(column: $table.wallpaper, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);
}

class $$LocalAppSettingsTablesTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalAppSettingsTablesTable,
    LocalAppSettingsTable,
    $$LocalAppSettingsTablesTableFilterComposer,
    $$LocalAppSettingsTablesTableOrderingComposer,
    $$LocalAppSettingsTablesTableAnnotationComposer,
    $$LocalAppSettingsTablesTableCreateCompanionBuilder,
    $$LocalAppSettingsTablesTableUpdateCompanionBuilder,
    (
      LocalAppSettingsTable,
      BaseReferences<_$AppDriftDatabase, $LocalAppSettingsTablesTable,
          LocalAppSettingsTable>
    ),
    LocalAppSettingsTable,
    PrefetchHooks Function()> {
  $$LocalAppSettingsTablesTableTableManager(
      _$AppDriftDatabase db, $LocalAppSettingsTablesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAppSettingsTablesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAppSettingsTablesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAppSettingsTablesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<bool> notificationsEnabled = const Value.absent(),
            Value<bool> messagePreviews = const Value.absent(),
            Value<bool> callNotifications = const Value.absent(),
            Value<bool> showLastSeen = const Value.absent(),
            Value<bool> showProfilePhoto = const Value.absent(),
            Value<bool> showStatus = const Value.absent(),
            Value<double> chatFontSize = const Value.absent(),
            Value<String> wallpaper = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
          }) =>
              LocalAppSettingsTablesCompanion(
            isarId: isarId,
            userId: userId,
            notificationsEnabled: notificationsEnabled,
            messagePreviews: messagePreviews,
            callNotifications: callNotifications,
            showLastSeen: showLastSeen,
            showProfilePhoto: showProfilePhoto,
            showStatus: showStatus,
            chatFontSize: chatFontSize,
            wallpaper: wallpaper,
            version: version,
            updatedAt: updatedAt,
            lastSyncedAt: lastSyncedAt,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String userId,
            Value<bool> notificationsEnabled = const Value.absent(),
            Value<bool> messagePreviews = const Value.absent(),
            Value<bool> callNotifications = const Value.absent(),
            Value<bool> showLastSeen = const Value.absent(),
            Value<bool> showProfilePhoto = const Value.absent(),
            Value<bool> showStatus = const Value.absent(),
            Value<double> chatFontSize = const Value.absent(),
            Value<String> wallpaper = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
          }) =>
              LocalAppSettingsTablesCompanion.insert(
            isarId: isarId,
            userId: userId,
            notificationsEnabled: notificationsEnabled,
            messagePreviews: messagePreviews,
            callNotifications: callNotifications,
            showLastSeen: showLastSeen,
            showProfilePhoto: showProfilePhoto,
            showStatus: showStatus,
            chatFontSize: chatFontSize,
            wallpaper: wallpaper,
            version: version,
            updatedAt: updatedAt,
            lastSyncedAt: lastSyncedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalAppSettingsTablesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDriftDatabase,
        $LocalAppSettingsTablesTable,
        LocalAppSettingsTable,
        $$LocalAppSettingsTablesTableFilterComposer,
        $$LocalAppSettingsTablesTableOrderingComposer,
        $$LocalAppSettingsTablesTableAnnotationComposer,
        $$LocalAppSettingsTablesTableCreateCompanionBuilder,
        $$LocalAppSettingsTablesTableUpdateCompanionBuilder,
        (
          LocalAppSettingsTable,
          BaseReferences<_$AppDriftDatabase, $LocalAppSettingsTablesTable,
              LocalAppSettingsTable>
        ),
        LocalAppSettingsTable,
        PrefetchHooks Function()>;
typedef $$LocalCallLogModelsTableCreateCompanionBuilder
    = LocalCallLogModelsCompanion Function({
  Value<int> isarId,
  required String callId,
  required String ownerId,
  Value<String?> callerId,
  Value<String?> calleeId,
  required bool isOutgoing,
  required DateTime timestamp,
  required DateTime updatedAt,
  Value<int?> durationSeconds,
  required String status,
  required String callType,
  Value<bool> isGroup,
  Value<String?> contactId,
  Value<bool> synced,
});
typedef $$LocalCallLogModelsTableUpdateCompanionBuilder
    = LocalCallLogModelsCompanion Function({
  Value<int> isarId,
  Value<String> callId,
  Value<String> ownerId,
  Value<String?> callerId,
  Value<String?> calleeId,
  Value<bool> isOutgoing,
  Value<DateTime> timestamp,
  Value<DateTime> updatedAt,
  Value<int?> durationSeconds,
  Value<String> status,
  Value<String> callType,
  Value<bool> isGroup,
  Value<String?> contactId,
  Value<bool> synced,
});

class $$LocalCallLogModelsTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalCallLogModelsTable> {
  $$LocalCallLogModelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get callId => $composableBuilder(
      column: $table.callId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get callerId => $composableBuilder(
      column: $table.callerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get calleeId => $composableBuilder(
      column: $table.calleeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isOutgoing => $composableBuilder(
      column: $table.isOutgoing, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get callType => $composableBuilder(
      column: $table.callType, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGroup => $composableBuilder(
      column: $table.isGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contactId => $composableBuilder(
      column: $table.contactId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnFilters(column));
}

class $$LocalCallLogModelsTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalCallLogModelsTable> {
  $$LocalCallLogModelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get callId => $composableBuilder(
      column: $table.callId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get callerId => $composableBuilder(
      column: $table.callerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get calleeId => $composableBuilder(
      column: $table.calleeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isOutgoing => $composableBuilder(
      column: $table.isOutgoing, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get callType => $composableBuilder(
      column: $table.callType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGroup => $composableBuilder(
      column: $table.isGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contactId => $composableBuilder(
      column: $table.contactId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnOrderings(column));
}

class $$LocalCallLogModelsTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalCallLogModelsTable> {
  $$LocalCallLogModelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get callId =>
      $composableBuilder(column: $table.callId, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get callerId =>
      $composableBuilder(column: $table.callerId, builder: (column) => column);

  GeneratedColumn<String> get calleeId =>
      $composableBuilder(column: $table.calleeId, builder: (column) => column);

  GeneratedColumn<bool> get isOutgoing => $composableBuilder(
      column: $table.isOutgoing, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get callType =>
      $composableBuilder(column: $table.callType, builder: (column) => column);

  GeneratedColumn<bool> get isGroup =>
      $composableBuilder(column: $table.isGroup, builder: (column) => column);

  GeneratedColumn<String> get contactId =>
      $composableBuilder(column: $table.contactId, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$LocalCallLogModelsTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalCallLogModelsTable,
    LocalCallLogModel,
    $$LocalCallLogModelsTableFilterComposer,
    $$LocalCallLogModelsTableOrderingComposer,
    $$LocalCallLogModelsTableAnnotationComposer,
    $$LocalCallLogModelsTableCreateCompanionBuilder,
    $$LocalCallLogModelsTableUpdateCompanionBuilder,
    (
      LocalCallLogModel,
      BaseReferences<_$AppDriftDatabase, $LocalCallLogModelsTable,
          LocalCallLogModel>
    ),
    LocalCallLogModel,
    PrefetchHooks Function()> {
  $$LocalCallLogModelsTableTableManager(
      _$AppDriftDatabase db, $LocalCallLogModelsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCallLogModelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCallLogModelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalCallLogModelsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> callId = const Value.absent(),
            Value<String> ownerId = const Value.absent(),
            Value<String?> callerId = const Value.absent(),
            Value<String?> calleeId = const Value.absent(),
            Value<bool> isOutgoing = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int?> durationSeconds = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> callType = const Value.absent(),
            Value<bool> isGroup = const Value.absent(),
            Value<String?> contactId = const Value.absent(),
            Value<bool> synced = const Value.absent(),
          }) =>
              LocalCallLogModelsCompanion(
            isarId: isarId,
            callId: callId,
            ownerId: ownerId,
            callerId: callerId,
            calleeId: calleeId,
            isOutgoing: isOutgoing,
            timestamp: timestamp,
            updatedAt: updatedAt,
            durationSeconds: durationSeconds,
            status: status,
            callType: callType,
            isGroup: isGroup,
            contactId: contactId,
            synced: synced,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String callId,
            required String ownerId,
            Value<String?> callerId = const Value.absent(),
            Value<String?> calleeId = const Value.absent(),
            required bool isOutgoing,
            required DateTime timestamp,
            required DateTime updatedAt,
            Value<int?> durationSeconds = const Value.absent(),
            required String status,
            required String callType,
            Value<bool> isGroup = const Value.absent(),
            Value<String?> contactId = const Value.absent(),
            Value<bool> synced = const Value.absent(),
          }) =>
              LocalCallLogModelsCompanion.insert(
            isarId: isarId,
            callId: callId,
            ownerId: ownerId,
            callerId: callerId,
            calleeId: calleeId,
            isOutgoing: isOutgoing,
            timestamp: timestamp,
            updatedAt: updatedAt,
            durationSeconds: durationSeconds,
            status: status,
            callType: callType,
            isGroup: isGroup,
            contactId: contactId,
            synced: synced,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalCallLogModelsTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalCallLogModelsTable,
    LocalCallLogModel,
    $$LocalCallLogModelsTableFilterComposer,
    $$LocalCallLogModelsTableOrderingComposer,
    $$LocalCallLogModelsTableAnnotationComposer,
    $$LocalCallLogModelsTableCreateCompanionBuilder,
    $$LocalCallLogModelsTableUpdateCompanionBuilder,
    (
      LocalCallLogModel,
      BaseReferences<_$AppDriftDatabase, $LocalCallLogModelsTable,
          LocalCallLogModel>
    ),
    LocalCallLogModel,
    PrefetchHooks Function()>;
typedef $$LocalChatParticipantsTableCreateCompanionBuilder
    = LocalChatParticipantsCompanion Function({
  Value<int> isarId,
  required String chatRoomId,
  required String userId,
  Value<String> role,
  Value<bool> muted,
  Value<String?> customNickname,
  Value<DateTime> joinedAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastSyncedAt,
});
typedef $$LocalChatParticipantsTableUpdateCompanionBuilder
    = LocalChatParticipantsCompanion Function({
  Value<int> isarId,
  Value<String> chatRoomId,
  Value<String> userId,
  Value<String> role,
  Value<bool> muted,
  Value<String?> customNickname,
  Value<DateTime> joinedAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastSyncedAt,
});

class $$LocalChatParticipantsTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalChatParticipantsTable> {
  $$LocalChatParticipantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get muted => $composableBuilder(
      column: $table.muted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customNickname => $composableBuilder(
      column: $table.customNickname,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalChatParticipantsTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalChatParticipantsTable> {
  $$LocalChatParticipantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get muted => $composableBuilder(
      column: $table.muted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customNickname => $composableBuilder(
      column: $table.customNickname,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$LocalChatParticipantsTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalChatParticipantsTable> {
  $$LocalChatParticipantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get muted =>
      $composableBuilder(column: $table.muted, builder: (column) => column);

  GeneratedColumn<String> get customNickname => $composableBuilder(
      column: $table.customNickname, builder: (column) => column);

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);
}

class $$LocalChatParticipantsTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalChatParticipantsTable,
    LocalChatParticipant,
    $$LocalChatParticipantsTableFilterComposer,
    $$LocalChatParticipantsTableOrderingComposer,
    $$LocalChatParticipantsTableAnnotationComposer,
    $$LocalChatParticipantsTableCreateCompanionBuilder,
    $$LocalChatParticipantsTableUpdateCompanionBuilder,
    (
      LocalChatParticipant,
      BaseReferences<_$AppDriftDatabase, $LocalChatParticipantsTable,
          LocalChatParticipant>
    ),
    LocalChatParticipant,
    PrefetchHooks Function()> {
  $$LocalChatParticipantsTableTableManager(
      _$AppDriftDatabase db, $LocalChatParticipantsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalChatParticipantsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalChatParticipantsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalChatParticipantsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> chatRoomId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<bool> muted = const Value.absent(),
            Value<String?> customNickname = const Value.absent(),
            Value<DateTime> joinedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
          }) =>
              LocalChatParticipantsCompanion(
            isarId: isarId,
            chatRoomId: chatRoomId,
            userId: userId,
            role: role,
            muted: muted,
            customNickname: customNickname,
            joinedAt: joinedAt,
            updatedAt: updatedAt,
            lastSyncedAt: lastSyncedAt,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String chatRoomId,
            required String userId,
            Value<String> role = const Value.absent(),
            Value<bool> muted = const Value.absent(),
            Value<String?> customNickname = const Value.absent(),
            Value<DateTime> joinedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
          }) =>
              LocalChatParticipantsCompanion.insert(
            isarId: isarId,
            chatRoomId: chatRoomId,
            userId: userId,
            role: role,
            muted: muted,
            customNickname: customNickname,
            joinedAt: joinedAt,
            updatedAt: updatedAt,
            lastSyncedAt: lastSyncedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalChatParticipantsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDriftDatabase,
        $LocalChatParticipantsTable,
        LocalChatParticipant,
        $$LocalChatParticipantsTableFilterComposer,
        $$LocalChatParticipantsTableOrderingComposer,
        $$LocalChatParticipantsTableAnnotationComposer,
        $$LocalChatParticipantsTableCreateCompanionBuilder,
        $$LocalChatParticipantsTableUpdateCompanionBuilder,
        (
          LocalChatParticipant,
          BaseReferences<_$AppDriftDatabase, $LocalChatParticipantsTable,
              LocalChatParticipant>
        ),
        LocalChatParticipant,
        PrefetchHooks Function()>;
typedef $$LocalAuthUsersTableCreateCompanionBuilder = LocalAuthUsersCompanion
    Function({
  Value<int> isarId,
  required String uid,
  Value<String?> phoneNumber,
  Value<String?> email,
  Value<String?> displayName,
  Value<String?> photoURL,
  Value<String> providerIdsJson,
  Value<String?> idToken,
  Value<String?> refreshToken,
  Value<DateTime?> tokenExpiry,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastSyncedAt,
  Value<bool> isActive,
});
typedef $$LocalAuthUsersTableUpdateCompanionBuilder = LocalAuthUsersCompanion
    Function({
  Value<int> isarId,
  Value<String> uid,
  Value<String?> phoneNumber,
  Value<String?> email,
  Value<String?> displayName,
  Value<String?> photoURL,
  Value<String> providerIdsJson,
  Value<String?> idToken,
  Value<String?> refreshToken,
  Value<DateTime?> tokenExpiry,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastSyncedAt,
  Value<bool> isActive,
});

class $$LocalAuthUsersTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalAuthUsersTable> {
  $$LocalAuthUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get uid => $composableBuilder(
      column: $table.uid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoURL => $composableBuilder(
      column: $table.photoURL, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get providerIdsJson => $composableBuilder(
      column: $table.providerIdsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idToken => $composableBuilder(
      column: $table.idToken, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get refreshToken => $composableBuilder(
      column: $table.refreshToken, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get tokenExpiry => $composableBuilder(
      column: $table.tokenExpiry, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));
}

class $$LocalAuthUsersTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalAuthUsersTable> {
  $$LocalAuthUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get uid => $composableBuilder(
      column: $table.uid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoURL => $composableBuilder(
      column: $table.photoURL, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get providerIdsJson => $composableBuilder(
      column: $table.providerIdsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idToken => $composableBuilder(
      column: $table.idToken, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get refreshToken => $composableBuilder(
      column: $table.refreshToken,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get tokenExpiry => $composableBuilder(
      column: $table.tokenExpiry, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));
}

class $$LocalAuthUsersTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalAuthUsersTable> {
  $$LocalAuthUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get photoURL =>
      $composableBuilder(column: $table.photoURL, builder: (column) => column);

  GeneratedColumn<String> get providerIdsJson => $composableBuilder(
      column: $table.providerIdsJson, builder: (column) => column);

  GeneratedColumn<String> get idToken =>
      $composableBuilder(column: $table.idToken, builder: (column) => column);

  GeneratedColumn<String> get refreshToken => $composableBuilder(
      column: $table.refreshToken, builder: (column) => column);

  GeneratedColumn<DateTime> get tokenExpiry => $composableBuilder(
      column: $table.tokenExpiry, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$LocalAuthUsersTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalAuthUsersTable,
    LocalAuthUser,
    $$LocalAuthUsersTableFilterComposer,
    $$LocalAuthUsersTableOrderingComposer,
    $$LocalAuthUsersTableAnnotationComposer,
    $$LocalAuthUsersTableCreateCompanionBuilder,
    $$LocalAuthUsersTableUpdateCompanionBuilder,
    (
      LocalAuthUser,
      BaseReferences<_$AppDriftDatabase, $LocalAuthUsersTable, LocalAuthUser>
    ),
    LocalAuthUser,
    PrefetchHooks Function()> {
  $$LocalAuthUsersTableTableManager(
      _$AppDriftDatabase db, $LocalAuthUsersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAuthUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAuthUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAuthUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> uid = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<String?> photoURL = const Value.absent(),
            Value<String> providerIdsJson = const Value.absent(),
            Value<String?> idToken = const Value.absent(),
            Value<String?> refreshToken = const Value.absent(),
            Value<DateTime?> tokenExpiry = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
          }) =>
              LocalAuthUsersCompanion(
            isarId: isarId,
            uid: uid,
            phoneNumber: phoneNumber,
            email: email,
            displayName: displayName,
            photoURL: photoURL,
            providerIdsJson: providerIdsJson,
            idToken: idToken,
            refreshToken: refreshToken,
            tokenExpiry: tokenExpiry,
            createdAt: createdAt,
            updatedAt: updatedAt,
            lastSyncedAt: lastSyncedAt,
            isActive: isActive,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String uid,
            Value<String?> phoneNumber = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<String?> photoURL = const Value.absent(),
            Value<String> providerIdsJson = const Value.absent(),
            Value<String?> idToken = const Value.absent(),
            Value<String?> refreshToken = const Value.absent(),
            Value<DateTime?> tokenExpiry = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
          }) =>
              LocalAuthUsersCompanion.insert(
            isarId: isarId,
            uid: uid,
            phoneNumber: phoneNumber,
            email: email,
            displayName: displayName,
            photoURL: photoURL,
            providerIdsJson: providerIdsJson,
            idToken: idToken,
            refreshToken: refreshToken,
            tokenExpiry: tokenExpiry,
            createdAt: createdAt,
            updatedAt: updatedAt,
            lastSyncedAt: lastSyncedAt,
            isActive: isActive,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalAuthUsersTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalAuthUsersTable,
    LocalAuthUser,
    $$LocalAuthUsersTableFilterComposer,
    $$LocalAuthUsersTableOrderingComposer,
    $$LocalAuthUsersTableAnnotationComposer,
    $$LocalAuthUsersTableCreateCompanionBuilder,
    $$LocalAuthUsersTableUpdateCompanionBuilder,
    (
      LocalAuthUser,
      BaseReferences<_$AppDriftDatabase, $LocalAuthUsersTable, LocalAuthUser>
    ),
    LocalAuthUser,
    PrefetchHooks Function()>;
typedef $$LocalSubscriptionPlansTableCreateCompanionBuilder
    = LocalSubscriptionPlansCompanion Function({
  Value<int> isarId,
  required String planId,
  required String planName,
  required String type,
  required double price,
  Value<String?> formattedPriceLabel,
  Value<String?> tier,
  Value<int?> monthlyMessageLimit,
  Value<int?> monthlyCallMinutesLimit,
  Value<int?> videoCallMinutesLimit,
  Value<int?> maxFileSizeMB,
  Value<int?> storageQuotaMB,
  Value<int?> monthlyDownloadQuotaMB,
  Value<int?> devicesAllowed,
  Value<int?> monthlyReferralLimit,
  Value<double?> monthlyEarningsCapUSD,
  Value<double?> withdrawalMaxAmountUSD,
  Value<int?> withdrawalMaxFrequencyPerMonth,
  Value<int?> withdrawalMinPoints,
  Value<bool?> giftsCanSend,
  Value<bool?> giftsCanReceive,
  Value<String?> giftLevel,
  Value<String?> customizationLevel,
  Value<String?> supportLevel,
  Value<bool?> earlyAccess,
  Value<String?> contestAccessLevel,
  Value<bool?> noAds,
  Value<bool?> noDataSelling,
  Value<bool?> minimalDataCollection,
  Value<bool?> dataOwnershipCompliance,
  Value<bool?> encryptedMessaging,
  Value<bool?> groupMessaging,
  Value<bool?> customContactLists,
  Value<bool> isActive,
  Value<String?> revenueCatProductId,
  Value<String?> revenueCatEntitlementId,
  Value<String> featuresJson,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
});
typedef $$LocalSubscriptionPlansTableUpdateCompanionBuilder
    = LocalSubscriptionPlansCompanion Function({
  Value<int> isarId,
  Value<String> planId,
  Value<String> planName,
  Value<String> type,
  Value<double> price,
  Value<String?> formattedPriceLabel,
  Value<String?> tier,
  Value<int?> monthlyMessageLimit,
  Value<int?> monthlyCallMinutesLimit,
  Value<int?> videoCallMinutesLimit,
  Value<int?> maxFileSizeMB,
  Value<int?> storageQuotaMB,
  Value<int?> monthlyDownloadQuotaMB,
  Value<int?> devicesAllowed,
  Value<int?> monthlyReferralLimit,
  Value<double?> monthlyEarningsCapUSD,
  Value<double?> withdrawalMaxAmountUSD,
  Value<int?> withdrawalMaxFrequencyPerMonth,
  Value<int?> withdrawalMinPoints,
  Value<bool?> giftsCanSend,
  Value<bool?> giftsCanReceive,
  Value<String?> giftLevel,
  Value<String?> customizationLevel,
  Value<String?> supportLevel,
  Value<bool?> earlyAccess,
  Value<String?> contestAccessLevel,
  Value<bool?> noAds,
  Value<bool?> noDataSelling,
  Value<bool?> minimalDataCollection,
  Value<bool?> dataOwnershipCompliance,
  Value<bool?> encryptedMessaging,
  Value<bool?> groupMessaging,
  Value<bool?> customContactLists,
  Value<bool> isActive,
  Value<String?> revenueCatProductId,
  Value<String?> revenueCatEntitlementId,
  Value<String> featuresJson,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
});

class $$LocalSubscriptionPlansTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalSubscriptionPlansTable> {
  $$LocalSubscriptionPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get planId => $composableBuilder(
      column: $table.planId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get planName => $composableBuilder(
      column: $table.planName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get formattedPriceLabel => $composableBuilder(
      column: $table.formattedPriceLabel,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tier => $composableBuilder(
      column: $table.tier, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthlyMessageLimit => $composableBuilder(
      column: $table.monthlyMessageLimit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthlyCallMinutesLimit => $composableBuilder(
      column: $table.monthlyCallMinutesLimit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get videoCallMinutesLimit => $composableBuilder(
      column: $table.videoCallMinutesLimit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxFileSizeMB => $composableBuilder(
      column: $table.maxFileSizeMB, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get storageQuotaMB => $composableBuilder(
      column: $table.storageQuotaMB,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthlyDownloadQuotaMB => $composableBuilder(
      column: $table.monthlyDownloadQuotaMB,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get devicesAllowed => $composableBuilder(
      column: $table.devicesAllowed,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthlyReferralLimit => $composableBuilder(
      column: $table.monthlyReferralLimit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get monthlyEarningsCapUSD => $composableBuilder(
      column: $table.monthlyEarningsCapUSD,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get withdrawalMaxAmountUSD => $composableBuilder(
      column: $table.withdrawalMaxAmountUSD,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get withdrawalMaxFrequencyPerMonth => $composableBuilder(
      column: $table.withdrawalMaxFrequencyPerMonth,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get withdrawalMinPoints => $composableBuilder(
      column: $table.withdrawalMinPoints,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get giftsCanSend => $composableBuilder(
      column: $table.giftsCanSend, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get giftsCanReceive => $composableBuilder(
      column: $table.giftsCanReceive,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get giftLevel => $composableBuilder(
      column: $table.giftLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customizationLevel => $composableBuilder(
      column: $table.customizationLevel,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get supportLevel => $composableBuilder(
      column: $table.supportLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get earlyAccess => $composableBuilder(
      column: $table.earlyAccess, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contestAccessLevel => $composableBuilder(
      column: $table.contestAccessLevel,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get noAds => $composableBuilder(
      column: $table.noAds, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get noDataSelling => $composableBuilder(
      column: $table.noDataSelling, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get minimalDataCollection => $composableBuilder(
      column: $table.minimalDataCollection,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dataOwnershipCompliance => $composableBuilder(
      column: $table.dataOwnershipCompliance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get encryptedMessaging => $composableBuilder(
      column: $table.encryptedMessaging,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get groupMessaging => $composableBuilder(
      column: $table.groupMessaging,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get customContactLists => $composableBuilder(
      column: $table.customContactLists,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get revenueCatProductId => $composableBuilder(
      column: $table.revenueCatProductId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get revenueCatEntitlementId => $composableBuilder(
      column: $table.revenueCatEntitlementId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get featuresJson => $composableBuilder(
      column: $table.featuresJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalSubscriptionPlansTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalSubscriptionPlansTable> {
  $$LocalSubscriptionPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get planId => $composableBuilder(
      column: $table.planId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get planName => $composableBuilder(
      column: $table.planName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get formattedPriceLabel => $composableBuilder(
      column: $table.formattedPriceLabel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tier => $composableBuilder(
      column: $table.tier, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthlyMessageLimit => $composableBuilder(
      column: $table.monthlyMessageLimit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthlyCallMinutesLimit => $composableBuilder(
      column: $table.monthlyCallMinutesLimit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get videoCallMinutesLimit => $composableBuilder(
      column: $table.videoCallMinutesLimit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxFileSizeMB => $composableBuilder(
      column: $table.maxFileSizeMB,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get storageQuotaMB => $composableBuilder(
      column: $table.storageQuotaMB,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthlyDownloadQuotaMB => $composableBuilder(
      column: $table.monthlyDownloadQuotaMB,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get devicesAllowed => $composableBuilder(
      column: $table.devicesAllowed,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthlyReferralLimit => $composableBuilder(
      column: $table.monthlyReferralLimit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get monthlyEarningsCapUSD => $composableBuilder(
      column: $table.monthlyEarningsCapUSD,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get withdrawalMaxAmountUSD => $composableBuilder(
      column: $table.withdrawalMaxAmountUSD,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get withdrawalMaxFrequencyPerMonth => $composableBuilder(
      column: $table.withdrawalMaxFrequencyPerMonth,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get withdrawalMinPoints => $composableBuilder(
      column: $table.withdrawalMinPoints,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get giftsCanSend => $composableBuilder(
      column: $table.giftsCanSend,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get giftsCanReceive => $composableBuilder(
      column: $table.giftsCanReceive,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get giftLevel => $composableBuilder(
      column: $table.giftLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customizationLevel => $composableBuilder(
      column: $table.customizationLevel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get supportLevel => $composableBuilder(
      column: $table.supportLevel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get earlyAccess => $composableBuilder(
      column: $table.earlyAccess, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contestAccessLevel => $composableBuilder(
      column: $table.contestAccessLevel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get noAds => $composableBuilder(
      column: $table.noAds, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get noDataSelling => $composableBuilder(
      column: $table.noDataSelling,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get minimalDataCollection => $composableBuilder(
      column: $table.minimalDataCollection,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dataOwnershipCompliance => $composableBuilder(
      column: $table.dataOwnershipCompliance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get encryptedMessaging => $composableBuilder(
      column: $table.encryptedMessaging,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get groupMessaging => $composableBuilder(
      column: $table.groupMessaging,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get customContactLists => $composableBuilder(
      column: $table.customContactLists,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get revenueCatProductId => $composableBuilder(
      column: $table.revenueCatProductId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get revenueCatEntitlementId => $composableBuilder(
      column: $table.revenueCatEntitlementId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get featuresJson => $composableBuilder(
      column: $table.featuresJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalSubscriptionPlansTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalSubscriptionPlansTable> {
  $$LocalSubscriptionPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get planId =>
      $composableBuilder(column: $table.planId, builder: (column) => column);

  GeneratedColumn<String> get planName =>
      $composableBuilder(column: $table.planName, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get formattedPriceLabel => $composableBuilder(
      column: $table.formattedPriceLabel, builder: (column) => column);

  GeneratedColumn<String> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<int> get monthlyMessageLimit => $composableBuilder(
      column: $table.monthlyMessageLimit, builder: (column) => column);

  GeneratedColumn<int> get monthlyCallMinutesLimit => $composableBuilder(
      column: $table.monthlyCallMinutesLimit, builder: (column) => column);

  GeneratedColumn<int> get videoCallMinutesLimit => $composableBuilder(
      column: $table.videoCallMinutesLimit, builder: (column) => column);

  GeneratedColumn<int> get maxFileSizeMB => $composableBuilder(
      column: $table.maxFileSizeMB, builder: (column) => column);

  GeneratedColumn<int> get storageQuotaMB => $composableBuilder(
      column: $table.storageQuotaMB, builder: (column) => column);

  GeneratedColumn<int> get monthlyDownloadQuotaMB => $composableBuilder(
      column: $table.monthlyDownloadQuotaMB, builder: (column) => column);

  GeneratedColumn<int> get devicesAllowed => $composableBuilder(
      column: $table.devicesAllowed, builder: (column) => column);

  GeneratedColumn<int> get monthlyReferralLimit => $composableBuilder(
      column: $table.monthlyReferralLimit, builder: (column) => column);

  GeneratedColumn<double> get monthlyEarningsCapUSD => $composableBuilder(
      column: $table.monthlyEarningsCapUSD, builder: (column) => column);

  GeneratedColumn<double> get withdrawalMaxAmountUSD => $composableBuilder(
      column: $table.withdrawalMaxAmountUSD, builder: (column) => column);

  GeneratedColumn<int> get withdrawalMaxFrequencyPerMonth => $composableBuilder(
      column: $table.withdrawalMaxFrequencyPerMonth,
      builder: (column) => column);

  GeneratedColumn<int> get withdrawalMinPoints => $composableBuilder(
      column: $table.withdrawalMinPoints, builder: (column) => column);

  GeneratedColumn<bool> get giftsCanSend => $composableBuilder(
      column: $table.giftsCanSend, builder: (column) => column);

  GeneratedColumn<bool> get giftsCanReceive => $composableBuilder(
      column: $table.giftsCanReceive, builder: (column) => column);

  GeneratedColumn<String> get giftLevel =>
      $composableBuilder(column: $table.giftLevel, builder: (column) => column);

  GeneratedColumn<String> get customizationLevel => $composableBuilder(
      column: $table.customizationLevel, builder: (column) => column);

  GeneratedColumn<String> get supportLevel => $composableBuilder(
      column: $table.supportLevel, builder: (column) => column);

  GeneratedColumn<bool> get earlyAccess => $composableBuilder(
      column: $table.earlyAccess, builder: (column) => column);

  GeneratedColumn<String> get contestAccessLevel => $composableBuilder(
      column: $table.contestAccessLevel, builder: (column) => column);

  GeneratedColumn<bool> get noAds =>
      $composableBuilder(column: $table.noAds, builder: (column) => column);

  GeneratedColumn<bool> get noDataSelling => $composableBuilder(
      column: $table.noDataSelling, builder: (column) => column);

  GeneratedColumn<bool> get minimalDataCollection => $composableBuilder(
      column: $table.minimalDataCollection, builder: (column) => column);

  GeneratedColumn<bool> get dataOwnershipCompliance => $composableBuilder(
      column: $table.dataOwnershipCompliance, builder: (column) => column);

  GeneratedColumn<bool> get encryptedMessaging => $composableBuilder(
      column: $table.encryptedMessaging, builder: (column) => column);

  GeneratedColumn<bool> get groupMessaging => $composableBuilder(
      column: $table.groupMessaging, builder: (column) => column);

  GeneratedColumn<bool> get customContactLists => $composableBuilder(
      column: $table.customContactLists, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get revenueCatProductId => $composableBuilder(
      column: $table.revenueCatProductId, builder: (column) => column);

  GeneratedColumn<String> get revenueCatEntitlementId => $composableBuilder(
      column: $table.revenueCatEntitlementId, builder: (column) => column);

  GeneratedColumn<String> get featuresJson => $composableBuilder(
      column: $table.featuresJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalSubscriptionPlansTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalSubscriptionPlansTable,
    LocalSubscriptionPlan,
    $$LocalSubscriptionPlansTableFilterComposer,
    $$LocalSubscriptionPlansTableOrderingComposer,
    $$LocalSubscriptionPlansTableAnnotationComposer,
    $$LocalSubscriptionPlansTableCreateCompanionBuilder,
    $$LocalSubscriptionPlansTableUpdateCompanionBuilder,
    (
      LocalSubscriptionPlan,
      BaseReferences<_$AppDriftDatabase, $LocalSubscriptionPlansTable,
          LocalSubscriptionPlan>
    ),
    LocalSubscriptionPlan,
    PrefetchHooks Function()> {
  $$LocalSubscriptionPlansTableTableManager(
      _$AppDriftDatabase db, $LocalSubscriptionPlansTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSubscriptionPlansTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSubscriptionPlansTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSubscriptionPlansTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> planId = const Value.absent(),
            Value<String> planName = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> price = const Value.absent(),
            Value<String?> formattedPriceLabel = const Value.absent(),
            Value<String?> tier = const Value.absent(),
            Value<int?> monthlyMessageLimit = const Value.absent(),
            Value<int?> monthlyCallMinutesLimit = const Value.absent(),
            Value<int?> videoCallMinutesLimit = const Value.absent(),
            Value<int?> maxFileSizeMB = const Value.absent(),
            Value<int?> storageQuotaMB = const Value.absent(),
            Value<int?> monthlyDownloadQuotaMB = const Value.absent(),
            Value<int?> devicesAllowed = const Value.absent(),
            Value<int?> monthlyReferralLimit = const Value.absent(),
            Value<double?> monthlyEarningsCapUSD = const Value.absent(),
            Value<double?> withdrawalMaxAmountUSD = const Value.absent(),
            Value<int?> withdrawalMaxFrequencyPerMonth = const Value.absent(),
            Value<int?> withdrawalMinPoints = const Value.absent(),
            Value<bool?> giftsCanSend = const Value.absent(),
            Value<bool?> giftsCanReceive = const Value.absent(),
            Value<String?> giftLevel = const Value.absent(),
            Value<String?> customizationLevel = const Value.absent(),
            Value<String?> supportLevel = const Value.absent(),
            Value<bool?> earlyAccess = const Value.absent(),
            Value<String?> contestAccessLevel = const Value.absent(),
            Value<bool?> noAds = const Value.absent(),
            Value<bool?> noDataSelling = const Value.absent(),
            Value<bool?> minimalDataCollection = const Value.absent(),
            Value<bool?> dataOwnershipCompliance = const Value.absent(),
            Value<bool?> encryptedMessaging = const Value.absent(),
            Value<bool?> groupMessaging = const Value.absent(),
            Value<bool?> customContactLists = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<String?> revenueCatProductId = const Value.absent(),
            Value<String?> revenueCatEntitlementId = const Value.absent(),
            Value<String> featuresJson = const Value.absent(),
            Value<DateTime?> createdAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              LocalSubscriptionPlansCompanion(
            isarId: isarId,
            planId: planId,
            planName: planName,
            type: type,
            price: price,
            formattedPriceLabel: formattedPriceLabel,
            tier: tier,
            monthlyMessageLimit: monthlyMessageLimit,
            monthlyCallMinutesLimit: monthlyCallMinutesLimit,
            videoCallMinutesLimit: videoCallMinutesLimit,
            maxFileSizeMB: maxFileSizeMB,
            storageQuotaMB: storageQuotaMB,
            monthlyDownloadQuotaMB: monthlyDownloadQuotaMB,
            devicesAllowed: devicesAllowed,
            monthlyReferralLimit: monthlyReferralLimit,
            monthlyEarningsCapUSD: monthlyEarningsCapUSD,
            withdrawalMaxAmountUSD: withdrawalMaxAmountUSD,
            withdrawalMaxFrequencyPerMonth: withdrawalMaxFrequencyPerMonth,
            withdrawalMinPoints: withdrawalMinPoints,
            giftsCanSend: giftsCanSend,
            giftsCanReceive: giftsCanReceive,
            giftLevel: giftLevel,
            customizationLevel: customizationLevel,
            supportLevel: supportLevel,
            earlyAccess: earlyAccess,
            contestAccessLevel: contestAccessLevel,
            noAds: noAds,
            noDataSelling: noDataSelling,
            minimalDataCollection: minimalDataCollection,
            dataOwnershipCompliance: dataOwnershipCompliance,
            encryptedMessaging: encryptedMessaging,
            groupMessaging: groupMessaging,
            customContactLists: customContactLists,
            isActive: isActive,
            revenueCatProductId: revenueCatProductId,
            revenueCatEntitlementId: revenueCatEntitlementId,
            featuresJson: featuresJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String planId,
            required String planName,
            required String type,
            required double price,
            Value<String?> formattedPriceLabel = const Value.absent(),
            Value<String?> tier = const Value.absent(),
            Value<int?> monthlyMessageLimit = const Value.absent(),
            Value<int?> monthlyCallMinutesLimit = const Value.absent(),
            Value<int?> videoCallMinutesLimit = const Value.absent(),
            Value<int?> maxFileSizeMB = const Value.absent(),
            Value<int?> storageQuotaMB = const Value.absent(),
            Value<int?> monthlyDownloadQuotaMB = const Value.absent(),
            Value<int?> devicesAllowed = const Value.absent(),
            Value<int?> monthlyReferralLimit = const Value.absent(),
            Value<double?> monthlyEarningsCapUSD = const Value.absent(),
            Value<double?> withdrawalMaxAmountUSD = const Value.absent(),
            Value<int?> withdrawalMaxFrequencyPerMonth = const Value.absent(),
            Value<int?> withdrawalMinPoints = const Value.absent(),
            Value<bool?> giftsCanSend = const Value.absent(),
            Value<bool?> giftsCanReceive = const Value.absent(),
            Value<String?> giftLevel = const Value.absent(),
            Value<String?> customizationLevel = const Value.absent(),
            Value<String?> supportLevel = const Value.absent(),
            Value<bool?> earlyAccess = const Value.absent(),
            Value<String?> contestAccessLevel = const Value.absent(),
            Value<bool?> noAds = const Value.absent(),
            Value<bool?> noDataSelling = const Value.absent(),
            Value<bool?> minimalDataCollection = const Value.absent(),
            Value<bool?> dataOwnershipCompliance = const Value.absent(),
            Value<bool?> encryptedMessaging = const Value.absent(),
            Value<bool?> groupMessaging = const Value.absent(),
            Value<bool?> customContactLists = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<String?> revenueCatProductId = const Value.absent(),
            Value<String?> revenueCatEntitlementId = const Value.absent(),
            Value<String> featuresJson = const Value.absent(),
            Value<DateTime?> createdAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
          }) =>
              LocalSubscriptionPlansCompanion.insert(
            isarId: isarId,
            planId: planId,
            planName: planName,
            type: type,
            price: price,
            formattedPriceLabel: formattedPriceLabel,
            tier: tier,
            monthlyMessageLimit: monthlyMessageLimit,
            monthlyCallMinutesLimit: monthlyCallMinutesLimit,
            videoCallMinutesLimit: videoCallMinutesLimit,
            maxFileSizeMB: maxFileSizeMB,
            storageQuotaMB: storageQuotaMB,
            monthlyDownloadQuotaMB: monthlyDownloadQuotaMB,
            devicesAllowed: devicesAllowed,
            monthlyReferralLimit: monthlyReferralLimit,
            monthlyEarningsCapUSD: monthlyEarningsCapUSD,
            withdrawalMaxAmountUSD: withdrawalMaxAmountUSD,
            withdrawalMaxFrequencyPerMonth: withdrawalMaxFrequencyPerMonth,
            withdrawalMinPoints: withdrawalMinPoints,
            giftsCanSend: giftsCanSend,
            giftsCanReceive: giftsCanReceive,
            giftLevel: giftLevel,
            customizationLevel: customizationLevel,
            supportLevel: supportLevel,
            earlyAccess: earlyAccess,
            contestAccessLevel: contestAccessLevel,
            noAds: noAds,
            noDataSelling: noDataSelling,
            minimalDataCollection: minimalDataCollection,
            dataOwnershipCompliance: dataOwnershipCompliance,
            encryptedMessaging: encryptedMessaging,
            groupMessaging: groupMessaging,
            customContactLists: customContactLists,
            isActive: isActive,
            revenueCatProductId: revenueCatProductId,
            revenueCatEntitlementId: revenueCatEntitlementId,
            featuresJson: featuresJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalSubscriptionPlansTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDriftDatabase,
        $LocalSubscriptionPlansTable,
        LocalSubscriptionPlan,
        $$LocalSubscriptionPlansTableFilterComposer,
        $$LocalSubscriptionPlansTableOrderingComposer,
        $$LocalSubscriptionPlansTableAnnotationComposer,
        $$LocalSubscriptionPlansTableCreateCompanionBuilder,
        $$LocalSubscriptionPlansTableUpdateCompanionBuilder,
        (
          LocalSubscriptionPlan,
          BaseReferences<_$AppDriftDatabase, $LocalSubscriptionPlansTable,
              LocalSubscriptionPlan>
        ),
        LocalSubscriptionPlan,
        PrefetchHooks Function()>;
typedef $$LocalDraftMessagesTableCreateCompanionBuilder
    = LocalDraftMessagesCompanion Function({
  Value<int> isarId,
  required String chatRoomId,
  required bool isGroup,
  required String messageText,
  Value<DateTime> updatedAt,
});
typedef $$LocalDraftMessagesTableUpdateCompanionBuilder
    = LocalDraftMessagesCompanion Function({
  Value<int> isarId,
  Value<String> chatRoomId,
  Value<bool> isGroup,
  Value<String> messageText,
  Value<DateTime> updatedAt,
});

class $$LocalDraftMessagesTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalDraftMessagesTable> {
  $$LocalDraftMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGroup => $composableBuilder(
      column: $table.isGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get messageText => $composableBuilder(
      column: $table.messageText, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalDraftMessagesTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalDraftMessagesTable> {
  $$LocalDraftMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGroup => $composableBuilder(
      column: $table.isGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get messageText => $composableBuilder(
      column: $table.messageText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalDraftMessagesTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalDraftMessagesTable> {
  $$LocalDraftMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => column);

  GeneratedColumn<bool> get isGroup =>
      $composableBuilder(column: $table.isGroup, builder: (column) => column);

  GeneratedColumn<String> get messageText => $composableBuilder(
      column: $table.messageText, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalDraftMessagesTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalDraftMessagesTable,
    LocalDraftMessage,
    $$LocalDraftMessagesTableFilterComposer,
    $$LocalDraftMessagesTableOrderingComposer,
    $$LocalDraftMessagesTableAnnotationComposer,
    $$LocalDraftMessagesTableCreateCompanionBuilder,
    $$LocalDraftMessagesTableUpdateCompanionBuilder,
    (
      LocalDraftMessage,
      BaseReferences<_$AppDriftDatabase, $LocalDraftMessagesTable,
          LocalDraftMessage>
    ),
    LocalDraftMessage,
    PrefetchHooks Function()> {
  $$LocalDraftMessagesTableTableManager(
      _$AppDriftDatabase db, $LocalDraftMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDraftMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalDraftMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalDraftMessagesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> chatRoomId = const Value.absent(),
            Value<bool> isGroup = const Value.absent(),
            Value<String> messageText = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              LocalDraftMessagesCompanion(
            isarId: isarId,
            chatRoomId: chatRoomId,
            isGroup: isGroup,
            messageText: messageText,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String chatRoomId,
            required bool isGroup,
            required String messageText,
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              LocalDraftMessagesCompanion.insert(
            isarId: isarId,
            chatRoomId: chatRoomId,
            isGroup: isGroup,
            messageText: messageText,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalDraftMessagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalDraftMessagesTable,
    LocalDraftMessage,
    $$LocalDraftMessagesTableFilterComposer,
    $$LocalDraftMessagesTableOrderingComposer,
    $$LocalDraftMessagesTableAnnotationComposer,
    $$LocalDraftMessagesTableCreateCompanionBuilder,
    $$LocalDraftMessagesTableUpdateCompanionBuilder,
    (
      LocalDraftMessage,
      BaseReferences<_$AppDriftDatabase, $LocalDraftMessagesTable,
          LocalDraftMessage>
    ),
    LocalDraftMessage,
    PrefetchHooks Function()>;
typedef $$LocalReferralModelsTableCreateCompanionBuilder
    = LocalReferralModelsCompanion Function({
  Value<int> isarId,
  required String referralId,
  required String inviterId,
  required String inviteeId,
  required String inviteeName,
  required String referralCode,
  required String method,
  required double rewardEarned,
  required double pointsEarned,
  Value<String?> purchaseType,
  Value<bool> fraudFlag,
  required DateTime createdAt,
  Value<DateTime> lastSyncedAt,
  Value<bool> needsSync,
});
typedef $$LocalReferralModelsTableUpdateCompanionBuilder
    = LocalReferralModelsCompanion Function({
  Value<int> isarId,
  Value<String> referralId,
  Value<String> inviterId,
  Value<String> inviteeId,
  Value<String> inviteeName,
  Value<String> referralCode,
  Value<String> method,
  Value<double> rewardEarned,
  Value<double> pointsEarned,
  Value<String?> purchaseType,
  Value<bool> fraudFlag,
  Value<DateTime> createdAt,
  Value<DateTime> lastSyncedAt,
  Value<bool> needsSync,
});

class $$LocalReferralModelsTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalReferralModelsTable> {
  $$LocalReferralModelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referralId => $composableBuilder(
      column: $table.referralId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get inviterId => $composableBuilder(
      column: $table.inviterId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get inviteeId => $composableBuilder(
      column: $table.inviteeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get inviteeName => $composableBuilder(
      column: $table.inviteeName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referralCode => $composableBuilder(
      column: $table.referralCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rewardEarned => $composableBuilder(
      column: $table.rewardEarned, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get pointsEarned => $composableBuilder(
      column: $table.pointsEarned, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purchaseType => $composableBuilder(
      column: $table.purchaseType, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get fraudFlag => $composableBuilder(
      column: $table.fraudFlag, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get needsSync => $composableBuilder(
      column: $table.needsSync, builder: (column) => ColumnFilters(column));
}

class $$LocalReferralModelsTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalReferralModelsTable> {
  $$LocalReferralModelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referralId => $composableBuilder(
      column: $table.referralId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get inviterId => $composableBuilder(
      column: $table.inviterId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get inviteeId => $composableBuilder(
      column: $table.inviteeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get inviteeName => $composableBuilder(
      column: $table.inviteeName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referralCode => $composableBuilder(
      column: $table.referralCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rewardEarned => $composableBuilder(
      column: $table.rewardEarned,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get pointsEarned => $composableBuilder(
      column: $table.pointsEarned,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purchaseType => $composableBuilder(
      column: $table.purchaseType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get fraudFlag => $composableBuilder(
      column: $table.fraudFlag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get needsSync => $composableBuilder(
      column: $table.needsSync, builder: (column) => ColumnOrderings(column));
}

class $$LocalReferralModelsTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalReferralModelsTable> {
  $$LocalReferralModelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get referralId => $composableBuilder(
      column: $table.referralId, builder: (column) => column);

  GeneratedColumn<String> get inviterId =>
      $composableBuilder(column: $table.inviterId, builder: (column) => column);

  GeneratedColumn<String> get inviteeId =>
      $composableBuilder(column: $table.inviteeId, builder: (column) => column);

  GeneratedColumn<String> get inviteeName => $composableBuilder(
      column: $table.inviteeName, builder: (column) => column);

  GeneratedColumn<String> get referralCode => $composableBuilder(
      column: $table.referralCode, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<double> get rewardEarned => $composableBuilder(
      column: $table.rewardEarned, builder: (column) => column);

  GeneratedColumn<double> get pointsEarned => $composableBuilder(
      column: $table.pointsEarned, builder: (column) => column);

  GeneratedColumn<String> get purchaseType => $composableBuilder(
      column: $table.purchaseType, builder: (column) => column);

  GeneratedColumn<bool> get fraudFlag =>
      $composableBuilder(column: $table.fraudFlag, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<bool> get needsSync =>
      $composableBuilder(column: $table.needsSync, builder: (column) => column);
}

class $$LocalReferralModelsTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalReferralModelsTable,
    LocalReferralModel,
    $$LocalReferralModelsTableFilterComposer,
    $$LocalReferralModelsTableOrderingComposer,
    $$LocalReferralModelsTableAnnotationComposer,
    $$LocalReferralModelsTableCreateCompanionBuilder,
    $$LocalReferralModelsTableUpdateCompanionBuilder,
    (
      LocalReferralModel,
      BaseReferences<_$AppDriftDatabase, $LocalReferralModelsTable,
          LocalReferralModel>
    ),
    LocalReferralModel,
    PrefetchHooks Function()> {
  $$LocalReferralModelsTableTableManager(
      _$AppDriftDatabase db, $LocalReferralModelsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalReferralModelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalReferralModelsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalReferralModelsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> referralId = const Value.absent(),
            Value<String> inviterId = const Value.absent(),
            Value<String> inviteeId = const Value.absent(),
            Value<String> inviteeName = const Value.absent(),
            Value<String> referralCode = const Value.absent(),
            Value<String> method = const Value.absent(),
            Value<double> rewardEarned = const Value.absent(),
            Value<double> pointsEarned = const Value.absent(),
            Value<String?> purchaseType = const Value.absent(),
            Value<bool> fraudFlag = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> lastSyncedAt = const Value.absent(),
            Value<bool> needsSync = const Value.absent(),
          }) =>
              LocalReferralModelsCompanion(
            isarId: isarId,
            referralId: referralId,
            inviterId: inviterId,
            inviteeId: inviteeId,
            inviteeName: inviteeName,
            referralCode: referralCode,
            method: method,
            rewardEarned: rewardEarned,
            pointsEarned: pointsEarned,
            purchaseType: purchaseType,
            fraudFlag: fraudFlag,
            createdAt: createdAt,
            lastSyncedAt: lastSyncedAt,
            needsSync: needsSync,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String referralId,
            required String inviterId,
            required String inviteeId,
            required String inviteeName,
            required String referralCode,
            required String method,
            required double rewardEarned,
            required double pointsEarned,
            Value<String?> purchaseType = const Value.absent(),
            Value<bool> fraudFlag = const Value.absent(),
            required DateTime createdAt,
            Value<DateTime> lastSyncedAt = const Value.absent(),
            Value<bool> needsSync = const Value.absent(),
          }) =>
              LocalReferralModelsCompanion.insert(
            isarId: isarId,
            referralId: referralId,
            inviterId: inviterId,
            inviteeId: inviteeId,
            inviteeName: inviteeName,
            referralCode: referralCode,
            method: method,
            rewardEarned: rewardEarned,
            pointsEarned: pointsEarned,
            purchaseType: purchaseType,
            fraudFlag: fraudFlag,
            createdAt: createdAt,
            lastSyncedAt: lastSyncedAt,
            needsSync: needsSync,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalReferralModelsTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalReferralModelsTable,
    LocalReferralModel,
    $$LocalReferralModelsTableFilterComposer,
    $$LocalReferralModelsTableOrderingComposer,
    $$LocalReferralModelsTableAnnotationComposer,
    $$LocalReferralModelsTableCreateCompanionBuilder,
    $$LocalReferralModelsTableUpdateCompanionBuilder,
    (
      LocalReferralModel,
      BaseReferences<_$AppDriftDatabase, $LocalReferralModelsTable,
          LocalReferralModel>
    ),
    LocalReferralModel,
    PrefetchHooks Function()>;
typedef $$LocalRewardLedgersTableCreateCompanionBuilder
    = LocalRewardLedgersCompanion Function({
  Value<int> isarId,
  required String entryId,
  required String userId,
  required double points,
  required String source,
  Value<String?> sourceId,
  required String status,
  required DateTime createdAt,
  Value<DateTime?> expiresAt,
  Value<DateTime> lastSyncedAt,
  Value<bool> needsSync,
});
typedef $$LocalRewardLedgersTableUpdateCompanionBuilder
    = LocalRewardLedgersCompanion Function({
  Value<int> isarId,
  Value<String> entryId,
  Value<String> userId,
  Value<double> points,
  Value<String> source,
  Value<String?> sourceId,
  Value<String> status,
  Value<DateTime> createdAt,
  Value<DateTime?> expiresAt,
  Value<DateTime> lastSyncedAt,
  Value<bool> needsSync,
});

class $$LocalRewardLedgersTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalRewardLedgersTable> {
  $$LocalRewardLedgersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entryId => $composableBuilder(
      column: $table.entryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get needsSync => $composableBuilder(
      column: $table.needsSync, builder: (column) => ColumnFilters(column));
}

class $$LocalRewardLedgersTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalRewardLedgersTable> {
  $$LocalRewardLedgersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entryId => $composableBuilder(
      column: $table.entryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get needsSync => $composableBuilder(
      column: $table.needsSync, builder: (column) => ColumnOrderings(column));
}

class $$LocalRewardLedgersTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalRewardLedgersTable> {
  $$LocalRewardLedgersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<double> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<bool> get needsSync =>
      $composableBuilder(column: $table.needsSync, builder: (column) => column);
}

class $$LocalRewardLedgersTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalRewardLedgersTable,
    LocalRewardLedger,
    $$LocalRewardLedgersTableFilterComposer,
    $$LocalRewardLedgersTableOrderingComposer,
    $$LocalRewardLedgersTableAnnotationComposer,
    $$LocalRewardLedgersTableCreateCompanionBuilder,
    $$LocalRewardLedgersTableUpdateCompanionBuilder,
    (
      LocalRewardLedger,
      BaseReferences<_$AppDriftDatabase, $LocalRewardLedgersTable,
          LocalRewardLedger>
    ),
    LocalRewardLedger,
    PrefetchHooks Function()> {
  $$LocalRewardLedgersTableTableManager(
      _$AppDriftDatabase db, $LocalRewardLedgersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRewardLedgersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRewardLedgersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRewardLedgersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> entryId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<double> points = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String?> sourceId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<DateTime> lastSyncedAt = const Value.absent(),
            Value<bool> needsSync = const Value.absent(),
          }) =>
              LocalRewardLedgersCompanion(
            isarId: isarId,
            entryId: entryId,
            userId: userId,
            points: points,
            source: source,
            sourceId: sourceId,
            status: status,
            createdAt: createdAt,
            expiresAt: expiresAt,
            lastSyncedAt: lastSyncedAt,
            needsSync: needsSync,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String entryId,
            required String userId,
            required double points,
            required String source,
            Value<String?> sourceId = const Value.absent(),
            required String status,
            required DateTime createdAt,
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<DateTime> lastSyncedAt = const Value.absent(),
            Value<bool> needsSync = const Value.absent(),
          }) =>
              LocalRewardLedgersCompanion.insert(
            isarId: isarId,
            entryId: entryId,
            userId: userId,
            points: points,
            source: source,
            sourceId: sourceId,
            status: status,
            createdAt: createdAt,
            expiresAt: expiresAt,
            lastSyncedAt: lastSyncedAt,
            needsSync: needsSync,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalRewardLedgersTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalRewardLedgersTable,
    LocalRewardLedger,
    $$LocalRewardLedgersTableFilterComposer,
    $$LocalRewardLedgersTableOrderingComposer,
    $$LocalRewardLedgersTableAnnotationComposer,
    $$LocalRewardLedgersTableCreateCompanionBuilder,
    $$LocalRewardLedgersTableUpdateCompanionBuilder,
    (
      LocalRewardLedger,
      BaseReferences<_$AppDriftDatabase, $LocalRewardLedgersTable,
          LocalRewardLedger>
    ),
    LocalRewardLedger,
    PrefetchHooks Function()>;
typedef $$LocalReferralSummariesTableCreateCompanionBuilder
    = LocalReferralSummariesCompanion Function({
  Value<int> isarId,
  required String userId,
  Value<int> totalReferrals,
  Value<int> successfulReferrals,
  Value<double> totalPointsEarned,
  Value<double> availablePointsBalance,
  Value<DateTime> lastSyncedAt,
  Value<bool> needsSync,
});
typedef $$LocalReferralSummariesTableUpdateCompanionBuilder
    = LocalReferralSummariesCompanion Function({
  Value<int> isarId,
  Value<String> userId,
  Value<int> totalReferrals,
  Value<int> successfulReferrals,
  Value<double> totalPointsEarned,
  Value<double> availablePointsBalance,
  Value<DateTime> lastSyncedAt,
  Value<bool> needsSync,
});

class $$LocalReferralSummariesTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalReferralSummariesTable> {
  $$LocalReferralSummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalReferrals => $composableBuilder(
      column: $table.totalReferrals,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get successfulReferrals => $composableBuilder(
      column: $table.successfulReferrals,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalPointsEarned => $composableBuilder(
      column: $table.totalPointsEarned,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get availablePointsBalance => $composableBuilder(
      column: $table.availablePointsBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get needsSync => $composableBuilder(
      column: $table.needsSync, builder: (column) => ColumnFilters(column));
}

class $$LocalReferralSummariesTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalReferralSummariesTable> {
  $$LocalReferralSummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalReferrals => $composableBuilder(
      column: $table.totalReferrals,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get successfulReferrals => $composableBuilder(
      column: $table.successfulReferrals,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalPointsEarned => $composableBuilder(
      column: $table.totalPointsEarned,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get availablePointsBalance => $composableBuilder(
      column: $table.availablePointsBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get needsSync => $composableBuilder(
      column: $table.needsSync, builder: (column) => ColumnOrderings(column));
}

class $$LocalReferralSummariesTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalReferralSummariesTable> {
  $$LocalReferralSummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get totalReferrals => $composableBuilder(
      column: $table.totalReferrals, builder: (column) => column);

  GeneratedColumn<int> get successfulReferrals => $composableBuilder(
      column: $table.successfulReferrals, builder: (column) => column);

  GeneratedColumn<double> get totalPointsEarned => $composableBuilder(
      column: $table.totalPointsEarned, builder: (column) => column);

  GeneratedColumn<double> get availablePointsBalance => $composableBuilder(
      column: $table.availablePointsBalance, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<bool> get needsSync =>
      $composableBuilder(column: $table.needsSync, builder: (column) => column);
}

class $$LocalReferralSummariesTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalReferralSummariesTable,
    LocalReferralSummary,
    $$LocalReferralSummariesTableFilterComposer,
    $$LocalReferralSummariesTableOrderingComposer,
    $$LocalReferralSummariesTableAnnotationComposer,
    $$LocalReferralSummariesTableCreateCompanionBuilder,
    $$LocalReferralSummariesTableUpdateCompanionBuilder,
    (
      LocalReferralSummary,
      BaseReferences<_$AppDriftDatabase, $LocalReferralSummariesTable,
          LocalReferralSummary>
    ),
    LocalReferralSummary,
    PrefetchHooks Function()> {
  $$LocalReferralSummariesTableTableManager(
      _$AppDriftDatabase db, $LocalReferralSummariesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalReferralSummariesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalReferralSummariesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalReferralSummariesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<int> totalReferrals = const Value.absent(),
            Value<int> successfulReferrals = const Value.absent(),
            Value<double> totalPointsEarned = const Value.absent(),
            Value<double> availablePointsBalance = const Value.absent(),
            Value<DateTime> lastSyncedAt = const Value.absent(),
            Value<bool> needsSync = const Value.absent(),
          }) =>
              LocalReferralSummariesCompanion(
            isarId: isarId,
            userId: userId,
            totalReferrals: totalReferrals,
            successfulReferrals: successfulReferrals,
            totalPointsEarned: totalPointsEarned,
            availablePointsBalance: availablePointsBalance,
            lastSyncedAt: lastSyncedAt,
            needsSync: needsSync,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String userId,
            Value<int> totalReferrals = const Value.absent(),
            Value<int> successfulReferrals = const Value.absent(),
            Value<double> totalPointsEarned = const Value.absent(),
            Value<double> availablePointsBalance = const Value.absent(),
            Value<DateTime> lastSyncedAt = const Value.absent(),
            Value<bool> needsSync = const Value.absent(),
          }) =>
              LocalReferralSummariesCompanion.insert(
            isarId: isarId,
            userId: userId,
            totalReferrals: totalReferrals,
            successfulReferrals: successfulReferrals,
            totalPointsEarned: totalPointsEarned,
            availablePointsBalance: availablePointsBalance,
            lastSyncedAt: lastSyncedAt,
            needsSync: needsSync,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalReferralSummariesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDriftDatabase,
        $LocalReferralSummariesTable,
        LocalReferralSummary,
        $$LocalReferralSummariesTableFilterComposer,
        $$LocalReferralSummariesTableOrderingComposer,
        $$LocalReferralSummariesTableAnnotationComposer,
        $$LocalReferralSummariesTableCreateCompanionBuilder,
        $$LocalReferralSummariesTableUpdateCompanionBuilder,
        (
          LocalReferralSummary,
          BaseReferences<_$AppDriftDatabase, $LocalReferralSummariesTable,
              LocalReferralSummary>
        ),
        LocalReferralSummary,
        PrefetchHooks Function()>;
typedef $$LocalMessagesTableCreateCompanionBuilder = LocalMessagesCompanion
    Function({
  Value<int> isarId,
  required String messageId,
  required String chatRoomId,
  required String message,
  required String type,
  required String senderId,
  required String receiverId,
  required String status,
  Value<String> deletedByJson,
  required DateTime timestamp,
  required DateTime updatedAt,
  Value<bool> isPinned,
  Value<bool> isStarred,
  Value<int?> deletionTimestamp,
  Value<bool> isSynced,
  Value<int> version,
  Value<String?> repliedMessageText,
  Value<String?> repliedToMessageId,
  Value<String?> repliedToSenderId,
  Value<String?> repliedToMessageType,
  Value<bool?> isReply,
  Value<String?> mediaJson,
  Value<int?> giftPoints,
  Value<String?> sharedChatSettingsJson,
  Value<int?> sharedSettingsVersion,
  Value<String?> reaction,
});
typedef $$LocalMessagesTableUpdateCompanionBuilder = LocalMessagesCompanion
    Function({
  Value<int> isarId,
  Value<String> messageId,
  Value<String> chatRoomId,
  Value<String> message,
  Value<String> type,
  Value<String> senderId,
  Value<String> receiverId,
  Value<String> status,
  Value<String> deletedByJson,
  Value<DateTime> timestamp,
  Value<DateTime> updatedAt,
  Value<bool> isPinned,
  Value<bool> isStarred,
  Value<int?> deletionTimestamp,
  Value<bool> isSynced,
  Value<int> version,
  Value<String?> repliedMessageText,
  Value<String?> repliedToMessageId,
  Value<String?> repliedToSenderId,
  Value<String?> repliedToMessageType,
  Value<bool?> isReply,
  Value<String?> mediaJson,
  Value<int?> giftPoints,
  Value<String?> sharedChatSettingsJson,
  Value<int?> sharedSettingsVersion,
  Value<String?> reaction,
});

class $$LocalMessagesTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalMessagesTable> {
  $$LocalMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get messageId => $composableBuilder(
      column: $table.messageId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get senderId => $composableBuilder(
      column: $table.senderId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get receiverId => $composableBuilder(
      column: $table.receiverId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deletedByJson => $composableBuilder(
      column: $table.deletedByJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isStarred => $composableBuilder(
      column: $table.isStarred, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletionTimestamp => $composableBuilder(
      column: $table.deletionTimestamp,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repliedMessageText => $composableBuilder(
      column: $table.repliedMessageText,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repliedToMessageId => $composableBuilder(
      column: $table.repliedToMessageId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repliedToSenderId => $composableBuilder(
      column: $table.repliedToSenderId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repliedToMessageType => $composableBuilder(
      column: $table.repliedToMessageType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isReply => $composableBuilder(
      column: $table.isReply, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mediaJson => $composableBuilder(
      column: $table.mediaJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get giftPoints => $composableBuilder(
      column: $table.giftPoints, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sharedSettingsVersion => $composableBuilder(
      column: $table.sharedSettingsVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reaction => $composableBuilder(
      column: $table.reaction, builder: (column) => ColumnFilters(column));
}

class $$LocalMessagesTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalMessagesTable> {
  $$LocalMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get messageId => $composableBuilder(
      column: $table.messageId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get senderId => $composableBuilder(
      column: $table.senderId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get receiverId => $composableBuilder(
      column: $table.receiverId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deletedByJson => $composableBuilder(
      column: $table.deletedByJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isStarred => $composableBuilder(
      column: $table.isStarred, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletionTimestamp => $composableBuilder(
      column: $table.deletionTimestamp,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repliedMessageText => $composableBuilder(
      column: $table.repliedMessageText,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repliedToMessageId => $composableBuilder(
      column: $table.repliedToMessageId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repliedToSenderId => $composableBuilder(
      column: $table.repliedToSenderId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repliedToMessageType => $composableBuilder(
      column: $table.repliedToMessageType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isReply => $composableBuilder(
      column: $table.isReply, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mediaJson => $composableBuilder(
      column: $table.mediaJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get giftPoints => $composableBuilder(
      column: $table.giftPoints, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sharedSettingsVersion => $composableBuilder(
      column: $table.sharedSettingsVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reaction => $composableBuilder(
      column: $table.reaction, builder: (column) => ColumnOrderings(column));
}

class $$LocalMessagesTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalMessagesTable> {
  $$LocalMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get receiverId => $composableBuilder(
      column: $table.receiverId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get deletedByJson => $composableBuilder(
      column: $table.deletedByJson, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isStarred =>
      $composableBuilder(column: $table.isStarred, builder: (column) => column);

  GeneratedColumn<int> get deletionTimestamp => $composableBuilder(
      column: $table.deletionTimestamp, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get repliedMessageText => $composableBuilder(
      column: $table.repliedMessageText, builder: (column) => column);

  GeneratedColumn<String> get repliedToMessageId => $composableBuilder(
      column: $table.repliedToMessageId, builder: (column) => column);

  GeneratedColumn<String> get repliedToSenderId => $composableBuilder(
      column: $table.repliedToSenderId, builder: (column) => column);

  GeneratedColumn<String> get repliedToMessageType => $composableBuilder(
      column: $table.repliedToMessageType, builder: (column) => column);

  GeneratedColumn<bool> get isReply =>
      $composableBuilder(column: $table.isReply, builder: (column) => column);

  GeneratedColumn<String> get mediaJson =>
      $composableBuilder(column: $table.mediaJson, builder: (column) => column);

  GeneratedColumn<int> get giftPoints => $composableBuilder(
      column: $table.giftPoints, builder: (column) => column);

  GeneratedColumn<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson, builder: (column) => column);

  GeneratedColumn<int> get sharedSettingsVersion => $composableBuilder(
      column: $table.sharedSettingsVersion, builder: (column) => column);

  GeneratedColumn<String> get reaction =>
      $composableBuilder(column: $table.reaction, builder: (column) => column);
}

class $$LocalMessagesTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalMessagesTable,
    LocalMessage,
    $$LocalMessagesTableFilterComposer,
    $$LocalMessagesTableOrderingComposer,
    $$LocalMessagesTableAnnotationComposer,
    $$LocalMessagesTableCreateCompanionBuilder,
    $$LocalMessagesTableUpdateCompanionBuilder,
    (
      LocalMessage,
      BaseReferences<_$AppDriftDatabase, $LocalMessagesTable, LocalMessage>
    ),
    LocalMessage,
    PrefetchHooks Function()> {
  $$LocalMessagesTableTableManager(
      _$AppDriftDatabase db, $LocalMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> messageId = const Value.absent(),
            Value<String> chatRoomId = const Value.absent(),
            Value<String> message = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> senderId = const Value.absent(),
            Value<String> receiverId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> deletedByJson = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> isPinned = const Value.absent(),
            Value<bool> isStarred = const Value.absent(),
            Value<int?> deletionTimestamp = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String?> repliedMessageText = const Value.absent(),
            Value<String?> repliedToMessageId = const Value.absent(),
            Value<String?> repliedToSenderId = const Value.absent(),
            Value<String?> repliedToMessageType = const Value.absent(),
            Value<bool?> isReply = const Value.absent(),
            Value<String?> mediaJson = const Value.absent(),
            Value<int?> giftPoints = const Value.absent(),
            Value<String?> sharedChatSettingsJson = const Value.absent(),
            Value<int?> sharedSettingsVersion = const Value.absent(),
            Value<String?> reaction = const Value.absent(),
          }) =>
              LocalMessagesCompanion(
            isarId: isarId,
            messageId: messageId,
            chatRoomId: chatRoomId,
            message: message,
            type: type,
            senderId: senderId,
            receiverId: receiverId,
            status: status,
            deletedByJson: deletedByJson,
            timestamp: timestamp,
            updatedAt: updatedAt,
            isPinned: isPinned,
            isStarred: isStarred,
            deletionTimestamp: deletionTimestamp,
            isSynced: isSynced,
            version: version,
            repliedMessageText: repliedMessageText,
            repliedToMessageId: repliedToMessageId,
            repliedToSenderId: repliedToSenderId,
            repliedToMessageType: repliedToMessageType,
            isReply: isReply,
            mediaJson: mediaJson,
            giftPoints: giftPoints,
            sharedChatSettingsJson: sharedChatSettingsJson,
            sharedSettingsVersion: sharedSettingsVersion,
            reaction: reaction,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String messageId,
            required String chatRoomId,
            required String message,
            required String type,
            required String senderId,
            required String receiverId,
            required String status,
            Value<String> deletedByJson = const Value.absent(),
            required DateTime timestamp,
            required DateTime updatedAt,
            Value<bool> isPinned = const Value.absent(),
            Value<bool> isStarred = const Value.absent(),
            Value<int?> deletionTimestamp = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String?> repliedMessageText = const Value.absent(),
            Value<String?> repliedToMessageId = const Value.absent(),
            Value<String?> repliedToSenderId = const Value.absent(),
            Value<String?> repliedToMessageType = const Value.absent(),
            Value<bool?> isReply = const Value.absent(),
            Value<String?> mediaJson = const Value.absent(),
            Value<int?> giftPoints = const Value.absent(),
            Value<String?> sharedChatSettingsJson = const Value.absent(),
            Value<int?> sharedSettingsVersion = const Value.absent(),
            Value<String?> reaction = const Value.absent(),
          }) =>
              LocalMessagesCompanion.insert(
            isarId: isarId,
            messageId: messageId,
            chatRoomId: chatRoomId,
            message: message,
            type: type,
            senderId: senderId,
            receiverId: receiverId,
            status: status,
            deletedByJson: deletedByJson,
            timestamp: timestamp,
            updatedAt: updatedAt,
            isPinned: isPinned,
            isStarred: isStarred,
            deletionTimestamp: deletionTimestamp,
            isSynced: isSynced,
            version: version,
            repliedMessageText: repliedMessageText,
            repliedToMessageId: repliedToMessageId,
            repliedToSenderId: repliedToSenderId,
            repliedToMessageType: repliedToMessageType,
            isReply: isReply,
            mediaJson: mediaJson,
            giftPoints: giftPoints,
            sharedChatSettingsJson: sharedChatSettingsJson,
            sharedSettingsVersion: sharedSettingsVersion,
            reaction: reaction,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalMessagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalMessagesTable,
    LocalMessage,
    $$LocalMessagesTableFilterComposer,
    $$LocalMessagesTableOrderingComposer,
    $$LocalMessagesTableAnnotationComposer,
    $$LocalMessagesTableCreateCompanionBuilder,
    $$LocalMessagesTableUpdateCompanionBuilder,
    (
      LocalMessage,
      BaseReferences<_$AppDriftDatabase, $LocalMessagesTable, LocalMessage>
    ),
    LocalMessage,
    PrefetchHooks Function()>;
typedef $$LocalChatRoomsTableCreateCompanionBuilder = LocalChatRoomsCompanion
    Function({
  Value<int> isarId,
  required String chatRoomId,
  Value<String?> contactNickname,
  required String chatSettingsJson,
  required String sharedChatSettingsJson,
  required String sharedNotificationJson,
  Value<bool> isPinned,
  Value<bool> isMuted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$LocalChatRoomsTableUpdateCompanionBuilder = LocalChatRoomsCompanion
    Function({
  Value<int> isarId,
  Value<String> chatRoomId,
  Value<String?> contactNickname,
  Value<String> chatSettingsJson,
  Value<String> sharedChatSettingsJson,
  Value<String> sharedNotificationJson,
  Value<bool> isPinned,
  Value<bool> isMuted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$LocalChatRoomsTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalChatRoomsTable> {
  $$LocalChatRoomsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contactNickname => $composableBuilder(
      column: $table.contactNickname,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chatSettingsJson => $composableBuilder(
      column: $table.chatSettingsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedNotificationJson => $composableBuilder(
      column: $table.sharedNotificationJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isMuted => $composableBuilder(
      column: $table.isMuted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalChatRoomsTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalChatRoomsTable> {
  $$LocalChatRoomsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contactNickname => $composableBuilder(
      column: $table.contactNickname,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chatSettingsJson => $composableBuilder(
      column: $table.chatSettingsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedNotificationJson => $composableBuilder(
      column: $table.sharedNotificationJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isMuted => $composableBuilder(
      column: $table.isMuted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalChatRoomsTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalChatRoomsTable> {
  $$LocalChatRoomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get chatRoomId => $composableBuilder(
      column: $table.chatRoomId, builder: (column) => column);

  GeneratedColumn<String> get contactNickname => $composableBuilder(
      column: $table.contactNickname, builder: (column) => column);

  GeneratedColumn<String> get chatSettingsJson => $composableBuilder(
      column: $table.chatSettingsJson, builder: (column) => column);

  GeneratedColumn<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson, builder: (column) => column);

  GeneratedColumn<String> get sharedNotificationJson => $composableBuilder(
      column: $table.sharedNotificationJson, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isMuted =>
      $composableBuilder(column: $table.isMuted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalChatRoomsTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalChatRoomsTable,
    LocalChatRoom,
    $$LocalChatRoomsTableFilterComposer,
    $$LocalChatRoomsTableOrderingComposer,
    $$LocalChatRoomsTableAnnotationComposer,
    $$LocalChatRoomsTableCreateCompanionBuilder,
    $$LocalChatRoomsTableUpdateCompanionBuilder,
    (
      LocalChatRoom,
      BaseReferences<_$AppDriftDatabase, $LocalChatRoomsTable, LocalChatRoom>
    ),
    LocalChatRoom,
    PrefetchHooks Function()> {
  $$LocalChatRoomsTableTableManager(
      _$AppDriftDatabase db, $LocalChatRoomsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalChatRoomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalChatRoomsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalChatRoomsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> chatRoomId = const Value.absent(),
            Value<String?> contactNickname = const Value.absent(),
            Value<String> chatSettingsJson = const Value.absent(),
            Value<String> sharedChatSettingsJson = const Value.absent(),
            Value<String> sharedNotificationJson = const Value.absent(),
            Value<bool> isPinned = const Value.absent(),
            Value<bool> isMuted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              LocalChatRoomsCompanion(
            isarId: isarId,
            chatRoomId: chatRoomId,
            contactNickname: contactNickname,
            chatSettingsJson: chatSettingsJson,
            sharedChatSettingsJson: sharedChatSettingsJson,
            sharedNotificationJson: sharedNotificationJson,
            isPinned: isPinned,
            isMuted: isMuted,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String chatRoomId,
            Value<String?> contactNickname = const Value.absent(),
            required String chatSettingsJson,
            required String sharedChatSettingsJson,
            required String sharedNotificationJson,
            Value<bool> isPinned = const Value.absent(),
            Value<bool> isMuted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              LocalChatRoomsCompanion.insert(
            isarId: isarId,
            chatRoomId: chatRoomId,
            contactNickname: contactNickname,
            chatSettingsJson: chatSettingsJson,
            sharedChatSettingsJson: sharedChatSettingsJson,
            sharedNotificationJson: sharedNotificationJson,
            isPinned: isPinned,
            isMuted: isMuted,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalChatRoomsTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalChatRoomsTable,
    LocalChatRoom,
    $$LocalChatRoomsTableFilterComposer,
    $$LocalChatRoomsTableOrderingComposer,
    $$LocalChatRoomsTableAnnotationComposer,
    $$LocalChatRoomsTableCreateCompanionBuilder,
    $$LocalChatRoomsTableUpdateCompanionBuilder,
    (
      LocalChatRoom,
      BaseReferences<_$AppDriftDatabase, $LocalChatRoomsTable, LocalChatRoom>
    ),
    LocalChatRoom,
    PrefetchHooks Function()>;
typedef $$LocalGroupChatRoomsTableCreateCompanionBuilder
    = LocalGroupChatRoomsCompanion Function({
  Value<int> isarId,
  required String groupId,
  required String groupName,
  Value<String?> groupDescription,
  Value<String?> groupImageUrl,
  Value<String?> groupImageLocalPath,
  required String ownerId,
  required String chatSettingsJson,
  required String sharedChatSettingsJson,
  required String sharedNotificationJson,
  Value<bool> isPinned,
  Value<bool> isMuted,
  Value<bool> isArchived,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastMessageAt,
});
typedef $$LocalGroupChatRoomsTableUpdateCompanionBuilder
    = LocalGroupChatRoomsCompanion Function({
  Value<int> isarId,
  Value<String> groupId,
  Value<String> groupName,
  Value<String?> groupDescription,
  Value<String?> groupImageUrl,
  Value<String?> groupImageLocalPath,
  Value<String> ownerId,
  Value<String> chatSettingsJson,
  Value<String> sharedChatSettingsJson,
  Value<String> sharedNotificationJson,
  Value<bool> isPinned,
  Value<bool> isMuted,
  Value<bool> isArchived,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> lastMessageAt,
});

class $$LocalGroupChatRoomsTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalGroupChatRoomsTable> {
  $$LocalGroupChatRoomsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupName => $composableBuilder(
      column: $table.groupName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupDescription => $composableBuilder(
      column: $table.groupDescription,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupImageUrl => $composableBuilder(
      column: $table.groupImageUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupImageLocalPath => $composableBuilder(
      column: $table.groupImageLocalPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chatSettingsJson => $composableBuilder(
      column: $table.chatSettingsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedNotificationJson => $composableBuilder(
      column: $table.sharedNotificationJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isMuted => $composableBuilder(
      column: $table.isMuted, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastMessageAt => $composableBuilder(
      column: $table.lastMessageAt, builder: (column) => ColumnFilters(column));
}

class $$LocalGroupChatRoomsTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalGroupChatRoomsTable> {
  $$LocalGroupChatRoomsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupName => $composableBuilder(
      column: $table.groupName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupDescription => $composableBuilder(
      column: $table.groupDescription,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupImageUrl => $composableBuilder(
      column: $table.groupImageUrl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupImageLocalPath => $composableBuilder(
      column: $table.groupImageLocalPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chatSettingsJson => $composableBuilder(
      column: $table.chatSettingsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedNotificationJson => $composableBuilder(
      column: $table.sharedNotificationJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isMuted => $composableBuilder(
      column: $table.isMuted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastMessageAt => $composableBuilder(
      column: $table.lastMessageAt,
      builder: (column) => ColumnOrderings(column));
}

class $$LocalGroupChatRoomsTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalGroupChatRoomsTable> {
  $$LocalGroupChatRoomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get groupName =>
      $composableBuilder(column: $table.groupName, builder: (column) => column);

  GeneratedColumn<String> get groupDescription => $composableBuilder(
      column: $table.groupDescription, builder: (column) => column);

  GeneratedColumn<String> get groupImageUrl => $composableBuilder(
      column: $table.groupImageUrl, builder: (column) => column);

  GeneratedColumn<String> get groupImageLocalPath => $composableBuilder(
      column: $table.groupImageLocalPath, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get chatSettingsJson => $composableBuilder(
      column: $table.chatSettingsJson, builder: (column) => column);

  GeneratedColumn<String> get sharedChatSettingsJson => $composableBuilder(
      column: $table.sharedChatSettingsJson, builder: (column) => column);

  GeneratedColumn<String> get sharedNotificationJson => $composableBuilder(
      column: $table.sharedNotificationJson, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isMuted =>
      $composableBuilder(column: $table.isMuted, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastMessageAt => $composableBuilder(
      column: $table.lastMessageAt, builder: (column) => column);
}

class $$LocalGroupChatRoomsTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalGroupChatRoomsTable,
    LocalGroupChatRoom,
    $$LocalGroupChatRoomsTableFilterComposer,
    $$LocalGroupChatRoomsTableOrderingComposer,
    $$LocalGroupChatRoomsTableAnnotationComposer,
    $$LocalGroupChatRoomsTableCreateCompanionBuilder,
    $$LocalGroupChatRoomsTableUpdateCompanionBuilder,
    (
      LocalGroupChatRoom,
      BaseReferences<_$AppDriftDatabase, $LocalGroupChatRoomsTable,
          LocalGroupChatRoom>
    ),
    LocalGroupChatRoom,
    PrefetchHooks Function()> {
  $$LocalGroupChatRoomsTableTableManager(
      _$AppDriftDatabase db, $LocalGroupChatRoomsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalGroupChatRoomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalGroupChatRoomsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalGroupChatRoomsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String> groupName = const Value.absent(),
            Value<String?> groupDescription = const Value.absent(),
            Value<String?> groupImageUrl = const Value.absent(),
            Value<String?> groupImageLocalPath = const Value.absent(),
            Value<String> ownerId = const Value.absent(),
            Value<String> chatSettingsJson = const Value.absent(),
            Value<String> sharedChatSettingsJson = const Value.absent(),
            Value<String> sharedNotificationJson = const Value.absent(),
            Value<bool> isPinned = const Value.absent(),
            Value<bool> isMuted = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastMessageAt = const Value.absent(),
          }) =>
              LocalGroupChatRoomsCompanion(
            isarId: isarId,
            groupId: groupId,
            groupName: groupName,
            groupDescription: groupDescription,
            groupImageUrl: groupImageUrl,
            groupImageLocalPath: groupImageLocalPath,
            ownerId: ownerId,
            chatSettingsJson: chatSettingsJson,
            sharedChatSettingsJson: sharedChatSettingsJson,
            sharedNotificationJson: sharedNotificationJson,
            isPinned: isPinned,
            isMuted: isMuted,
            isArchived: isArchived,
            createdAt: createdAt,
            updatedAt: updatedAt,
            lastMessageAt: lastMessageAt,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String groupId,
            required String groupName,
            Value<String?> groupDescription = const Value.absent(),
            Value<String?> groupImageUrl = const Value.absent(),
            Value<String?> groupImageLocalPath = const Value.absent(),
            required String ownerId,
            required String chatSettingsJson,
            required String sharedChatSettingsJson,
            required String sharedNotificationJson,
            Value<bool> isPinned = const Value.absent(),
            Value<bool> isMuted = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> lastMessageAt = const Value.absent(),
          }) =>
              LocalGroupChatRoomsCompanion.insert(
            isarId: isarId,
            groupId: groupId,
            groupName: groupName,
            groupDescription: groupDescription,
            groupImageUrl: groupImageUrl,
            groupImageLocalPath: groupImageLocalPath,
            ownerId: ownerId,
            chatSettingsJson: chatSettingsJson,
            sharedChatSettingsJson: sharedChatSettingsJson,
            sharedNotificationJson: sharedNotificationJson,
            isPinned: isPinned,
            isMuted: isMuted,
            isArchived: isArchived,
            createdAt: createdAt,
            updatedAt: updatedAt,
            lastMessageAt: lastMessageAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalGroupChatRoomsTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalGroupChatRoomsTable,
    LocalGroupChatRoom,
    $$LocalGroupChatRoomsTableFilterComposer,
    $$LocalGroupChatRoomsTableOrderingComposer,
    $$LocalGroupChatRoomsTableAnnotationComposer,
    $$LocalGroupChatRoomsTableCreateCompanionBuilder,
    $$LocalGroupChatRoomsTableUpdateCompanionBuilder,
    (
      LocalGroupChatRoom,
      BaseReferences<_$AppDriftDatabase, $LocalGroupChatRoomsTable,
          LocalGroupChatRoom>
    ),
    LocalGroupChatRoom,
    PrefetchHooks Function()>;
typedef $$LocalGroupMessagesTableCreateCompanionBuilder
    = LocalGroupMessagesCompanion Function({
  Value<int> isarId,
  required String message,
  required String type,
  required String senderId,
  required String groupId,
  required String messageId,
  Value<String?> reaction,
  Value<String?> reactionsJson,
  Value<String?> memberStatusesJson,
  Value<int?> giftPoints,
  required String status,
  Value<String?> deletedByJson,
  required DateTime timestamp,
  Value<int?> deletionTimestamp,
  Value<bool> isPinned,
  Value<bool> isStarred,
  Value<bool> isSynced,
  Value<int> version,
  Value<DateTime> updatedAt,
  Value<String?> mediaJson,
  Value<String?> repliedToMessageId,
  Value<String?> repliedMessageText,
  Value<String?> repliedToSenderId,
  Value<String?> repliedToMessageType,
  Value<bool?> isReply,
});
typedef $$LocalGroupMessagesTableUpdateCompanionBuilder
    = LocalGroupMessagesCompanion Function({
  Value<int> isarId,
  Value<String> message,
  Value<String> type,
  Value<String> senderId,
  Value<String> groupId,
  Value<String> messageId,
  Value<String?> reaction,
  Value<String?> reactionsJson,
  Value<String?> memberStatusesJson,
  Value<int?> giftPoints,
  Value<String> status,
  Value<String?> deletedByJson,
  Value<DateTime> timestamp,
  Value<int?> deletionTimestamp,
  Value<bool> isPinned,
  Value<bool> isStarred,
  Value<bool> isSynced,
  Value<int> version,
  Value<DateTime> updatedAt,
  Value<String?> mediaJson,
  Value<String?> repliedToMessageId,
  Value<String?> repliedMessageText,
  Value<String?> repliedToSenderId,
  Value<String?> repliedToMessageType,
  Value<bool?> isReply,
});

class $$LocalGroupMessagesTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalGroupMessagesTable> {
  $$LocalGroupMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get senderId => $composableBuilder(
      column: $table.senderId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get messageId => $composableBuilder(
      column: $table.messageId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reaction => $composableBuilder(
      column: $table.reaction, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reactionsJson => $composableBuilder(
      column: $table.reactionsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memberStatusesJson => $composableBuilder(
      column: $table.memberStatusesJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get giftPoints => $composableBuilder(
      column: $table.giftPoints, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deletedByJson => $composableBuilder(
      column: $table.deletedByJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletionTimestamp => $composableBuilder(
      column: $table.deletionTimestamp,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isStarred => $composableBuilder(
      column: $table.isStarred, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mediaJson => $composableBuilder(
      column: $table.mediaJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repliedToMessageId => $composableBuilder(
      column: $table.repliedToMessageId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repliedMessageText => $composableBuilder(
      column: $table.repliedMessageText,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repliedToSenderId => $composableBuilder(
      column: $table.repliedToSenderId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repliedToMessageType => $composableBuilder(
      column: $table.repliedToMessageType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isReply => $composableBuilder(
      column: $table.isReply, builder: (column) => ColumnFilters(column));
}

class $$LocalGroupMessagesTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalGroupMessagesTable> {
  $$LocalGroupMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get senderId => $composableBuilder(
      column: $table.senderId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get messageId => $composableBuilder(
      column: $table.messageId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reaction => $composableBuilder(
      column: $table.reaction, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reactionsJson => $composableBuilder(
      column: $table.reactionsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memberStatusesJson => $composableBuilder(
      column: $table.memberStatusesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get giftPoints => $composableBuilder(
      column: $table.giftPoints, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deletedByJson => $composableBuilder(
      column: $table.deletedByJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletionTimestamp => $composableBuilder(
      column: $table.deletionTimestamp,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPinned => $composableBuilder(
      column: $table.isPinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isStarred => $composableBuilder(
      column: $table.isStarred, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mediaJson => $composableBuilder(
      column: $table.mediaJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repliedToMessageId => $composableBuilder(
      column: $table.repliedToMessageId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repliedMessageText => $composableBuilder(
      column: $table.repliedMessageText,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repliedToSenderId => $composableBuilder(
      column: $table.repliedToSenderId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repliedToMessageType => $composableBuilder(
      column: $table.repliedToMessageType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isReply => $composableBuilder(
      column: $table.isReply, builder: (column) => ColumnOrderings(column));
}

class $$LocalGroupMessagesTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalGroupMessagesTable> {
  $$LocalGroupMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get reaction =>
      $composableBuilder(column: $table.reaction, builder: (column) => column);

  GeneratedColumn<String> get reactionsJson => $composableBuilder(
      column: $table.reactionsJson, builder: (column) => column);

  GeneratedColumn<String> get memberStatusesJson => $composableBuilder(
      column: $table.memberStatusesJson, builder: (column) => column);

  GeneratedColumn<int> get giftPoints => $composableBuilder(
      column: $table.giftPoints, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get deletedByJson => $composableBuilder(
      column: $table.deletedByJson, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<int> get deletionTimestamp => $composableBuilder(
      column: $table.deletionTimestamp, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isStarred =>
      $composableBuilder(column: $table.isStarred, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get mediaJson =>
      $composableBuilder(column: $table.mediaJson, builder: (column) => column);

  GeneratedColumn<String> get repliedToMessageId => $composableBuilder(
      column: $table.repliedToMessageId, builder: (column) => column);

  GeneratedColumn<String> get repliedMessageText => $composableBuilder(
      column: $table.repliedMessageText, builder: (column) => column);

  GeneratedColumn<String> get repliedToSenderId => $composableBuilder(
      column: $table.repliedToSenderId, builder: (column) => column);

  GeneratedColumn<String> get repliedToMessageType => $composableBuilder(
      column: $table.repliedToMessageType, builder: (column) => column);

  GeneratedColumn<bool> get isReply =>
      $composableBuilder(column: $table.isReply, builder: (column) => column);
}

class $$LocalGroupMessagesTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalGroupMessagesTable,
    LocalGroupMessage,
    $$LocalGroupMessagesTableFilterComposer,
    $$LocalGroupMessagesTableOrderingComposer,
    $$LocalGroupMessagesTableAnnotationComposer,
    $$LocalGroupMessagesTableCreateCompanionBuilder,
    $$LocalGroupMessagesTableUpdateCompanionBuilder,
    (
      LocalGroupMessage,
      BaseReferences<_$AppDriftDatabase, $LocalGroupMessagesTable,
          LocalGroupMessage>
    ),
    LocalGroupMessage,
    PrefetchHooks Function()> {
  $$LocalGroupMessagesTableTableManager(
      _$AppDriftDatabase db, $LocalGroupMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalGroupMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalGroupMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalGroupMessagesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> message = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> senderId = const Value.absent(),
            Value<String> groupId = const Value.absent(),
            Value<String> messageId = const Value.absent(),
            Value<String?> reaction = const Value.absent(),
            Value<String?> reactionsJson = const Value.absent(),
            Value<String?> memberStatusesJson = const Value.absent(),
            Value<int?> giftPoints = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> deletedByJson = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<int?> deletionTimestamp = const Value.absent(),
            Value<bool> isPinned = const Value.absent(),
            Value<bool> isStarred = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<String?> mediaJson = const Value.absent(),
            Value<String?> repliedToMessageId = const Value.absent(),
            Value<String?> repliedMessageText = const Value.absent(),
            Value<String?> repliedToSenderId = const Value.absent(),
            Value<String?> repliedToMessageType = const Value.absent(),
            Value<bool?> isReply = const Value.absent(),
          }) =>
              LocalGroupMessagesCompanion(
            isarId: isarId,
            message: message,
            type: type,
            senderId: senderId,
            groupId: groupId,
            messageId: messageId,
            reaction: reaction,
            reactionsJson: reactionsJson,
            memberStatusesJson: memberStatusesJson,
            giftPoints: giftPoints,
            status: status,
            deletedByJson: deletedByJson,
            timestamp: timestamp,
            deletionTimestamp: deletionTimestamp,
            isPinned: isPinned,
            isStarred: isStarred,
            isSynced: isSynced,
            version: version,
            updatedAt: updatedAt,
            mediaJson: mediaJson,
            repliedToMessageId: repliedToMessageId,
            repliedMessageText: repliedMessageText,
            repliedToSenderId: repliedToSenderId,
            repliedToMessageType: repliedToMessageType,
            isReply: isReply,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String message,
            required String type,
            required String senderId,
            required String groupId,
            required String messageId,
            Value<String?> reaction = const Value.absent(),
            Value<String?> reactionsJson = const Value.absent(),
            Value<String?> memberStatusesJson = const Value.absent(),
            Value<int?> giftPoints = const Value.absent(),
            required String status,
            Value<String?> deletedByJson = const Value.absent(),
            required DateTime timestamp,
            Value<int?> deletionTimestamp = const Value.absent(),
            Value<bool> isPinned = const Value.absent(),
            Value<bool> isStarred = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<String?> mediaJson = const Value.absent(),
            Value<String?> repliedToMessageId = const Value.absent(),
            Value<String?> repliedMessageText = const Value.absent(),
            Value<String?> repliedToSenderId = const Value.absent(),
            Value<String?> repliedToMessageType = const Value.absent(),
            Value<bool?> isReply = const Value.absent(),
          }) =>
              LocalGroupMessagesCompanion.insert(
            isarId: isarId,
            message: message,
            type: type,
            senderId: senderId,
            groupId: groupId,
            messageId: messageId,
            reaction: reaction,
            reactionsJson: reactionsJson,
            memberStatusesJson: memberStatusesJson,
            giftPoints: giftPoints,
            status: status,
            deletedByJson: deletedByJson,
            timestamp: timestamp,
            deletionTimestamp: deletionTimestamp,
            isPinned: isPinned,
            isStarred: isStarred,
            isSynced: isSynced,
            version: version,
            updatedAt: updatedAt,
            mediaJson: mediaJson,
            repliedToMessageId: repliedToMessageId,
            repliedMessageText: repliedMessageText,
            repliedToSenderId: repliedToSenderId,
            repliedToMessageType: repliedToMessageType,
            isReply: isReply,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalGroupMessagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalGroupMessagesTable,
    LocalGroupMessage,
    $$LocalGroupMessagesTableFilterComposer,
    $$LocalGroupMessagesTableOrderingComposer,
    $$LocalGroupMessagesTableAnnotationComposer,
    $$LocalGroupMessagesTableCreateCompanionBuilder,
    $$LocalGroupMessagesTableUpdateCompanionBuilder,
    (
      LocalGroupMessage,
      BaseReferences<_$AppDriftDatabase, $LocalGroupMessagesTable,
          LocalGroupMessage>
    ),
    LocalGroupMessage,
    PrefetchHooks Function()>;
typedef $$LocalNotificationsTableCreateCompanionBuilder
    = LocalNotificationsCompanion Function({
  Value<int> isarId,
  required String notificationId,
  required String title,
  required String body,
  Value<String?> imageUrl,
  required String category,
  required String type,
  required DateTime timestamp,
  Value<bool> isRead,
  Value<bool> isDeleted,
  Value<String?> navigationRoute,
  Value<String?> navigationData,
  Value<String?> senderId,
  Value<String?> senderName,
  Value<String?> senderImageUrl,
  Value<String?> actionData,
});
typedef $$LocalNotificationsTableUpdateCompanionBuilder
    = LocalNotificationsCompanion Function({
  Value<int> isarId,
  Value<String> notificationId,
  Value<String> title,
  Value<String> body,
  Value<String?> imageUrl,
  Value<String> category,
  Value<String> type,
  Value<DateTime> timestamp,
  Value<bool> isRead,
  Value<bool> isDeleted,
  Value<String?> navigationRoute,
  Value<String?> navigationData,
  Value<String?> senderId,
  Value<String?> senderName,
  Value<String?> senderImageUrl,
  Value<String?> actionData,
});

class $$LocalNotificationsTableFilterComposer
    extends Composer<_$AppDriftDatabase, $LocalNotificationsTable> {
  $$LocalNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notificationId => $composableBuilder(
      column: $table.notificationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isRead => $composableBuilder(
      column: $table.isRead, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get navigationRoute => $composableBuilder(
      column: $table.navigationRoute,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get navigationData => $composableBuilder(
      column: $table.navigationData,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get senderId => $composableBuilder(
      column: $table.senderId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get senderName => $composableBuilder(
      column: $table.senderName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get senderImageUrl => $composableBuilder(
      column: $table.senderImageUrl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionData => $composableBuilder(
      column: $table.actionData, builder: (column) => ColumnFilters(column));
}

class $$LocalNotificationsTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $LocalNotificationsTable> {
  $$LocalNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get isarId => $composableBuilder(
      column: $table.isarId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notificationId => $composableBuilder(
      column: $table.notificationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isRead => $composableBuilder(
      column: $table.isRead, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get navigationRoute => $composableBuilder(
      column: $table.navigationRoute,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get navigationData => $composableBuilder(
      column: $table.navigationData,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get senderId => $composableBuilder(
      column: $table.senderId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get senderName => $composableBuilder(
      column: $table.senderName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get senderImageUrl => $composableBuilder(
      column: $table.senderImageUrl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionData => $composableBuilder(
      column: $table.actionData, builder: (column) => ColumnOrderings(column));
}

class $$LocalNotificationsTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $LocalNotificationsTable> {
  $$LocalNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get isarId =>
      $composableBuilder(column: $table.isarId, builder: (column) => column);

  GeneratedColumn<String> get notificationId => $composableBuilder(
      column: $table.notificationId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<String> get navigationRoute => $composableBuilder(
      column: $table.navigationRoute, builder: (column) => column);

  GeneratedColumn<String> get navigationData => $composableBuilder(
      column: $table.navigationData, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get senderName => $composableBuilder(
      column: $table.senderName, builder: (column) => column);

  GeneratedColumn<String> get senderImageUrl => $composableBuilder(
      column: $table.senderImageUrl, builder: (column) => column);

  GeneratedColumn<String> get actionData => $composableBuilder(
      column: $table.actionData, builder: (column) => column);
}

class $$LocalNotificationsTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $LocalNotificationsTable,
    LocalNotification,
    $$LocalNotificationsTableFilterComposer,
    $$LocalNotificationsTableOrderingComposer,
    $$LocalNotificationsTableAnnotationComposer,
    $$LocalNotificationsTableCreateCompanionBuilder,
    $$LocalNotificationsTableUpdateCompanionBuilder,
    (
      LocalNotification,
      BaseReferences<_$AppDriftDatabase, $LocalNotificationsTable,
          LocalNotification>
    ),
    LocalNotification,
    PrefetchHooks Function()> {
  $$LocalNotificationsTableTableManager(
      _$AppDriftDatabase db, $LocalNotificationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalNotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalNotificationsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            Value<String> notificationId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> navigationRoute = const Value.absent(),
            Value<String?> navigationData = const Value.absent(),
            Value<String?> senderId = const Value.absent(),
            Value<String?> senderName = const Value.absent(),
            Value<String?> senderImageUrl = const Value.absent(),
            Value<String?> actionData = const Value.absent(),
          }) =>
              LocalNotificationsCompanion(
            isarId: isarId,
            notificationId: notificationId,
            title: title,
            body: body,
            imageUrl: imageUrl,
            category: category,
            type: type,
            timestamp: timestamp,
            isRead: isRead,
            isDeleted: isDeleted,
            navigationRoute: navigationRoute,
            navigationData: navigationData,
            senderId: senderId,
            senderName: senderName,
            senderImageUrl: senderImageUrl,
            actionData: actionData,
          ),
          createCompanionCallback: ({
            Value<int> isarId = const Value.absent(),
            required String notificationId,
            required String title,
            required String body,
            Value<String?> imageUrl = const Value.absent(),
            required String category,
            required String type,
            required DateTime timestamp,
            Value<bool> isRead = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> navigationRoute = const Value.absent(),
            Value<String?> navigationData = const Value.absent(),
            Value<String?> senderId = const Value.absent(),
            Value<String?> senderName = const Value.absent(),
            Value<String?> senderImageUrl = const Value.absent(),
            Value<String?> actionData = const Value.absent(),
          }) =>
              LocalNotificationsCompanion.insert(
            isarId: isarId,
            notificationId: notificationId,
            title: title,
            body: body,
            imageUrl: imageUrl,
            category: category,
            type: type,
            timestamp: timestamp,
            isRead: isRead,
            isDeleted: isDeleted,
            navigationRoute: navigationRoute,
            navigationData: navigationData,
            senderId: senderId,
            senderName: senderName,
            senderImageUrl: senderImageUrl,
            actionData: actionData,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalNotificationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $LocalNotificationsTable,
    LocalNotification,
    $$LocalNotificationsTableFilterComposer,
    $$LocalNotificationsTableOrderingComposer,
    $$LocalNotificationsTableAnnotationComposer,
    $$LocalNotificationsTableCreateCompanionBuilder,
    $$LocalNotificationsTableUpdateCompanionBuilder,
    (
      LocalNotification,
      BaseReferences<_$AppDriftDatabase, $LocalNotificationsTable,
          LocalNotification>
    ),
    LocalNotification,
    PrefetchHooks Function()>;

class $AppDriftDatabaseManager {
  final _$AppDriftDatabase _db;
  $AppDriftDatabaseManager(this._db);
  $$LocalUserProfilesTableTableManager get localUserProfiles =>
      $$LocalUserProfilesTableTableManager(_db, _db.localUserProfiles);
  $$LocalStarredMessagesTableTableManager get localStarredMessages =>
      $$LocalStarredMessagesTableTableManager(_db, _db.localStarredMessages);
  $$LocalOutboxItemsTableTableManager get localOutboxItems =>
      $$LocalOutboxItemsTableTableManager(_db, _db.localOutboxItems);
  $$LocalAppSettingsTablesTableTableManager get localAppSettingsTables =>
      $$LocalAppSettingsTablesTableTableManager(
          _db, _db.localAppSettingsTables);
  $$LocalCallLogModelsTableTableManager get localCallLogModels =>
      $$LocalCallLogModelsTableTableManager(_db, _db.localCallLogModels);
  $$LocalChatParticipantsTableTableManager get localChatParticipants =>
      $$LocalChatParticipantsTableTableManager(_db, _db.localChatParticipants);
  $$LocalAuthUsersTableTableManager get localAuthUsers =>
      $$LocalAuthUsersTableTableManager(_db, _db.localAuthUsers);
  $$LocalSubscriptionPlansTableTableManager get localSubscriptionPlans =>
      $$LocalSubscriptionPlansTableTableManager(
          _db, _db.localSubscriptionPlans);
  $$LocalDraftMessagesTableTableManager get localDraftMessages =>
      $$LocalDraftMessagesTableTableManager(_db, _db.localDraftMessages);
  $$LocalReferralModelsTableTableManager get localReferralModels =>
      $$LocalReferralModelsTableTableManager(_db, _db.localReferralModels);
  $$LocalRewardLedgersTableTableManager get localRewardLedgers =>
      $$LocalRewardLedgersTableTableManager(_db, _db.localRewardLedgers);
  $$LocalReferralSummariesTableTableManager get localReferralSummaries =>
      $$LocalReferralSummariesTableTableManager(
          _db, _db.localReferralSummaries);
  $$LocalMessagesTableTableManager get localMessages =>
      $$LocalMessagesTableTableManager(_db, _db.localMessages);
  $$LocalChatRoomsTableTableManager get localChatRooms =>
      $$LocalChatRoomsTableTableManager(_db, _db.localChatRooms);
  $$LocalGroupChatRoomsTableTableManager get localGroupChatRooms =>
      $$LocalGroupChatRoomsTableTableManager(_db, _db.localGroupChatRooms);
  $$LocalGroupMessagesTableTableManager get localGroupMessages =>
      $$LocalGroupMessagesTableTableManager(_db, _db.localGroupMessages);
  $$LocalNotificationsTableTableManager get localNotifications =>
      $$LocalNotificationsTableTableManager(_db, _db.localNotifications);
}
