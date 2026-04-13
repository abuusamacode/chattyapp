import 'dart:async';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/service/sync/background_sync_manager.dart';
import 'package:chattik/app_data/service/sync/contact_sync_service.dart';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../screens/drawer/manage_contacts/model/contact_user_model.dart';
import '../../../screens/drawer/manage_contacts/service/contacts_service.dart';
import '../../../screens/auth/service/auth_service.dart';
import '../../../local_database/local_database_helper.dart';
import '../local/mappers/user_profile_mapper.dart';

/// Offline-First Contacts Repository
///
/// Provides a unified interface for contact operations with offline-first capabilities.
/// Seamlessly switches between local and remote data based on connectivity.
/// Integrates with existing ContactsService while adding offline support.
class OfflineContactsRepository {
  static final ContactsService _contactsService = ContactsService();
  static final AuthService _authService = AuthService();

  /// Get contacts with offline-first approach
  static Stream<List<ContactUserModel>> getMyContacts({
    List<String>? excludeIds,
  }) async* {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      yield [];
      return;
    }

    final isOnline = await _isOnline();

    if (isOnline) {
      debugPrint('📱 Online: Using Firebase contacts with local fallback');

      // Start with local data immediately for faster UI
      final localContacts = await ContactSyncService.getAllLocalContacts();
      if (localContacts.isNotEmpty) {
        final filteredLocal = excludeIds != null
            ? localContacts
                .where((c) => !excludeIds.contains(c.phone.completePhoneNo))
                .toList()
            : localContacts;
        yield filteredLocal;
      }

      // Then stream from Firebase and sync to local
      yield* _contactsService
          .fetchMyContacts(
        myId: myId,
        excludeIds: excludeIds,
      )
          .asyncMap((firebaseContacts) async {
        // Background sync of new/updated contacts
        unawaited(_syncContactsInBackground(firebaseContacts));
        return firebaseContacts;
      });
    } else {
      debugPrint('📱 Offline: Using local contacts only');

      // Offline: Use only local data
      final localContacts = await ContactSyncService.getAllLocalContacts();
      final filteredContacts = excludeIds != null
          ? localContacts
              .where((c) => !excludeIds.contains(c.phone.completePhoneNo))
              .toList()
          : localContacts;

      yield filteredContacts;
    }
  }

  /// Search contacts with offline-first approach
  static Stream<List<ContactUserModel>> searchContacts(String query) async* {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null || query.trim().isEmpty) {
      yield [];
      return;
    }

    final isOnline = await _isOnline();

    if (isOnline) {
      debugPrint('📱 Online: Searching Firebase contacts');
      yield* _contactsService.searchContacts(query, myId);
    } else {
      debugPrint('📱 Offline: Searching local contacts');
      final localContacts = await _searchLocalContacts(query);
      yield localContacts;
    }
  }

  /// Search user's contacts with offline-first approach
  static Stream<List<ContactUserModel>> searchMyContacts(
    String query, {
    List<String>? excludeIds,
  }) async* {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null || query.trim().isEmpty) {
      yield [];
      return;
    }

    final isOnline = await _isOnline();

    if (isOnline) {
      debugPrint('📱 Online: Searching my Firebase contacts');
      yield* _contactsService.searchMyContacts(query, myId,
          excludeIds: excludeIds);
    } else {
      debugPrint('📱 Offline: Searching my local contacts');
      final localContacts = await _searchMyLocalContacts(query, excludeIds);
      yield localContacts;
    }
  }

  /// Get a specific contact with offline-first approach
  static Future<ContactUserModel?> getContact(String contactId) async {
    if (contactId.isEmpty) return null;

    final isOnline = await _isOnline();

    if (isOnline) {
      try {
        // Try to get from Firebase first
        final contact = await _getContactFromFirebase(contactId);
        if (contact != null) {
          // Sync to local in background
          unawaited(ContactSyncService.syncContactToLocal(contactId));
          return contact;
        }
      } catch (e) {
        debugPrint('📱 Failed to get contact from Firebase: $e');
      }
    }

    // Fallback to local data
    debugPrint('📱 Getting contact from local storage: $contactId');
    return await ContactSyncService.getLocalContact(contactId);
  }

  /// Stream a specific contact with offline-first approach
  static Stream<ContactUserModel?> streamContact(String contactId) async* {
    if (contactId.isEmpty) {
      yield null;
      return;
    }

    final isOnline = await _isOnline();

    if (isOnline) {
      debugPrint('📱 Online: Streaming contact from Firebase');

      // Start with local data for immediate response
      final localContact = await ContactSyncService.getLocalContact(contactId);
      if (localContact != null) {
        yield localContact;
      }

      // Then stream from Firebase
      yield* _contactsService
          .streamContactUserById(contactId)
          .asyncMap((contact) async {
        if (contact != null) {
          // Sync to local in background
          unawaited(ContactSyncService.syncContactToLocal(contactId));
        }
        return contact;
      });
    } else {
      debugPrint('📱 Offline: Using local contact data');
      final localContact = await ContactSyncService.getLocalContact(contactId);
      yield localContact;
    }
  }

  /// Get contact request status (online only feature)
  static Stream<Map<String, dynamic>> getContactRequestStatus(
      String contactId) {
    // This is an online-only feature as it requires real-time Firebase data
    return _contactsService.getContactRequestStatus(contactId);
  }

  /// Check if user is a contact (with offline support)
  static Stream<bool> isMyContact(String contactId) async* {
    final myId = _authService.getCurrentUser()?.phoneNumber;
    if (myId == null) {
      yield false;
      return;
    }

    final isOnline = await _isOnline();

    if (isOnline) {
      // Online: Use Firebase stream
      yield* _contactsService.isMyContact(contactId);
    } else {
      // Offline: Check local storage
      final localContact = await ContactSyncService.getLocalContact(contactId);
      yield localContact != null;
    }
  }

  /// Trigger manual sync of contacts
  static Future<bool> syncContacts() async {
    try {
      debugPrint('📱 Manual contact sync triggered');
      final result = await BackgroundSyncManager.performFullSync();
      return result.isSuccess;
    } catch (e) {
      debugPrint('📱 Manual sync failed: $e');
      return false;
    }
  }

  /// Trigger sync of specific contact
  static Future<bool> syncContact(String contactId) async {
    try {
      return await BackgroundSyncManager.syncContact(contactId);
    } catch (e) {
      debugPrint('📱 Contact sync failed: $e');
      return false;
    }
  }

  /// Get contact name with offline support
  static Future<String?> getContactName(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) return null;

    final isOnline = await _isOnline();

    if (isOnline) {
      try {
        final name = await _contactsService.getContactNameByPhone(phoneNumber);
        if (name != null) return name;
      } catch (e) {
        debugPrint('📱 Failed to get contact name from Firebase: $e');
      }
    }

    // Fallback to local data
    final localContact = await ContactSyncService.getLocalContact(phoneNumber);
    if (localContact != null) {
      if (localContact.name.privacy == PrivacyLevel.public ||
          localContact.name.privacy == PrivacyLevel.contacts) {
        return localContact.name.name;
      }
      return localContact.username;
    }

    return null;
  }

  /// Private helper methods

  static Future<bool> _isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  static Future<ContactUserModel?> _getContactFromFirebase(
      String contactId) async {
    try {
      // This is a helper method that would need to be added to ContactsService
      // For now, we'll use the stream method and take the first value
      final contactStream = _contactsService.streamContactUserById(contactId);
      return await contactStream.first.timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('📱 Error getting contact from Firebase: $e');
      return null;
    }
  }

  static Future<List<ContactUserModel>> _searchLocalContacts(
      String query) async {
    try {
      final db = LocalDatabaseHelper.database;
      final localProfiles = await db.localUserProfileDao.getAllProfiles();

      final queryLower = query.toLowerCase();
      final matchedContacts = <ContactUserModel>[];

      for (final profile in localProfiles) {
        // Use Drift-native mapper (no Isar dependency)
        final contact =
            toContactUserModelFromDrift(profile, identifier: profile.userId);

        // Search in username, name, phone, and email (if accessible)
        final usernameMatches =
            contact.username.toLowerCase().contains(queryLower);
        final phoneMatches = contact.phone.completePhoneNo.contains(queryLower);

        bool nameMatches = false;
        if (contact.name.privacy == PrivacyLevel.public) {
          nameMatches = contact.name.name.toLowerCase().contains(queryLower);
        }

        if (usernameMatches || phoneMatches || nameMatches) {
          matchedContacts.add(contact);
        }
      }

      return matchedContacts;
    } catch (e) {
      debugPrint('📱 Error searching local contacts: $e');
      return [];
    }
  }

  static Future<List<ContactUserModel>> _searchMyLocalContacts(
    String query,
    List<String>? excludeIds,
  ) async {
    try {
      // For now, search all local contacts
      // In a more sophisticated implementation, we'd maintain a local contacts relationship
      final allLocalContacts = await _searchLocalContacts(query);

      if (excludeIds != null && excludeIds.isNotEmpty) {
        return allLocalContacts
            .where((contact) =>
                !excludeIds.contains(contact.phone.completePhoneNo))
            .toList();
      }

      return allLocalContacts;
    } catch (e) {
      debugPrint('📱 Error searching my local contacts: $e');
      return [];
    }
  }

  static Future<void> _syncContactsInBackground(
      List<ContactUserModel> contacts) async {
    try {
      // Sync contacts to local storage in background
      for (final contact in contacts) {
        unawaited(ContactSyncService.syncContactToLocal(
            contact.phone.completePhoneNo));
      }
    } catch (e) {
      debugPrint('📱 Background contact sync failed: $e');
    }
  }

  /// Delegate methods for operations that require online connectivity

  static Future<void> sendContactRequest({
    required String contactId,
    required String? message,
    required dynamic ref,
    required Function(String error) onFailed,
    required Function() onSuccess,
  }) async {
    return _contactsService.sendContactRequest(
      contactId: contactId,
      message: message,
      ref: ref,
      onFailed: onFailed,
      onSuccess: onSuccess,
    );
  }

  static Future<void> acceptContactRequest({
    required String chatRoomId,
    required String contactId,
    required Function() onSuccess,
    required dynamic ref,
    required Function(String error) onFailed,
  }) async {
    return _contactsService.acceptContactRequest(
      chatRoomId: chatRoomId,
      contactId: contactId,
      onSuccess: onSuccess,
      ref: ref,
      onFailed: onFailed,
    );
  }

  static Future<void> rejectContactRequest({
    required String chatRoomId,
    required String contactId,
    required Function() onSuccess,
    required dynamic ref,
    required Function(String error) onFailed,
  }) async {
    return _contactsService.rejectContactRequest(
      chatRoomId: chatRoomId,
      contactId: contactId,
      onSuccess: onSuccess,
      ref: ref,
      onFailed: onFailed,
    );
  }

  static Future<void> deleteContact({
    required String contactId,
    VoidCallback? onSuccess,
    Function(String error)? onError,
  }) async {
    // Delete from Firebase
    await _contactsService.deleteContact(
      contactId: contactId,
      onSuccess: () {
        // Also delete from local storage
        unawaited(ContactSyncService.deleteLocalContact(contactId));
        onSuccess?.call();
      },
      onError: onError,
    );
  }

  static Future<void> blockContact({
    required String contactId,
    VoidCallback? onSuccess,
    Function(String error)? onError,
  }) async {
    // Block in Firebase
    await _contactsService.blockContact(
      contactId: contactId,
      onSuccess: () {
        // Also remove from local storage
        unawaited(ContactSyncService.deleteLocalContact(contactId));
        onSuccess?.call();
      },
      onError: onError,
    );
  }

  static Future<void> unblockContact({
    required String contactId,
    VoidCallback? onSuccess,
    Function(String error)? onError,
  }) async {
    return _contactsService.unblockContact(
      contactId: contactId,
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  /// Blocked contacts (online only for now)
  static Stream<List<ContactUserModel>> fetchBlockedContacts(String myId) {
    return _contactsService.fetchBlockedContacts(myId);
  }

  /// Custom contact lists (online only for now)
  static Future<void> saveCustomContact({
    required List<String> contactId,
    required String contactList,
    required Function(String error) onFailed,
    required Function() onSuccess,
  }) async {
    return _contactsService.saveCustomContact(
      contactId: contactId,
      contactList: contactList,
      onFailed: onFailed,
      onSuccess: onSuccess,
    );
  }

  static Stream<Map<String, int>> streamCustomContactLists() {
    return _contactsService.streamCustomContactLists();
  }

  static Stream<List<ContactUserModel>> streamCustomContactListUsers(
      String listName) {
    return _contactsService.streamCustomContactListUsers(listName);
  }
}
