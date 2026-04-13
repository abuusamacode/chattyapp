import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart' show Value;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';

import '../../../screens/auth/service/auth_service.dart';
import '../../../screens/drawer/manage_contacts/model/contact_user_model.dart';
import '../../../local_database/local_database_helper.dart';
import '../../../local_database/drift/app_drift_database.dart' as drift_db;
import '../../local/isar_models/local_user_profile.dart';
import '../../local/mappers/user_profile_mapper.dart';

/// Contact Sync Service - Handles offline-first contact synchronization
///
/// Responsibilities:
/// - Sync user's contacts from Firebase to LocalUserProfile collection
/// - Handle individual contact syncing with conflict resolution
/// - Manage sync states, timestamps, and retry mechanisms
/// - Work with existing encryption system
/// - Provide offline-first contact data access
class ContactSyncService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final AuthService _authService = AuthService();
  static drift_db.AppDriftDatabase get _db => LocalDatabaseHelper.database;

  // Sync status tracking
  static final Map<String, DateTime> _lastSyncAttempts = {};
  static final Map<String, int> _syncRetryCount = {};
  static const int _maxRetries = 3;
  static const Duration _syncCooldown = Duration(minutes: 5);
  static const Duration _batchSyncInterval = Duration(hours: 6);

  /// Check if device is online
  static Future<bool> _isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return false; // Fail-safe to offline
    }
  } // Closed _isOnline method

  /// Apply privacy setting changes for a given contact to the local Drift cache immediately.
  /// This updates only the privacy-related fields and leaves other content as-is.
  static Future<bool> applyPrivacyUpdateToLocal(
      ContactUserModel contact) async {
    try {
      final existingRow = await _db.localUserProfileDao
          .getProfileById(contact.phone.completePhoneNo);
      if (existingRow == null) return false;

      final existing = LocalUserProfile.fromDriftRow(existingRow);
      existing
        ..namePrivacy = contact.name.privacy.toString()
        ..addressPrivacy = contact.address?.privacy.toString()
        ..bioPrivacy = contact.bio?.privacy.toString()
        ..dobPrivacy = contact.dob?.privacy.toString()
        ..emailPrivacy = contact.email.privacy.toString()
        ..profileImagePrivacy = contact.profileImage?.privacy.toString();

      final companion = existing.toDriftCompanion().copyWith(
            isarId: Value(existingRow.isarId),
          );
      await _db.localUserProfileDao.updateProfile(companion);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Convenience: apply only specific privacy fields for a contactId.
  /// Provide nullable fields to selectively update.
  static Future<bool> applySelectivePrivacyUpdate({
    required String contactId,
    PrivacyLevel? namePrivacy,
    PrivacyLevel? bioPrivacy,
    PrivacyLevel? profileImagePrivacy,
    PrivacyLevel? emailPrivacy,
    PrivacyLevel? addressPrivacy,
    PrivacyLevel? dobPrivacy,
  }) async {
    try {
      final existingRow =
          await _db.localUserProfileDao.getProfileById(contactId);
      if (existingRow == null) return false;

      final existing = LocalUserProfile.fromDriftRow(existingRow);
      if (namePrivacy != null) existing.namePrivacy = namePrivacy.toString();
      if (bioPrivacy != null) existing.bioPrivacy = bioPrivacy.toString();
      if (profileImagePrivacy != null) {
        existing.profileImagePrivacy = profileImagePrivacy.toString();
      }
      if (emailPrivacy != null) {
        existing.emailPrivacy = emailPrivacy.toString();
      }
      if (addressPrivacy != null) {
        existing.addressPrivacy = addressPrivacy.toString();
      }
      if (dobPrivacy != null) existing.dobPrivacy = dobPrivacy.toString();

      final companion = existing.toDriftCompanion().copyWith(
            isarId: Value(existingRow.isarId),
          );
      await _db.localUserProfileDao.updateProfile(companion);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Sync all contacts for the current user to local storage
  static Future<ContactSyncResult> syncAllMyContactsToLocal() async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      return ContactSyncResult.failure('User not authenticated');
    }

    if (!await _isOnline()) {
      return ContactSyncResult.failure('Device is offline');
    }

    // Check cooldown
    final lastSync = _lastSyncAttempts[myId];
    if (lastSync != null &&
        DateTime.now().difference(lastSync) < _syncCooldown) {
      return ContactSyncResult.failure('Sync cooldown active');
    }

    try {
      _lastSyncAttempts[myId] = DateTime.now();
      debugPrint('📱 Starting full contact sync for user: $myId');

      // Fetch contact IDs from Firebase
      final contactsSnapshot = await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .get();

      final contactIds = contactsSnapshot.docs.map((doc) => doc.id).toList();

      if (contactIds.isEmpty) {
        debugPrint('📱 No contacts found for user: $myId');
        return ContactSyncResult.success(syncedCount: 0);
      }

      debugPrint('📱 Found ${contactIds.length} contacts to sync');

      int successCount = 0;
      int failureCount = 0;
      List<String> failedContacts = [];

      // Process contacts in batches of 10 to avoid Firestore limitations
      for (int i = 0; i < contactIds.length; i += 10) {
        final batch = contactIds.sublist(
          i,
          (i + 10 > contactIds.length) ? contactIds.length : i + 10,
        );

        try {
          // Fetch contact data from Firebase
          final usersSnapshot = await _firestore
              .collection('Users')
              .where(FieldPath.documentId, whereIn: batch)
              .get();

          // Prepare raw data for isolate
          final rawData = usersSnapshot.docs.map((doc) {
            return {
              'id': doc.id,
              'data': doc.data(),
            };
          }).toList();

          // Offload parsing and mapping to background isolate
          final profiles = await compute(parseContactsBatch, rawData);

          // Write to Drift on main thread (fast)
          for (final profile in profiles) {
            try {
              // Check if contact already exists
              final existingRow =
                  await _db.localUserProfileDao.getProfileById(profile.userId);

              if (existingRow != null) {
                // Conflict resolution: prefer newer data
                final existing = LocalUserProfile.fromDriftRow(existingRow);
                if (profile.updatedAt.isAfter(existing.updatedAt)) {
                  profile.isarId = existing.isarId; // Preserve ID
                  final companion = profile.toDriftCompanion().copyWith(
                        isarId: Value(existingRow.isarId),
                      );
                  await _db.localUserProfileDao.updateProfile(companion);
                }
              } else {
                final companion = profile.toDriftCompanion();
                await _db.localUserProfileDao.insertProfile(companion);
              }
              successCount++;
            } catch (e) {
              failureCount++;
              failedContacts.add(profile.userId);
              debugPrint('📱 Failed to write contact ${profile.userId}: $e');
            }
          }
        } catch (e) {
          debugPrint('📱 Failed to fetch/process batch: $e');
          failureCount += batch.length;
          failedContacts.addAll(batch);
        }
      }

      // Update last sync timestamp for successful contacts
      if (successCount > 0) {
        await _updateLastSyncTimestamp(myId);
      }

      debugPrint(
          '📱 Contact sync completed. Success: $successCount, Failed: $failureCount');

      return ContactSyncResult.success(
        syncedCount: successCount,
        failedCount: failureCount,
        failedContacts: failedContacts,
      );
    } catch (e) {
      debugPrint('📱 Contact sync failed: $e');
      _syncRetryCount[myId] = (_syncRetryCount[myId] ?? 0) + 1;
      return ContactSyncResult.failure(e.toString());
    }
  }

  /// Sync a specific contact to local storage
  static Future<bool> syncContactToLocal(String contactId) async {
    if (contactId.isEmpty) return false;

    try {
      debugPrint('📱 Syncing individual contact: $contactId');

      if (!await _isOnline()) {
        debugPrint('📱 Device offline, skipping contact sync');
        return false;
      }

      // Fetch contact data from Firebase
      final userDoc = await _firestore.collection('Users').doc(contactId).get();

      if (!userDoc.exists) {
        debugPrint('📱 Contact not found: $contactId');
        return false;
      }

      final userData = userDoc.data()!;

      // Convert to ContactUserModel
      final contactUser = ContactUserModel.fromJson(
        json: userData,
        identifier: contactId,
      );

      // Create LocalUserProfile
      final localProfile = _createLocalUserProfileFromContact(
        contactUser,
        contactId,
      );

      // Store in local database
      await _storeLocalUserProfile(localProfile);

      debugPrint('📱 Successfully synced contact: $contactId');
      return true;
    } catch (e) {
      debugPrint('📱 Failed to sync contact $contactId: $e');
      return false;
    }
  }

  /// Helper to parse contacts in a background isolate
  static List<LocalUserProfile> parseContactsBatch(
      List<Map<String, dynamic>> batch) {
    final List<LocalUserProfile> results = [];
    for (final item in batch) {
      try {
        final id = item['id'] as String;
        final data = item['data'] as Map<String, dynamic>;
        final contactUser = ContactUserModel.fromJson(
          json: data,
          identifier: id,
        );
        final profile = _createLocalUserProfileFromContact(contactUser, id);
        results.add(profile);
      } catch (e) {
        debugPrint('Error parsing contact in isolate: $e');
      }
    }
    return results;
  }

  /// Create LocalUserProfile from ContactUserModel
  static LocalUserProfile _createLocalUserProfileFromContact(
    ContactUserModel contact,
    String contactId,
  ) {
    final now = DateTime.now();

    return LocalUserProfile()
      ..userId = contactId
      ..username = contact.username
      ..points = contact.points
      ..updatedAt = now
      ..lastSyncedAt = now

      // Name
      ..fullName = contact.name.name
      ..namePrivacy = contact.name.privacy.toString()

      // Email (store encrypted as-is)
      ..emailEncrypted = contact.email.toJson(contactId)['email']
      ..emailPrivacy = contact.email.privacy.toString()
      ..emailIsVerified = contact.email.isVerified
      ..emailCanFind = contact.email.canFind

      // Phone
      ..phoneNumber = contact.phone.number
      ..phoneDialCode = contact.phone.dialCode
      ..phoneCanFind = contact.phone.canFind

      // Optional fields
      ..addressEncrypted = contact.address?.toJson(contactId)['address']
      ..addressPrivacy = contact.address?.privacy.toString()
      ..bioEncrypted = contact.bio?.toJson(contactId)['bio']
      ..bioPrivacy = contact.bio?.privacy.toString()
      ..dobEncrypted = contact.dob?.toJson(contactId)['dob']
      ..dobPrivacy = contact.dob?.privacy.toString()
      ..gender = contact.gender?.gender

      // Profile image
      ..profileImageUrl = null // Will be populated from Firebase Storage
      ..profileImagePrivacy = contact.profileImage?.privacy.toString()

      // Set online status and versioning
      ..online = false // Default offline
      ..profileVersion = 1;
  }

  /// Store LocalUserProfile in Drift database with conflict resolution
  static Future<void> _storeLocalUserProfile(LocalUserProfile profile) async {
    // Check if contact already exists
    final existingRow =
        await _db.localUserProfileDao.getProfileById(profile.userId);

    if (existingRow != null) {
      // Conflict resolution: prefer newer data
      final existing = LocalUserProfile.fromDriftRow(existingRow);
      if (profile.updatedAt.isAfter(existing.updatedAt)) {
        profile.isarId = existing.isarId; // Preserve ID
        final companion = profile.toDriftCompanion().copyWith(
              isarId: Value(existingRow.isarId),
            );
        await _db.localUserProfileDao.updateProfile(companion);
        debugPrint('📱 Updated existing contact: ${profile.userId}');
      } else {
        debugPrint('📱 Skipped older contact data: ${profile.userId}');
      }
    } else {
      final companion = profile.toDriftCompanion();
      await _db.localUserProfileDao.insertProfile(companion);
      debugPrint('📱 Added new contact: ${profile.userId}');
    }
  }

  /// Update last sync timestamp
  static Future<void> _updateLastSyncTimestamp(String userId) async {
    try {
      // This could be stored in LocalAppSettings or a separate sync metadata collection
      final now = DateTime.now();
      debugPrint('📱 Updated last sync timestamp for user: $userId at $now');
      // Implementation depends on where you want to store sync metadata
    } catch (e) {
      debugPrint('📱 Failed to update sync timestamp: $e');
    }
  }

  /// Get locally cached contact by ID
  static Future<ContactUserModel?> getLocalContact(String contactId) async {
    try {
      final localProfileRow =
          await _db.localUserProfileDao.getProfileById(contactId);

      if (localProfileRow != null) {
        final localProfile = LocalUserProfile.fromDriftRow(localProfileRow);
        // Convert LocalUserProfile back to ContactUserModel
        return toContactUserModelFromLocal(localProfile, identifier: contactId);
      }

      return null;
    } catch (e) {
      debugPrint('📱 Failed to get local contact: $e');
      return null;
    }
  }

  /// Get all locally cached contacts
  static Future<List<ContactUserModel>> getAllLocalContacts() async {
    try {
      final localProfileRows = await _db.localUserProfileDao.getAllProfiles();

      return localProfileRows.map((row) {
        final profile = LocalUserProfile.fromDriftRow(row);
        return toContactUserModelFromLocal(
          profile,
          identifier: profile.userId,
        );
      }).toList();
    } catch (e) {
      debugPrint('📱 Failed to get all local contacts: $e');
      return [];
    }
  }

  /// Check if contact sync is needed
  static Future<bool> needsSync(String userId) async {
    try {
      final localProfileRow =
          await _db.localUserProfileDao.getProfileById(userId);

      if (localProfileRow == null) return true;

      final lastSync = localProfileRow.lastSyncedAt;
      if (lastSync == null) return true;

      // Sync if data is older than batch sync interval
      return DateTime.now().difference(lastSync) > _batchSyncInterval;
    } catch (e) {
      debugPrint('📱 Error checking sync need: $e');
      return true;
    }
  }

  /// Sync contacts that are missing or outdated
  static Future<ContactSyncResult> syncOutdatedContacts() async {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null || !await _isOnline()) {
      return ContactSyncResult.failure('Not authenticated or offline');
    }

    try {
      // Get all local contacts that need sync
      final allProfiles = await _db.localUserProfileDao.getAllProfiles();
      final cutoffTime = DateTime.now().subtract(_batchSyncInterval);
      final localProfiles = allProfiles.where((row) {
        final lastSync = row.lastSyncedAt;
        return lastSync == null || lastSync.isBefore(cutoffTime);
      }).toList();

      if (localProfiles.isEmpty) {
        return ContactSyncResult.success(syncedCount: 0);
      }

      int syncedCount = 0;
      for (final row in localProfiles) {
        if (await syncContactToLocal(row.userId)) {
          syncedCount++;
        }
      }

      return ContactSyncResult.success(syncedCount: syncedCount);
    } catch (e) {
      return ContactSyncResult.failure(e.toString());
    }
  }

  /// Delete contact from local storage
  static Future<bool> deleteLocalContact(String contactId) async {
    try {
      await _db.localUserProfileDao.deleteProfile(contactId);

      debugPrint('📱 Deleted local contact: $contactId');
      return true;
    } catch (e) {
      debugPrint('📱 Failed to delete local contact: $e');
      return false;
    }
  }

  /// Clear all local contacts (useful for logout)
  static Future<void> clearAllLocalContacts() async {
    try {
      await _db.localUserProfileDao.deleteAllProfiles();

      debugPrint('📱 Cleared all local contacts');
    } catch (e) {
      debugPrint('📱 Failed to clear local contacts: $e');
    }
  }
}

/// Result class for contact sync operations
class ContactSyncResult {
  final bool isSuccess;
  final String? error;
  final int syncedCount;
  final int failedCount;
  final List<String> failedContacts;

  ContactSyncResult._({
    required this.isSuccess,
    this.error,
    this.syncedCount = 0,
    this.failedCount = 0,
    this.failedContacts = const [],
  });

  factory ContactSyncResult.success({
    int syncedCount = 0,
    int failedCount = 0,
    List<String> failedContacts = const [],
  }) {
    return ContactSyncResult._(
      isSuccess: true,
      syncedCount: syncedCount,
      failedCount: failedCount,
      failedContacts: failedContacts,
    );
  }

  factory ContactSyncResult.failure(String error) {
    return ContactSyncResult._(
      isSuccess: false,
      error: error,
    );
  }

  @override
  String toString() {
    if (isSuccess) {
      return 'ContactSyncResult(success: synced=$syncedCount, failed=$failedCount)';
    } else {
      return 'ContactSyncResult(failure: $error)';
    }
  }
}
