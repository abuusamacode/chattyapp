import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../model/user_visibility_status.dart';

class UserVisibilityService {
  static final UserVisibilityService _instance =
      UserVisibilityService._internal();
  factory UserVisibilityService() => _instance;
  UserVisibilityService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );

  /// Get current user's visibility settings
  Future<UserVisibilityModel> getUserVisibilitySettings() async {
    final user = _auth.currentUser;
    if (user == null) {
      return UserVisibilityModel.initial();
    }

    try {
      final doc = await _firestore
          .collection('Users')
          .doc(user!.uid)
          .collection('Settings')
          .doc('visibility')
          .get();

      if (doc.exists && doc.data() != null) {
        return UserVisibilityModel.fromJson(doc.data()!);
      }

      // Create initial settings if they don't exist
      final initialSettings = UserVisibilityModel.initial();
      await _saveVisibilitySettings(initialSettings);
      return initialSettings;
    } catch (e) {
      print('Error getting visibility settings: $e');
      return UserVisibilityModel.initial();
    }
  }

  /// Update user's visibility status
  Future<void> updateVisibilityStatus({
    required VisibilityStatus status,
    required List<String> selectedContactLists,
    required BuildContext context,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    try {
      final currentSettings = await getUserVisibilitySettings();

      // Create new contact list visibility map
      final Map<String, VisibilityStatus> newContactListVisibility = {};

      // Set selected lists to the new status
      for (final listName in selectedContactLists) {
        newContactListVisibility[listName] = status;
      }

      // Set all other lists to invisible
      final allContactLists = await getAvailableContactLists();
      for (final contactList in allContactLists) {
        if (!selectedContactLists.contains(contactList.name)) {
          newContactListVisibility[contactList.name] =
              VisibilityStatus.invisible;
        }
      }

      final updatedSettings = currentSettings.copyWith(
        currentStatus: status,
        contactListVisibility: newContactListVisibility,
        selectedContactLists: selectedContactLists,
        lastUpdated: DateTime.now(),
        isAutoStatus: status == VisibilityStatus.systemGenerated,
      );

      await _saveVisibilitySettings(updatedSettings);
      await _updateRealtimeStatus(updatedSettings);

      // Notify contacts about status change if needed
      await _notifyContactsOfStatusChange(updatedSettings);
    } catch (e) {
      print('Error updating visibility status: $e');
      throw Exception('Failed to update visibility status');
    }
  }

  /// Save visibility settings to Firestore
  Future<void> _saveVisibilitySettings(UserVisibilityModel settings) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('Users')
        .doc(user!.uid)
        .collection('Settings')
        .doc('visibility')
        .set(settings.toJson(), SetOptions(merge: true));
  }

  /// Update real-time status in Realtime Database
  Future<void> _updateRealtimeStatus(UserVisibilityModel settings) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final statusData = {
      'status': settings.currentStatus.toString(),
      'lastSeen': DateTime.now().millisecondsSinceEpoch,
      'isOnline': settings.currentStatus == VisibilityStatus.online,
      'isAutoStatus': settings.isAutoStatus,
    };

    // Update in real-time database for instant visibility
    await _realTimeDb.ref('userStatus/${user!.uid}').set(statusData);
  }

  /// Public method to update real-time status without changing stored settings
  Future<void> updateRealtimeStatus(UserVisibilityModel settings) async {
    await _updateRealtimeStatus(settings);
  }

  /// Get available contact lists for the user
  Future<List<ContactListModel>> getAvailableContactLists() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      // Get default contact lists
      final List<ContactListModel> contactLists = [
        ContactListModel(
          id: 'my_contacts',
          name: 'My Contacts',
          contactIds: [],
          createdAt: DateTime.now(),
          isDefault: true,
        ),
      ];

      // Get custom contact lists from Firestore (using the same path as ContactsService)
      final customListsSnapshot = await _firestore
          .collection('Users')
          .doc(user!.uid)
          .collection('Custom Contacts')
          .get();

      for (final doc in customListsSnapshot.docs) {
        final data = doc.data();
        final List<String> contactIds =
            List<String>.from(data['contactIds'] ?? []);
        DateTime createdAt = DateTime.now();
        if (data['createdAt'] != null) {
          if (data['createdAt'] is Timestamp) {
            createdAt = (data['createdAt'] as Timestamp).toDate();
          } else if (data['createdAt'] is int) {
            createdAt = DateTime.fromMillisecondsSinceEpoch(data['createdAt']);
          }
        }

        contactLists.add(ContactListModel(
          id: doc.id,
          name: doc.id, // List name is the document ID
          contactIds: contactIds,
          createdAt: createdAt,
          isDefault: false,
        ));
      }

      return contactLists;
    } catch (e) {
      print('Error getting contact lists: $e');
      return [];
    }
  }

  /// Create a new contact list
  Future<ContactListModel> createContactList({
    required String name,
    required List<String> contactIds,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    try {
      final listId = _firestore.collection('temp').doc().id;
      final newList = ContactListModel(
        id: listId,
        name: name,
        contactIds: contactIds,
        createdAt: DateTime.now(),
        isDefault: false,
      );

      await _firestore
          .collection('Users')
          .doc(user!.uid)
          .collection('ContactLists')
          .doc(listId)
          .set(newList.toJson());

      return newList;
    } catch (e) {
      print('Error creating contact list: $e');
      throw Exception('Failed to create contact list');
    }
  }

  /// Get visibility status for a specific user from another user's perspective
  Future<VisibilityStatus> getUserVisibilityFromPerspective({
    required String targetUserId,
    required String viewerUserId,
  }) async {
    try {
      // Get target user's visibility settings
      final doc = await _firestore
          .collection('Users')
          .doc(targetUserId)
          .collection('Settings')
          .doc('visibility')
          .get();

      if (!doc.exists) {
        return VisibilityStatus.invisible;
      }

      final settings = UserVisibilityModel.fromJson(doc.data()!);

      // First, check if viewer is in any of the target user's custom contact lists
      final contactListsSnapshot = await _firestore
          .collection('Users')
          .doc(targetUserId)
          .collection('Custom Contacts')
          .get();

      // Check if viewer is in any custom list
      for (final listDoc in contactListsSnapshot.docs) {
        final listName = listDoc.id;
        final data = listDoc.data();
        final List<String> contactIds =
            List<String>.from(data['contactIds'] ?? []);

        // Check if viewer is in this contact list
        if (contactIds.contains(viewerUserId)) {
          // Return the visibility status set for this specific list
          return settings.getStatusForContactList(listName);
        }
      }

      // If viewer is not in any custom list, check if they're in the general Contacts collection
      // These contacts should see the "My Contacts" status
      final contactDoc = await _firestore
          .collection('Users')
          .doc(targetUserId)
          .collection('Contacts')
          .doc(viewerUserId)
          .get();

      if (contactDoc.exists) {
        // Viewer is a contact but not in any custom list
        // They should see the "My Contacts" status
        return settings.getStatusForContactList('My Contacts');
      }

      // Viewer is neither in custom lists nor in contacts
      return VisibilityStatus.invisible;
    } catch (e) {
      print('Error getting user visibility: $e');
      return VisibilityStatus.invisible;
    }
  }

  /// Stream user visibility status changes
  Stream<UserVisibilityModel> streamUserVisibilitySettings() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value(UserVisibilityModel.initial());
    }

    return _firestore
        .collection('Users')
        .doc(user!.uid)
        .collection('Settings')
        .doc('visibility')
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserVisibilityModel.fromJson(doc.data()!);
      }
      return UserVisibilityModel.initial();
    });
  }

  /// Stream real-time status for a user
  Stream<Map<String, dynamic>> streamUserRealtimeStatus(String userId) {
    return _realTimeDb.ref('userStatus/$userId').onValue.map((event) {
      if (event.snapshot.exists) {
        return Map<String, dynamic>.from(event.snapshot.value as Map);
      }
      return {};
    });
  }

  /// Update user's last seen timestamp
  Future<void> updateLastSeen() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _realTimeDb
          .ref('userStatus/${user!.uid}/lastSeen')
          .set(DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Error updating last seen: $e');
    }
  }

  /// Notify contacts about status change
  Future<void> _notifyContactsOfStatusChange(
      UserVisibilityModel settings) async {
    // This could be extended to send push notifications to contacts
    // when the user's status changes, if needed
    try {
      // Implementation for notifying contacts
      // This is optional and can be implemented based on requirements
    } catch (e) {
      print('Error notifying contacts: $e');
    }
  }

  /// Get formatted status display text
  String getStatusDisplayText(VisibilityStatus status, DateTime? lastSeen) {
    switch (status) {
      case VisibilityStatus.online:
        return 'Online';
      case VisibilityStatus.offline:
        return 'Offline';
      case VisibilityStatus.away:
        return 'Away';
      case VisibilityStatus.doNotDisturb:
        return 'Do not disturb';
      case VisibilityStatus.invisible:
        return 'Offline';
      case VisibilityStatus.systemGenerated:
        if (lastSeen != null) {
          final difference = DateTime.now().difference(lastSeen);
          if (difference.inMinutes < 5) {
            return 'Online';
          } else if (difference.inHours < 1) {
            return 'Away';
          } else {
            return 'Offline';
          }
        }
        return 'Online';
    }
  }

  /// Check if user should be automatically marked as away/offline
  Future<void> checkAndUpdateAutoStatus() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final settings = await getUserVisibilitySettings();

      if (settings.isAutoStatus &&
          settings.currentStatus == VisibilityStatus.systemGenerated) {
        final lastActivity = await _getLastActivity();
        final timeDifference = DateTime.now().difference(lastActivity);

        VisibilityStatus newStatus = VisibilityStatus.online;

        if (timeDifference.inMinutes > 30) {
          newStatus = VisibilityStatus.offline;
        } else if (timeDifference.inMinutes > 5) {
          newStatus = VisibilityStatus.away;
        }

        if (newStatus != settings.currentStatus) {
          await _updateRealtimeStatus(settings.copyWith(
            currentStatus: newStatus,
            lastUpdated: DateTime.now(),
          ));
        }
      }
    } catch (e) {
      print('Error checking auto status: $e');
    }
  }

  /// Get user's last activity timestamp
  Future<DateTime> _getLastActivity() async {
    final user = _auth.currentUser;
    if (user?.phoneNumber == null) return DateTime.now();

    try {
      final snapshot = await _realTimeDb
          .ref('userStatus/${user!.uid}/lastActivity')
          .get();

      if (snapshot.exists) {
        return DateTime.fromMillisecondsSinceEpoch(snapshot.value as int);
      }
      return DateTime.now();
    } catch (e) {
      print('Error getting last activity: $e');
      return DateTime.now();
    }
  }

  /// Update user's activity timestamp
  Future<void> updateActivity() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _realTimeDb
          .ref('userStatus/${user!.uid}/lastActivity')
          .set(DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Error updating activity: $e');
    }
  }

  /// Update visibility status for a specific contact list
  Future<UserVisibilityModel> updateContactListVisibility({
    required String listName,
    required VisibilityStatus status,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    try {
      final currentSettings = await getUserVisibilitySettings();

      // Create updated contact list visibility map
      final updatedContactListVisibility = Map<String, VisibilityStatus>.from(
          currentSettings.contactListVisibility);
      updatedContactListVisibility[listName] = status;

      final updatedSettings = currentSettings.copyWith(
        contactListVisibility: updatedContactListVisibility,
        lastUpdated: DateTime.now(),
      );

      await _saveVisibilitySettings(updatedSettings);
      await _updateRealtimeStatus(updatedSettings);

      return updatedSettings;
    } catch (e) {
      print('Error updating contact list visibility: $e');
      throw Exception('Failed to update contact list visibility');
    }
  }

  /// Update visibility status for multiple contact lists at once
  Future<UserVisibilityModel> updateMultipleContactListVisibility({
    required Map<String, VisibilityStatus> listStatusMap,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    try {
      final currentSettings = await getUserVisibilitySettings();

      // Create updated contact list visibility map
      final updatedContactListVisibility = Map<String, VisibilityStatus>.from(
          currentSettings.contactListVisibility);

      // Update all provided lists
      listStatusMap.forEach((listName, status) {
        updatedContactListVisibility[listName] = status;
      });

      final updatedSettings = currentSettings.copyWith(
        contactListVisibility: updatedContactListVisibility,
        lastUpdated: DateTime.now(),
      );

      await _saveVisibilitySettings(updatedSettings);
      await _updateRealtimeStatus(updatedSettings);

      return updatedSettings;
    } catch (e) {
      print('Error updating multiple contact list visibility: $e');
      throw Exception('Failed to update contact list visibility');
    }
  }

  /// Get visibility status for a specific contact list
  VisibilityStatus getContactListVisibility({
    required String listName,
    required UserVisibilityModel settings,
  }) {
    return settings.contactListVisibility[listName] ??
        VisibilityStatus.invisible;
  }

  /// Reset all contact lists to a uniform global visibility status
  Future<UserVisibilityModel> resetToGlobalVisibility({
    required VisibilityStatus status,
    required List<String> selectedContactLists,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    try {
      final currentSettings = await getUserVisibilitySettings();

      // Create new contact list visibility map with uniform status
      final Map<String, VisibilityStatus> newContactListVisibility = {};

      // Set selected lists to the new status
      for (final listName in selectedContactLists) {
        newContactListVisibility[listName] = status;
      }

      // Set all other lists to invisible
      final allContactLists = await getAvailableContactLists();
      for (final contactList in allContactLists) {
        if (!selectedContactLists.contains(contactList.name)) {
          newContactListVisibility[contactList.name] =
              VisibilityStatus.invisible;
        }
      }

      final updatedSettings = currentSettings.copyWith(
        currentStatus: status,
        contactListVisibility: newContactListVisibility,
        selectedContactLists: selectedContactLists,
        lastUpdated: DateTime.now(),
        isAutoStatus: status == VisibilityStatus.systemGenerated,
      );

      await _saveVisibilitySettings(updatedSettings);
      await _updateRealtimeStatus(updatedSettings);

      return updatedSettings;
    } catch (e) {
      print('Error resetting to global visibility: $e');
      throw Exception('Failed to reset to global visibility');
    }
  }
}
