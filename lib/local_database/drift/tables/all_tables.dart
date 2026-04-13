// Drift table definitions for all Chattick local database models
// Converted from Isar to Drift ORM structure
//
// Important Notes:
// - Isar @embedded objects are stored as JSON strings in Drift
// - Isar backreferences (IsarLinks) become foreign key relationships
// - All nullable fields use .nullable()() in Drift

import 'package:drift/drift.dart';

// ============================================================================
// LOCAL USER PROFILE TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_user_profile.dart
// Critical: This table has extensive fields mirroring Firestore Users document

class LocalUserProfiles extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get userId => text().unique()(); // uid or phoneNumber, unique

  // Legacy fields (kept for backward compatibility)
  TextColumn get name => text().nullable()();
  TextColumn get bio => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();

  // Presence
  BoolColumn get online => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastSeen => dateTime().nullable()();

  // Versioning for conflict resolution
  IntColumn get profileVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  // Identity & status
  TextColumn get username => text().nullable()();
  TextColumn get status => text().nullable()();
  IntColumn get points => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  IntColumn get messageCount => integer().nullable()();
  IntColumn get callMinutes => integer().nullable()();

  // Email (encrypted upstream)
  TextColumn get emailEncrypted => text().nullable()();
  TextColumn get emailPrivacy => text().nullable()();
  BoolColumn get emailIsVerified => boolean().nullable()();
  BoolColumn get emailCanFind => boolean().nullable()();

  // Phone
  TextColumn get phoneNumber => text().nullable()();
  TextColumn get phoneDialCode => text().nullable()();
  BoolColumn get phoneCanFind => boolean().nullable()();

  // Name with privacy
  TextColumn get fullName => text().nullable()();
  TextColumn get namePrivacy => text().nullable()();

  // Address / Bio / DOB with privacy & encryption
  TextColumn get addressEncrypted => text().nullable()();
  TextColumn get addressPrivacy => text().nullable()();
  TextColumn get bioEncrypted => text().nullable()();
  TextColumn get bioPrivacy => text().nullable()();
  TextColumn get dobEncrypted => text().nullable()();
  TextColumn get dobPrivacy => text().nullable()();

  // Profile image with privacy
  TextColumn get profileImageUrl => text().nullable()();
  TextColumn get profileImageIv => text().nullable()();
  TextColumn get profileImagePrivacy => text().nullable()();
  TextColumn get profileImageLocalPath => text().nullable()();

  // Gender
  TextColumn get gender => text().nullable()();

  // Subscription
  BoolColumn get subscriptionStatus => boolean().nullable()();
  TextColumn get subscriptionPlanJson => text().nullable()();

  // Contact request permission
  TextColumn get contactRequestPermission => text().nullable()();

  // MFA
  BoolColumn get mfaEnabled => boolean().nullable()();
  TextColumn get mfaFactorsJson => text().nullable()(); // JSON array as string

  @override
  String get tableName => 'local_user_profiles';
}

// ============================================================================
// LOCAL STARRED MESSAGE TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_starred_message.dart
// Tracks which messages user has starred, for offline-first access

class LocalStarredMessages extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get userId => text()(); // User who starred the message
  TextColumn get chatRoomId => text()(); // Chat room or group ID
  TextColumn get messageId => text()(); // Message ID

  BoolColumn get isGroup => boolean()(); // Whether this is a group message

  IntColumn get starredAt => integer()(); // Timestamp in milliseconds

  TextColumn get compositeKey =>
      text().unique()(); // userId:chatRoomId:messageId

  @override
  String get tableName => 'local_starred_messages';
}

// ============================================================================
// LOCAL OUTBOX ITEM TABLE (CRITICAL - Offline-first queue)
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_outbox_item.dart
// This table is CRITICAL for offline-first sync - do not modify lightly

class LocalOutboxItems extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get entityType => text()(); // message/profile/settings/participant
  TextColumn get entityId => text().nullable()(); // Optional for dedup

  // JSON payload to be pushed to Firebase
  TextColumn get payloadJson => text()();

  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  // Optional snapshot of local entity before this change (for revert logic)
  TextColumn get preChangeSnapshotJson => text().nullable()();

  // Priority: 2=HIGH (urgent), 1=MEDIUM (default), 0=LOW (non-urgent)
  IntColumn get priority => integer().withDefault(const Constant(1))();

  // Maximum attempts before permanent failure
  IntColumn get maxAttempts => integer().withDefault(const Constant(5))();

  // Deadline after which we give up
  DateTimeColumn get giveUpAt => dateTime().nullable()();

  @override
  String get tableName => 'local_outbox_items';
}

// ============================================================================
// LOCAL APP SETTINGS TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_app_settings.dart
// User-specific app settings and preferences

class LocalAppSettingsTables extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get userId => text().unique()(); // User-specific settings

  // Notifications
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get messagePreviews =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get callNotifications =>
      boolean().withDefault(const Constant(true))();

  // Privacy
  BoolColumn get showLastSeen => boolean().withDefault(const Constant(true))();
  BoolColumn get showProfilePhoto =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get showStatus => boolean().withDefault(const Constant(true))();

  // Chat defaults
  RealColumn get chatFontSize => real().withDefault(const Constant(14.0))();
  TextColumn get wallpaper => text().withDefault(const Constant(''))();

  // Versioning & sync
  IntColumn get version => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  String get tableName => 'local_app_settings';
}

// ============================================================================
// LOCAL CALL LOG TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_call_log_model.dart
// Offline-first persisted call log with minimal normalized fields

class LocalCallLogModels extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get callId => text().unique()(); // Shared with remote, unique
  TextColumn get ownerId => text()(); // Current logged-in user

  // Participants
  TextColumn get callerId => text().nullable()();
  TextColumn get calleeId => text().nullable()();

  // Direction relative to owner
  BoolColumn get isOutgoing => boolean()();

  // Timestamps
  DateTimeColumn get timestamp => dateTime()(); // Call start time (in ms)
  DateTimeColumn get updatedAt => dateTime()(); // For conflict resolution

  // Duration & status
  IntColumn get durationSeconds => integer().nullable()();
  TextColumn get status =>
      text()(); // missed/answered/rejected/outgoing/ended/failed
  TextColumn get callType => text()(); // voice/video

  // Group call info
  BoolColumn get isGroup => boolean().withDefault(const Constant(false))();
  TextColumn get contactId => text().nullable()(); // Group ID for group calls

  // Sync status
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  String get tableName => 'local_call_log_models';
}

// ============================================================================
// LOCAL CHAT PARTICIPANT TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_chat_participant.dart
// Tracks group members and their roles

class LocalChatParticipants extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get chatRoomId => text()(); // Group/chat ID
  TextColumn get userId => text()(); // Participant user ID

  TextColumn get role =>
      text().withDefault(const Constant('member'))(); // admin/owner/member
  BoolColumn get muted => boolean().withDefault(const Constant(false))();
  TextColumn get customNickname => text().nullable()();

  DateTimeColumn get joinedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override
  String get tableName => 'local_chat_participants';
}

// ============================================================================
// LOCAL AUTH USER TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_auth_user.dart
// Cached Firebase auth information

class LocalAuthUsers extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get uid => text().unique()();
  TextColumn get phoneNumber => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get displayName => text().nullable()();
  TextColumn get photoURL => text().nullable()();

  // Provider info (stored as JSON array)
  TextColumn get providerIdsJson => text().withDefault(const Constant('[]'))();

  // Tokens
  TextColumn get idToken => text().nullable()();
  TextColumn get refreshToken => text().nullable()();
  DateTimeColumn get tokenExpiry => dateTime().nullable()();

  // Timestamps
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  // Multi-account support
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  String get tableName => 'local_auth_users';
}

// ============================================================================
// LOCAL SUBSCRIPTION PLAN TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_subscription_plan.dart
// Extensive fields mirroring Firestore subscription plan document

class LocalSubscriptionPlans extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get planId => text().unique()(); // Firestore/admin ID
  TextColumn get planName => text()();
  TextColumn get type => text()(); // monthly/annual/weekly
  RealColumn get price => real()();
  TextColumn get formattedPriceLabel => text().nullable()();
  TextColumn get tier =>
      text().nullable()(); // freemium/standard/premium/custom

  // Limits
  IntColumn get monthlyMessageLimit => integer().nullable()();
  IntColumn get monthlyCallMinutesLimit => integer().nullable()();
  IntColumn get videoCallMinutesLimit => integer().nullable()();
  IntColumn get maxFileSizeMB => integer().nullable()();
  IntColumn get storageQuotaMB => integer().nullable()();
  IntColumn get monthlyDownloadQuotaMB => integer().nullable()();
  IntColumn get devicesAllowed => integer().nullable()();

  // Referral & earnings
  IntColumn get monthlyReferralLimit => integer().nullable()();
  RealColumn get monthlyEarningsCapUSD => real().nullable()();
  RealColumn get withdrawalMaxAmountUSD => real().nullable()();
  IntColumn get withdrawalMaxFrequencyPerMonth => integer().nullable()();
  IntColumn get withdrawalMinPoints => integer().nullable()();

  // Features
  BoolColumn get giftsCanSend => boolean().nullable()();
  BoolColumn get giftsCanReceive => boolean().nullable()();
  TextColumn get giftLevel => text().nullable()();
  TextColumn get customizationLevel => text().nullable()();
  TextColumn get supportLevel => text().nullable()();
  BoolColumn get earlyAccess => boolean().nullable()();
  TextColumn get contestAccessLevel => text().nullable()();
  BoolColumn get noAds => boolean().nullable()();
  BoolColumn get noDataSelling => boolean().nullable()();
  BoolColumn get minimalDataCollection => boolean().nullable()();
  BoolColumn get dataOwnershipCompliance => boolean().nullable()();
  BoolColumn get encryptedMessaging => boolean().nullable()();
  BoolColumn get groupMessaging => boolean().nullable()();
  BoolColumn get customContactLists => boolean().nullable()();

  // Status & integration
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get revenueCatProductId => text().nullable()();
  TextColumn get revenueCatEntitlementId => text().nullable()();
  TextColumn get featuresJson =>
      text().withDefault(const Constant('[]'))(); // JSON array

  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  String get tableName => 'local_subscription_plans';
}

// ============================================================================
// LOCAL DRAFT MESSAGE TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_draft_message.dart
// Stores draft messages per chat room

class LocalDraftMessages extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get chatRoomId => text()();
  BoolColumn get isGroup => boolean()();

  TextColumn get messageText =>
      text()(); // Renamed from 'text' to avoid Drift method conflict

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  String get tableName => 'local_draft_messages';
}

// ============================================================================
// LOCAL REFERRAL MODEL TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_referral_model.dart
// Tracks referral relationships and rewards

class LocalReferralModels extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get referralId => text().unique()();
  TextColumn get inviterId => text()(); // Person who referred
  TextColumn get inviteeId =>
      text()(); // Person who was referred (nullable until accepted)

  TextColumn get inviteeName => text()();
  TextColumn get referralCode => text()();
  TextColumn get method => text()(); // install_referrer/universal_link/manual

  RealColumn get rewardEarned => real()();
  RealColumn get pointsEarned =>
      real()(); // Primary field for points-based system
  TextColumn get purchaseType =>
      text().nullable()(); // points_purchase/subscription_basic/etc

  BoolColumn get fraudFlag => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastSyncedAt =>
      dateTime().withDefault(currentDateAndTime)();
  BoolColumn get needsSync => boolean().withDefault(const Constant(false))();

  @override
  String get tableName => 'local_referral_models';
}

// ============================================================================
// LOCAL REWARD LEDGER TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_referral_model.dart
// Tracks reward ledger entries

class LocalRewardLedgers extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get entryId => text().unique()();
  TextColumn get userId => text()();

  RealColumn get points => real()();
  TextColumn get source => text()(); // referral/purchase/gift/etc
  TextColumn get sourceId => text().nullable()();

  TextColumn get status => text()(); // pending/credited/redeemed/forfeited

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get lastSyncedAt =>
      dateTime().withDefault(currentDateAndTime)();
  BoolColumn get needsSync => boolean().withDefault(const Constant(false))();

  @override
  String get tableName => 'local_reward_ledgers';
}

// ============================================================================
// LOCAL REFERRAL SUMMARY TABLE
// ============================================================================
// Converts from: lib/app_data/local/isar_models/local_referral_model.dart
// Aggregated referral statistics

class LocalReferralSummaries extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get userId => text().unique()();

  IntColumn get totalReferrals => integer().withDefault(const Constant(0))();
  IntColumn get successfulReferrals =>
      integer().withDefault(const Constant(0))();

  RealColumn get totalPointsEarned => real().withDefault(const Constant(0.0))();
  RealColumn get availablePointsBalance =>
      real().withDefault(const Constant(0.0))();

  DateTimeColumn get lastSyncedAt =>
      dateTime().withDefault(currentDateAndTime)();
  BoolColumn get needsSync => boolean().withDefault(const Constant(false))();

  @override
  String get tableName => 'local_referral_summaries';
}

// ============================================================================
// LOCAL MESSAGE TABLE (for group/chat message storage)
// ============================================================================
// Converts from: lib/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart

class LocalMessages extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get messageId => text().unique()();
  TextColumn get chatRoomId => text()();

  TextColumn get message => text()();
  TextColumn get type => text()(); // text/image/video/voice/etc
  TextColumn get senderId => text()();
  TextColumn get receiverId => text()();

  TextColumn get status => text()(); // sent/delivered/read/failed
  TextColumn get deletedByJson =>
      text().withDefault(const Constant('[]'))(); // JSON array

  DateTimeColumn get timestamp => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isStarred => boolean().withDefault(const Constant(false))();
  IntColumn get deletionTimestamp =>
      integer().nullable()(); // Milliseconds since epoch

  // Offline-first sync metadata
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer().withDefault(const Constant(0))();

  // Reply-related fields
  TextColumn get repliedMessageText => text().nullable()();
  TextColumn get repliedToMessageId => text().nullable()();
  TextColumn get repliedToSenderId => text().nullable()();
  TextColumn get repliedToMessageType => text().nullable()();
  BoolColumn get isReply => boolean().nullable()();

  // Media (stored as JSON)
  TextColumn get mediaJson => text().nullable()();

  // Gift
  IntColumn get giftPoints => integer().nullable()();

  // Shared chat settings snapshot
  TextColumn get sharedChatSettingsJson => text().nullable()();
  IntColumn get sharedSettingsVersion => integer().nullable()();

  // Reaction
  TextColumn get reaction => text().nullable()();

  @override
  String get tableName => 'local_messages';
}

// ============================================================================
// LOCAL CHAT ROOM TABLE
// ============================================================================
// Converts from: lib/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart

class LocalChatRooms extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get chatRoomId => text().unique()();
  TextColumn get contactNickname => text().nullable()();

  // Chat settings (stored as JSON for embedded model)
  TextColumn get chatSettingsJson => text()();

  // Shared chat settings (stored as JSON)
  TextColumn get sharedChatSettingsJson => text()();

  // Shared notification settings (stored as JSON)
  TextColumn get sharedNotificationJson => text()();

  // Conversation-level status
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isMuted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  String get tableName => 'local_chat_rooms';
}

// ============================================================================
// LOCAL GROUP CHAT ROOM TABLE
// ============================================================================
// Converts from: lib/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart

class LocalGroupChatRooms extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get groupId => text().unique()();
  TextColumn get groupName => text()();
  TextColumn get groupDescription => text().nullable()();
  TextColumn get groupImageUrl => text().nullable()();
  TextColumn get groupImageLocalPath =>
      text().nullable()(); // Local cached path for decrypted group image

  TextColumn get ownerId => text()();

  // Settings (stored as JSON)
  TextColumn get chatSettingsJson => text()();
  TextColumn get sharedChatSettingsJson => text()();
  TextColumn get sharedNotificationJson => text()();

  // Status
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isMuted => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastMessageAt => dateTime().nullable()();

  @override
  String get tableName => 'local_group_chat_rooms';
}
// ============================================================================
// LOCAL GROUP MESSAGE TABLE
// ============================================================================
// Converts from: lib/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart
// Stores group messages with sync metadata and reactions

class LocalGroupMessages extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  // Message content
  TextColumn get message => text()();
  TextColumn get type => text()(); // 'text', 'media', 'system', etc.
  TextColumn get senderId => text()();

  // References
  TextColumn get groupId => text()();
  TextColumn get messageId => text()();

  // Reactions and status
  TextColumn get reaction =>
      text().nullable()(); // Single reaction (backward compat)
  TextColumn get reactionsJson =>
      text().nullable()(); // JSON array of reactions
  TextColumn get memberStatusesJson =>
      text().nullable()(); // JSON of member delivery status
  IntColumn get giftPoints => integer().nullable()();
  TextColumn get status => text()(); // 'sent', 'delivered', 'seen', 'failed'

  // Deletion tracking
  TextColumn get deletedByJson =>
      text().nullable()(); // JSON array of user IDs who deleted
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get deletionTimestamp =>
      integer().nullable()(); // When message expires

  // Flags
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isStarred => boolean().withDefault(const Constant(false))();

  // Sync metadata
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  // Media (stored as JSON)
  TextColumn get mediaJson => text().nullable()();

  // Reply fields
  TextColumn get repliedToMessageId => text().nullable()();
  TextColumn get repliedMessageText => text().nullable()();
  TextColumn get repliedToSenderId => text().nullable()();
  TextColumn get repliedToMessageType => text().nullable()();
  BoolColumn get isReply => boolean().nullable()();

  @override
  String get tableName => 'local_group_messages';
}

// ============================================================================
// LOCAL NOTIFICATIONS TABLE
// ============================================================================
// Converts from: lib/app_data/model/notification_model.dart
// Stores local notifications with category, type, and navigation data

class LocalNotifications extends Table {
  IntColumn get isarId => integer().autoIncrement()();

  TextColumn get notificationId => text().unique()();

  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get imageUrl => text().nullable()();

  // Enums stored as strings
  TextColumn get category => text()(); // NotificationCategory enum as string
  TextColumn get type => text()(); // NotificationType enum as string

  DateTimeColumn get timestamp => dateTime()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  // Navigation payload
  TextColumn get navigationRoute => text().nullable()();
  TextColumn get navigationData =>
      text().nullable()(); // JSON string for navigation parameters

  // Sender information
  TextColumn get senderId => text().nullable()();
  TextColumn get senderName => text().nullable()();
  TextColumn get senderImageUrl => text().nullable()();

  // Additional data for specific notification types
  TextColumn get actionData =>
      text().nullable()(); // JSON string for additional data

  @override
  String get tableName => 'local_notifications';
}
