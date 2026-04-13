import 'dart:ui';

import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/service/database_service.dart';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/app_data/service/notification_service.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/conversations/service/conversation_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';
import '../../../dashboard/chats/chat/service/chat_service.dart';
import '../../../dashboard/chats/chat/service/chat_settings_service.dart';
import '../model/contact_user_model.dart';
import '../../../../app_data/service/sync/contact_sync_service.dart';

class ContactsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _authService = AuthService();
  final _chatService = ChatService();
  final _chatSettingService = ChatSettingsService();
  final _notificationService = NotificationService.instance;

  /// Maximum number of users to return in search results
  static const int _maxSearchResults = 5;

  Stream<List<ContactUserModel>> searchContacts(String query, String myId) {
    final usersCollection = FirebaseFirestore.instance.collection('Users');

    if (query.isEmpty) {
      return Stream.value([]);
    }

    query = query.toLowerCase();

    return usersCollection.snapshots().asyncMap((snapshot) async {
      final List<ContactUserModel> users = [];

      try {
        for (final doc in snapshot.docs) {
          // Stop searching once we have enough results
          if (users.length >= _maxSearchResults) {
            break;
          }

          final contactId = doc.id;

          if (contactId.isEmpty || myId.isEmpty || contactId == myId) {
            continue;
          }

          // Check if the user has blocked me
          final blockedDoc = await FirebaseFirestore.instance
              .collection('Users')
              .doc(contactId)
              .collection('BlockedContacts')
              .doc(myId)
              .get();

          if (blockedDoc.exists) {
            continue;
          }

          final data = doc.data();

          // Check canFind settings before including user in search results
          final emailCanFind = data['email']?['canFind'] ?? true;
          final phoneCanFind = data['phone']?['canFind'] ?? true;

          // Get username from data (always searchable)
          final username = (data['username'] as String?)?.toLowerCase() ?? '';

          // If user has disabled both email and phone findability, find using username only
          if (!emailCanFind && !phoneCanFind) {
            // Only include if username is non-empty and matches the query
            if (username.isNotEmpty && username.contains(query)) {
              users.add(
                  ContactUserModel.fromJson(json: data, identifier: contactId));
            }
            continue; // Skip to next user regardless of match (can only match by username)
          }

          // For users with email or phone findability enabled, check all applicable fields

          // Decrypt the email if email findability is enabled
          String decryptedEmail = '';
          if (emailCanFind) {
            final encryptedEmail = data['email']?['email'];
            if (encryptedEmail != null) {
              decryptedEmail = StringEncryptionService.decryptData(
                encryptedData: encryptedEmail,
                identifier: contactId,
              ).toLowerCase();
            }
          }

          // Check all matching criteria
          bool usernameMatches =
              username.isNotEmpty && username.contains(query);
          bool phoneMatches = phoneCanFind && contactId.contains(query);
          bool emailMatches = emailCanFind && decryptedEmail.contains(query);

          if (usernameMatches || phoneMatches || emailMatches) {
            final user =
                ContactUserModel.fromJson(json: data, identifier: contactId);
            users.add(user);
          }
        }
      } catch (e) {
        print('Error fetching users: $e');
      }

      return users;
    });
  }

  Stream<List<ContactUserModel>> fetchMyContacts({
    required String myId,
    List<String>? excludeIds,
  }) async* {
    print('[fetchMyContacts] Stream started for myId=$myId');
    try {
      // Track the last set of contact IDs to prevent duplicate emissions
      Set<String> lastContactIds = {};

      // Listen to the contacts collection snapshot updates
      await for (final contactSnapshot in _firestore
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .snapshots()) {
        print('[fetchMyContacts] Received snapshot');
        final contactIds = contactSnapshot.docs.map((doc) => doc.id).toList();
        final currentContactIdsSet = contactIds.toSet();

        // Only proceed if the contact IDs have actually changed
        if (currentContactIdsSet == lastContactIds) {
          print('[fetchMyContacts] IDs unchanged, skipping');
          continue;
        }
        lastContactIds = currentContactIdsSet;

        print("contactIds: $contactIds");

        if (contactIds.isEmpty) {
          print("No contacts found");
          yield [];
          continue;
        }

        // Filter out excluded contact IDs if provided
        List<String> filteredContactIds = contactIds;
        if (excludeIds != null && excludeIds.isNotEmpty) {
          filteredContactIds =
              contactIds.where((id) => !excludeIds.contains(id)).toList();

          if (filteredContactIds.isEmpty) {
            yield [];
            continue;
          }
        }

        final List<ContactUserModel> allContacts = [];

        // Process contact IDs in batches of 10
        for (var i = 0; i < filteredContactIds.length; i += 10) {
          final batch = filteredContactIds.sublist(
            i,
            (i + 10 > filteredContactIds.length)
                ? filteredContactIds.length
                : i + 10,
          );

          print('[fetchMyContacts] Fetching batch: $batch');
          // Instead of listening to snapshots, we just get() once
          final snapshot = await _firestore
              .collection('Users')
              .where(FieldPath.documentId, whereIn: batch)
              .get(); // <- Use get() instead of snapshots()

          print('[fetchMyContacts] Got ${snapshot.docs.length} docs in batch');
          final models = snapshot.docs.map((doc) {
            final data = doc.data();
            return ContactUserModel.fromJson(json: data, identifier: doc.id);
          }).toList();

          allContacts.addAll(models);
        }

        print('[fetchMyContacts] Yielding ${allContacts.length} contacts');
        yield allContacts;
      }
    } catch (e, st) {
      print('Error fetching contacts: $e\n$st');
      yield [];
    }
  }

  Stream<Map<String, dynamic>> getContactRequestStatus(String contactId) {
    final myId = _authService.getCurrentUser()!.uid;

    final myDocRef = _firestore.collection('Users').doc(myId);
    final contactDocRef = _firestore.collection('Users').doc(contactId);

    final requestedByMeStream =
        myDocRef.collection('RequestedContacts').doc(contactId).snapshots();
    final requestedByThemStream =
        contactDocRef.collection('RequestedContacts').doc(myId).snapshots();
    final blockedStream =
        myDocRef.collection('BlockedContacts').doc(contactId).snapshots();
    final contactStream =
        myDocRef.collection('Contacts').doc(contactId).snapshots();

    return Rx.combineLatest4(
      requestedByMeStream,
      requestedByThemStream,
      blockedStream,
      contactStream,
      (requestedByMeDoc, requestedByThemDoc, blockedDoc, contactDoc) {
        bool isBlocked = blockedDoc.exists;
        bool isContact = contactDoc.exists;
        bool theyRequestedMe = requestedByThemDoc.exists;
        bool isRequested = requestedByMeDoc.exists;

        return {
          'isRequested': isRequested,
          'theyRequestedMe': theyRequestedMe,
          'isBlocked': isBlocked,
          'isContact': isContact,
        };
      },
    );
  }

  // Check if user can send contact request based on recipient's permission settings
  Future<bool> canSendContactRequest({required String recipientId}) async {
    try {
      // Get recipient's contact request permission setting
      final recipientDoc =
          await _firestore.collection('Users').doc(recipientId).get();

      if (!recipientDoc.exists) {
        return false; // User doesn't exist
      }

      final recipientData = recipientDoc.data()!;
      final permissionString =
          recipientData['contactRequestPermission'] as String?;
      final permission = permissionString != null
          ? contactRequestPermissionFromString(permissionString)
          : ContactRequestPermission.all; // Default to all if not set

      // If recipient allows all users, return true
      if (permission == ContactRequestPermission.all) {
        return true;
      }

      // If recipient only allows friends of friends, check mutual contacts
      if (permission == ContactRequestPermission.friendsOfFriends) {
        return await _hasMutualContacts(recipientId);
      }

      return false;
    } catch (e) {
      print('Error checking contact request permission: $e');
      return false;
    }
  }

  // Check if current user has mutual contacts with the recipient
  Future<bool> _hasMutualContacts(String recipientId) async {
    final myId = _authService.getCurrentUser()!.uid;
    if (myId == null) return false;

    try {
      // Get my contacts
      final myContactsSnapshot = await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .get();

      final myContactIds =
          myContactsSnapshot.docs.map((doc) => doc.id).toList();

      if (myContactIds.isEmpty) {
        return false; // I have no contacts
      }

      // Get recipient's contacts
      final recipientContactsSnapshot = await _firestore
          .collection('Users')
          .doc(recipientId)
          .collection('Contacts')
          .get();

      final recipientContactIds =
          recipientContactsSnapshot.docs.map((doc) => doc.id).toList();

      // Check for mutual contacts
      for (final contactId in myContactIds) {
        if (recipientContactIds.contains(contactId)) {
          return true; // Found mutual contact
        }
      }

      return false; // No mutual contacts found
    } catch (e) {
      print('Error checking mutual contacts: $e');
      return false;
    }
  }

  Future<void> sendContactRequest({
    required String contactId,
    required String? message,
    required WidgetRef ref,
    required Function(String error) onFailed,
    required Function() onSuccess,
  }) async {
    // First check if we can send a contact request to this user
    final canSend = await canSendContactRequest(recipientId: contactId);

    if (!canSend) {
      onFailed(
          "This user only accepts contact requests from friends of friends. You need mutual connections to send a request.");
      return;
    }

    try {
      if (message != null && message.isNotEmpty) {
        await _chatService.sendMessage(
          contactId: contactId,
          message: message,
          type: MessageType.text.toShortString(),
          ref: ref,
          onFailed: (error) {
            onFailed(error);
          },
        );
      }
      await _chatService.sendMessage(
        contactId: contactId,
        message: "sent contact request",
        type: MessageType.chatNotification.toShortString(),
        ref: ref,
        onFailed: (error) {
          onFailed(error);
        },
        onSuccess: () {
          _saveContactRequest(contactId);
        },
      );
      final chatRoomId =
          ConversationService().getChatRoomId(contactId: contactId);
      await _chatSettingService.updateMyNotificationInChatRoom(
        chatRoomId: chatRoomId,
        newConversation: "waiting",
        wipeMessagesAfter: "none",
        screenshots: "none",
        messageCopy: "none",
        messageForward: "none",
        messageSharing: "none",
        messageExport: "none",
        messageDeliveryStatus: "none",
        savedMediaToGallery: "none",
        coverMessages: "none",
        clearMessageOffscreen: "none",
      );
      await _chatSettingService.updateContactNotificationInChatRoom(
        chatRoomId: chatRoomId,
        contactId: contactId,
        newConversation: "requested",
        wipeMessagesAfter: "none",
        screenshots: "none",
        messageCopy: "none",
        messageForward: "none",
        messageSharing: "none",
        messageExport: "none",
        messageDeliveryStatus: "none",
        savedMediaToGallery: "none",
        coverMessages: "none",
        clearMessageOffscreen: "none",
      );
      // await ConversationService().storeConversation(
      //   contactId: contactId,
      //   chatRoomId: chatRoomId,
      //   message: "Contact request sent",
      // );

      // Send in-app notification to recipient
      try {
        final myId = _authService.getCurrentUser()?.uid;
        if (myId != null) {
          // Fetch current user's data for notification
          final userDoc = await _firestore.collection('Users').doc(myId).get();
          if (userDoc.exists) {
            final userData = userDoc.data()!;
            final requesterName = StringEncryptionService.decryptData(
              encryptedData: userData['name']?['name'] as String? ?? '',
              identifier: myId,
            );
            final requesterProfileUrl =
                userData['profileImage']?['image'] as String?;

            await _notificationService.sendContactRequestNotification(
              receiverUid: contactId,
              requesterName: requesterName.isNotEmpty ? requesterName : myId,
              chatRoomId: chatRoomId,
              requesterProfileUrl: requesterProfileUrl,
            );
          }
        }
      } catch (e) {
        print('Error sending contact request notification: $e');
        // Don't fail the request if notification fails
      }

      onSuccess();
    } catch (e) {
      onFailed(e.toString());
    }
  }

  Future<void> rejectContactRequest({
    required String chatRoomId,
    required String contactId,
    required Function() onSuccess,
    required WidgetRef ref,
    required Function(String error) onFailed,
  }) async {
    try {
      await _chatService.sendMessage(
        contactId: contactId,
        message: "rejected contact request",
        type: MessageType.chatNotification.toShortString(),
        ref: ref,
        onFailed: (error) {
          throw Exception(error); // Stop and throw if sendMessage fails
        },
        onSuccess: () {
          _removeContactRequest(contactId);
          ConversationService().deleteMyConversation(chatRoomId: chatRoomId);
        },
      );

      await _chatSettingService.updateContactNotificationInChatRoom(
        chatRoomId: chatRoomId,
        contactId: contactId,
        newConversation: "rejected",
      );

      await _chatSettingService.updateMyNotificationInChatRoom(
          chatRoomId: chatRoomId, resetAllToNone: true);

      // Send in-app notification to the original requester
      try {
        final myId = _authService.getCurrentUser()?.uid;
        if (myId != null) {
          // Fetch current user's data for notification
          final userDoc = await _firestore.collection('Users').doc(myId).get();
          if (userDoc.exists) {
            final userData = userDoc.data()!;
            final rejecterName = StringEncryptionService.decryptData(
              encryptedData: userData['name']?['name'] as String? ?? '',
              identifier: myId,
            );

            await _notificationService.sendContactRequestRejectedNotification(
              receiverUid: contactId, // Notify the original requester
              rejecterName: rejecterName.isNotEmpty ? rejecterName : myId,
            );
          }
        }
      } catch (e) {
        print('Error sending contact request rejected notification: $e');
        // Don't fail the rejection if notification fails
      }

      onSuccess();
    } catch (e) {
      // If any step fails
      onFailed(e.toString());
    }
  }

  Future<void> acceptContactRequest({
    required String chatRoomId,
    required String contactId,
    required Function() onSuccess,
    required WidgetRef ref,
    required Function(String error) onFailed,
  }) async {
    try {
      // Check if contact request is already accepted
      final isAccepted = await _chatSettingService.isContactRequestAccepted(
        chatRoomId: chatRoomId,
        contactId: contactId,
      );
      if (isAccepted) {
        // Already accepted, just call onSuccess
        onSuccess();
        return;
      }

      await _chatService.sendMessage(
        contactId: contactId,
        message: "accepted contact request",
        type: MessageType.chatNotification.toShortString(),
        ref: ref,
        onFailed: (error) {
          throw Exception(error);
        },
        onSuccess: () {
          _removeContactRequest(contactId);
          _addToContacts(contactId: contactId);
        },
      );

      final myId = _authService.getCurrentUser()?.uid;

      // CRITICAL FIX: Set notification status to "accepted" from both perspectives
      // This ensures the status persists even if messages are deleted later (e.g., after blocking)

      // 1. Set from my perspective: I accepted the contact's request
      await _chatSettingService.updateContactNotificationInChatRoom(
        chatRoomId: chatRoomId,
        contactId: contactId,
        newConversation: "accepted",
      );

      // 2. Reset my own notification to "none" since I've accepted
      await _chatSettingService.updateMyNotificationInChatRoom(
        chatRoomId: chatRoomId,
        newConversation: "none",
      );

      // 3. CRITICAL FIX: Also set from the contact's perspective
      // When the contact checks if I accepted, they check: chatRooms/$chatRoomId/$myId/notification/newConversation
      // We need to set this to "accepted" so they know I accepted
      // This is done by directly updating the RTDB path from their perspective
      if (myId != null) {
        try {
          // Update the contact's notification about me to "accepted"
          // Path: chatRooms/$chatRoomId/$myId/notification/newConversation = "accepted"
          await DatabaseService.instance.database
              .ref('chatRooms/$chatRoomId/$myId/notification')
              .update({'newConversation': 'accepted'});
          print(
              'Set acceptance status from contact perspective for $chatRoomId');
        } catch (e) {
          print('Error setting acceptance status from contact perspective: $e');
          // Don't fail the acceptance if this fails
        }
      }

      // Sync accepted contact to local Drift database for offline access
      try {
        await ContactSyncService.syncContactToLocal(contactId);
      } catch (e) {
        print('Error syncing accepted contact to local database: $e');
        // Don't fail the acceptance if sync fails
      }

      // Send in-app notification to the original requester
      try {
        final myId = _authService.getCurrentUser()?.uid;
        if (myId != null) {
          // Fetch current user's data for notification
          final userDoc = await _firestore.collection('Users').doc(myId).get();
          if (userDoc.exists) {
            final userData = userDoc.data()!;
            final accepterName = StringEncryptionService.decryptData(
              encryptedData: userData['name']?['name'] as String? ?? '',
              identifier: myId,
            );
            final accepterProfileUrl =
                userData['profileImage']?['image'] as String?;

            await _notificationService.sendContactRequestAcceptedNotification(
              receiverUid: contactId, // Notify the original requester
              accepterName: accepterName.isNotEmpty ? accepterName : myId,
              accepterProfileUrl: accepterProfileUrl,
            );
          }
        }
      } catch (e) {
        print('Error sending contact request accepted notification: $e');
        // Don't fail the acceptance if notification fails
      }

      // If all successful
      onSuccess();
    } catch (e) {
      // If any step fails
      onFailed(e.toString());
    }
  }

//-------------
  Future<void> addToMyContacts(String contactId) async {
    final myId = _authService.getCurrentUser()!.uid;
    try {
      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .doc(contactId)
          .set({
        "contactId": StringEncryptionService.encryptData(
            data: contactId, identifier: myId!),
        'addedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error adding to contacts: $e');
    }
  }

  //-------------

  Future<void> _addToContacts({required String contactId}) async {
    final myId = _authService.getCurrentUser()!.uid;
    try {
      await _firestore
          .collection('Users')
          .doc(contactId)
          .collection('Contacts')
          .doc(myId)
          .set({
        "contactId": StringEncryptionService.encryptData(
            data: myId!, identifier: contactId),
        'addedAt': Timestamp.now(),
      });
      await addToMyContacts(contactId);
    } catch (e) {
      print('Error adding to contacts: $e');
    }
  }

  Future<void> _removeContactRequest(String contactId) async {
    final myId = _authService.getCurrentUser()!.uid;
    try {
      await _firestore
          .collection('Users')
          .doc(contactId)
          .collection("RequestedContacts")
          .doc(myId)
          .delete();
    } catch (e) {
      print('Error removing contact request: $e');
    }
  }

  Future<void> _saveContactRequest(String contactId) async {
    final myId = _authService.getCurrentUser()!.uid;

    try {
      await _firestore
          .collection('Users')
          .doc(myId)
          .collection("RequestedContacts")
          .doc(contactId)
          .set({
        'contactId': StringEncryptionService.encryptData(
            data: contactId, identifier: myId!),
        'requestedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error sending contact request: $e');
    }
  }

  Stream<bool> isMyContact(String contactId) {
    final myId = _authService.getCurrentUser()!.uid;
    final contactDocRef = _firestore
        .collection('Users')
        .doc(myId)
        .collection('Contacts')
        .doc(contactId);

    return contactDocRef.snapshots().map((snapshot) => snapshot.exists);
  }

  Stream<List<ContactUserModel>> fetchBlockedContacts(String myId) async* {
    await for (final snapshot in _firestore
        .collection('Users')
        .doc(myId)
        .collection('BlockedContacts')
        .snapshots()) {
      final List<String> blockedIds =
          snapshot.docs.map((doc) => doc.id).toList();

      if (blockedIds.isEmpty) {
        yield [];
        continue;
      }

      final List<ContactUserModel> blockedUsers = [];

      for (int i = 0; i < blockedIds.length; i += 10) {
        final batch = blockedIds.sublist(
          i,
          (i + 10 > blockedIds.length) ? blockedIds.length : i + 10,
        );

        final userSnapshot = await _firestore
            .collection('Users')
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        final models = userSnapshot.docs.map((doc) {
          final data = doc.data();
          return ContactUserModel.fromJson(json: data, identifier: doc.id);
        }).toList();

        blockedUsers.addAll(models);
      }

      yield blockedUsers;
    }
  }

  Future<void> deleteContact({
    required String contactId,
    VoidCallback? onSuccess,
    Function(String error)? onError,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;

    try {
      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .doc(contactId)
          .delete();

      await _firestore
          .collection('Users')
          .doc(contactId)
          .collection('Contacts')
          .doc(myId)
          .delete();

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error deleting contact: $e');
      if (onError != null) onError(e.toString());
    }
  }

  Future<void> blockContact({
    required String contactId,
    VoidCallback? onSuccess,
    Function(String error)? onError,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;

    try {
      // Remove from contacts
      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .doc(contactId)
          .delete();

      await _firestore
          .collection('Users')
          .doc(contactId)
          .collection('Contacts')
          .doc(myId)
          .delete();

      // Add to blocked contacts
      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('BlockedContacts')
          .doc(contactId)
          .set({
        'contactId': StringEncryptionService.encryptData(
            data: contactId, identifier: myId!),
        'addedAt': Timestamp.now(),
      });

      // Remove from all custom contact lists
      await _removeContactFromAllCustomLists(contactId);

      // Clear shared chat settings (including messageDeletionDuration)
      // This prevents automatic message deletion when user is re-added later
      final chatRoomId =
          ConversationService().getChatRoomId(contactId: contactId);
      try {
        await DatabaseService.instance.database
            .ref('chatRooms/$chatRoomId/sharedChatSettings')
            .remove();
        print('Cleared shared chat settings for blocked contact: $contactId');
      } catch (e) {
        print('Warning: Could not clear shared chat settings: $e');
        // Don't fail the entire block operation if settings clearing fails
      }

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error blocking user: $e');
      if (onError != null) onError(e.toString());
    }
  }

  /// Helper method to remove a contact from all custom contact lists
  Future<void> _removeContactFromAllCustomLists(String contactId) async {
    final myId = _authService.getCurrentUser()!.uid;

    if (myId == null) return;

    try {
      // Get all custom contact lists
      final customListsSnapshot = await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Custom Contacts')
          .get();

      // Process each custom list
      for (final listDoc in customListsSnapshot.docs) {
        final listData = listDoc.data();
        final List<dynamic> contactIds = listData['contactIds'] ?? [];

        // Check if the contact is in this list
        if (contactIds.contains(contactId)) {
          // Remove the contact from this list
          contactIds.remove(contactId);

          // Update the list
          await listDoc.reference.update({
            'contactIds': contactIds,
            'lastUpdated': Timestamp.now(),
          });
        }
      }
    } catch (e) {
      print('Error removing contact from custom lists: $e');
    }
  }

  Future<void> unblockContact({
    required String contactId,
    VoidCallback? onSuccess,
    Function(String error)? onError,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;

    try {
      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('BlockedContacts')
          .doc(contactId)
          .delete();

      if (onSuccess != null) onSuccess();
    } catch (e) {
      print('Error unblocking user: $e');
      if (onError != null) onError(e.toString());
    }
  }

  Stream<List<ContactUserModel>> searchMyContacts(String query, String myId,
      {List<String>? excludeIds}) async* {
    if (query.isEmpty) {
      yield [];
      return;
    }

    query = query.toLowerCase();

    try {
      // Track the last set of matched contact IDs to prevent duplicate emissions
      Set<String> lastMatchedIds = {};

      // Listen to the contacts collection snapshot updates
      await for (final contactSnapshot in _firestore
          .collection('Users')
          .doc(myId)
          .collection('Contacts')
          .snapshots()) {
        final contactIds = contactSnapshot.docs.map((doc) => doc.id).toList();

        if (contactIds.isEmpty) {
          // Only yield if we had results before
          if (lastMatchedIds.isNotEmpty) {
            yield [];
            lastMatchedIds.clear();
          }
          continue;
        }

        // Filter out excluded contact IDs if provided
        List<String> filteredContactIds = contactIds;
        if (excludeIds != null && excludeIds.isNotEmpty) {
          filteredContactIds =
              contactIds.where((id) => !excludeIds.contains(id)).toList();

          if (filteredContactIds.isEmpty) {
            if (lastMatchedIds.isNotEmpty) {
              yield [];
              lastMatchedIds.clear();
            }
            continue;
          }
        }

        final List<ContactUserModel> matchedContacts = [];
        final Set<String> currentMatchedIds = {};

        // Process contact IDs in batches of 10
        for (var i = 0; i < filteredContactIds.length; i += 10) {
          final batch = filteredContactIds.sublist(
            i,
            (i + 10 > filteredContactIds.length)
                ? filteredContactIds.length
                : i + 10,
          );

          final snapshot = await _firestore
              .collection('Users')
              .where(FieldPath.documentId, whereIn: batch)
              .get();

          for (final doc in snapshot.docs) {
            final data = doc.data();
            final contactId = doc.id;

            // Decrypt the email for searching
            final encryptedEmail =
                data['email'] != null ? data['email']['email'] : null;
            String decryptedEmail = '';
            if (encryptedEmail != null) {
              decryptedEmail = StringEncryptionService.decryptData(
                encryptedData: encryptedEmail,
                identifier: contactId,
              ).toLowerCase();
            }

            final user =
                ContactUserModel.fromJson(json: data, identifier: contactId);
            final username = user.username.toLowerCase();

            bool usernameMatches = username.contains(query);
            bool nameMatches = false;

            if (user.name.privacy == PrivacyLevel.public ||
                user.name.privacy == PrivacyLevel.contacts) {
              nameMatches = user.name.name.toLowerCase().contains(query);
            }

            bool phoneMatches = contactId.contains(query);
            bool emailMatches = decryptedEmail.contains(query);

            if (usernameMatches ||
                nameMatches ||
                phoneMatches ||
                emailMatches) {
              matchedContacts.add(user);
              currentMatchedIds.add(contactId);
            }
          }
        }

        // Only yield if the matched contact IDs have changed
        // This prevents re-emitting identical results when the collection changes
        // but the search results remain the same
        if (currentMatchedIds != lastMatchedIds) {
          yield matchedContacts;
          lastMatchedIds = currentMatchedIds;
        }
      }
    } catch (e) {
      print('Error searching contacts: $e');
      yield [];
    }
  }

  Future<void> saveCustomContact({
    required List<String> contactId,
    required String contactList,
    required Function(String error) onFailed,
    required Function() onSuccess,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;

    try {
      await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Custom Contacts')
          .doc(contactList)
          .set({
        'listName': contactList,
        'createdAt': Timestamp.now(),
        'contactIds': contactId,
      });

      onSuccess();
    } catch (e) {
      onFailed(e.toString());
    }
  }

  Future<void> addToExistingCustomList({
    required List<String> contactIdsToAdd,
    required String listName,
    required Function(String error) onFailed,
    required Function() onSuccess,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;

    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      // Reference to the custom list document
      final customListRef = _firestore
          .collection('Users')
          .doc(myId)
          .collection('Custom Contacts')
          .doc(listName);

      // Get current document to retrieve existing contactIds
      final customListDoc = await customListRef.get();

      if (!customListDoc.exists) {
        onFailed('Custom list $listName does not exist');
        return;
      }

      // Get current contactIds array
      List<dynamic> existingContactIds =
          customListDoc.data()?['contactIds'] ?? [];

      // Convert to Set to avoid duplicates
      Set<String> uniqueContactIds =
          Set<String>.from(existingContactIds.cast<String>());

      // Add new contactIds
      uniqueContactIds.addAll(contactIdsToAdd);

      // Update the document with the combined list
      await customListRef.update({
        'contactIds': uniqueContactIds.toList(),
        'lastUpdated': Timestamp.now(),
      });

      onSuccess();
    } catch (e) {
      print('Error adding to existing custom list: $e');
      onFailed(e.toString());
    }
  }

  Stream<Map<String, int>> streamCustomContactLists() async* {
    final myId = _authService.getCurrentUser()!.uid;

    if (myId == null) {
      yield {};
      return;
    }

    try {
      // Listen to changes in custom contacts collection
      await for (final snapshot in _firestore
          .collection('Users')
          .doc(myId)
          .collection('Custom Contacts')
          .snapshots()) {
        final Map<String, int> customListsWithCount = {};

        // Process each custom list document directly from the snapshot
        for (final listDoc in snapshot.docs) {
          final listName = listDoc.id;
          final data = listDoc.data();

          final List<String> contactIds =
              List<String>.from(data['contactIds'] ?? []);
          customListsWithCount[listName] = contactIds.length;
        }

        yield customListsWithCount;
      }
    } catch (e) {
      print('Error streaming custom contact lists: $e');
      yield {};
    }
  }

  // Stream a list of ContactUserModel for custom contact lists
  Stream<List<ContactUserModel>> streamCustomContactListUsers(
      String listName) async* {
    final myId = _authService.getCurrentUser()!.uid;

    if (myId == null) {
      yield [];
      return;
    }

    try {
      // Listen to the custom contact list document to get real-time updates
      await for (final docSnapshot in _firestore
          .collection('Users')
          .doc(myId)
          .collection('Custom Contacts')
          .doc(listName)
          .snapshots()) {
        if (!docSnapshot.exists || docSnapshot.data() == null) {
          yield [];
          continue;
        }

        final data = docSnapshot.data()!;
        final List<String> contactIds =
            List<String>.from(data['contactIds'] ?? []);

        if (contactIds.isEmpty) {
          yield [];
          continue;
        }

        final List<ContactUserModel> contacts = [];

        // Process contact IDs in batches of 10 for efficiency
        for (var i = 0; i < contactIds.length; i += 10) {
          final batch = contactIds.sublist(
            i,
            (i + 10 > contactIds.length) ? contactIds.length : i + 10,
          );

          final snapshot = await _firestore
              .collection('Users')
              .where(FieldPath.documentId, whereIn: batch)
              .get();

          final batchContacts = snapshot.docs.map((doc) {
            final contactData = doc.data();
            return ContactUserModel.fromJson(
                json: contactData, identifier: doc.id);
          }).toList();

          contacts.addAll(batchContacts);
        }

        yield contacts;
      }
    } catch (e) {
      print('Error streaming custom contact list users: $e');
      yield [];
    }
  }

  // Get contact IDs from a specific custom contact list
  Future<List<String>> getCustomContactListIds(String listName) async {
    final myId = _authService.getCurrentUser()!.uid;

    if (myId == null) {
      return [];
    }

    try {
      final docSnapshot = await _firestore
          .collection('Users')
          .doc(myId)
          .collection('Custom Contacts')
          .doc(listName)
          .get();

      if (!docSnapshot.exists) {
        return [];
      }

      final data = docSnapshot.data();
      if (data == null || !data.containsKey('contactIds')) {
        return [];
      }

      return List<String>.from(data['contactIds'] ?? []);
    } catch (e) {
      print('Error getting custom contact list IDs: $e');
      return [];
    }
  }

  // Stream a single ContactUserModel by contact ID
  Stream<ContactUserModel?> streamContactUserById(String contactId) async* {
    if (contactId.isEmpty) {
      yield null;
      return;
    }

    try {
      // Listen to changes in the user document
      await for (final snapshot
          in _firestore.collection('Users').doc(contactId).snapshots()) {
        if (!snapshot.exists || snapshot.data() == null) {
          yield null;
          continue;
        }

        final data = snapshot.data()!;
        yield ContactUserModel.fromJson(json: data, identifier: contactId);
      }
    } catch (e) {
      print('Error streaming contact user by ID: $e');
      yield null;
    }
  }

  /// Remove a contact from a custom contact list
  Future<void> removeContactFromCustomList({
    required List<String> contactIds,
    required String listName,
    required Function(String error) onFailed,
    required Function() onSuccess,
  }) async {
    final myId = _authService.getCurrentUser()!.uid;

    if (myId == null) {
      onFailed('User not authenticated');
      return;
    }

    try {
      // Reference to the custom list document
      final customListRef = _firestore
          .collection('Users')
          .doc(myId)
          .collection('Custom Contacts')
          .doc(listName);

      // Get current document to retrieve existing contactIds
      final customListDoc = await customListRef.get();

      if (!customListDoc.exists) {
        onFailed('Custom list $listName does not exist');
        return;
      }

      // Get current contactIds array
      List<dynamic> existingContactIds =
          customListDoc.data()?['contactIds'] ?? [];

      // Remove the specified contactIds
      existingContactIds.removeWhere((id) => contactIds.contains(id));

      // Update the document with the modified list
      await customListRef.update({
        'contactIds': existingContactIds,
        'lastUpdated': Timestamp.now(),
      });

      onSuccess();
    } catch (e) {
      print('Error removing contact from custom list: $e');
      onFailed(e.toString());
    }
  }

  /// Search contacts within a specific custom contact list
  Stream<List<ContactUserModel>> searchCustomContactListUsers({
    required String listName,
    required String query,
  }) async* {
    final myId = _authService.getCurrentUser()!.uid;

    if (myId == null || query.trim().isEmpty) {
      yield [];
      return;
    }

    final searchQuery = query.toLowerCase().trim();

    try {
      // Listen to the custom contact list document to get real-time updates
      await for (final docSnapshot in _firestore
          .collection('Users')
          .doc(myId)
          .collection('Custom Contacts')
          .doc(listName)
          .snapshots()) {
        if (!docSnapshot.exists || docSnapshot.data() == null) {
          yield [];
          continue;
        }

        final data = docSnapshot.data()!;
        final List<String> contactIds =
            List<String>.from(data['contactIds'] ?? []);

        if (contactIds.isEmpty) {
          yield [];
          continue;
        }

        final List<ContactUserModel> matchedContacts = [];

        // Process contact IDs in batches of 10 for efficiency
        for (var i = 0; i < contactIds.length; i += 10) {
          final batch = contactIds.sublist(
            i,
            (i + 10 > contactIds.length) ? contactIds.length : i + 10,
          );

          final snapshot = await _firestore
              .collection('Users')
              .where(FieldPath.documentId, whereIn: batch)
              .get();

          for (final doc in snapshot.docs) {
            final contactData = doc.data();
            final contactId = doc.id;

            // Decrypt the email for searching
            final encryptedEmail = contactData['email'] != null
                ? contactData['email']['email']
                : null;
            String decryptedEmail = '';
            if (encryptedEmail != null) {
              decryptedEmail = StringEncryptionService.decryptData(
                encryptedData: encryptedEmail,
                identifier: contactId,
              ).toLowerCase();
            }

            final user = ContactUserModel.fromJson(
                json: contactData, identifier: contactId);
            final username = user.username.toLowerCase();
            bool nameMatches = false;

            if (user.name.privacy == PrivacyLevel.public ||
                user.name.privacy == PrivacyLevel.contacts) {
              nameMatches = user.name.name.toLowerCase().contains(searchQuery);
            }

            // Check if any field matches the search query
            bool usernameMatches = username.contains(searchQuery);
            bool phoneMatches = contactId.contains(searchQuery);
            bool emailMatches = decryptedEmail.contains(searchQuery);

            if (usernameMatches ||
                phoneMatches ||
                emailMatches ||
                nameMatches) {
              matchedContacts.add(user);
            }
          }
        }

        yield matchedContacts;
      }
    } catch (e) {
      print('Error searching custom contact list users: $e');
      yield [];
    }
  }

  /// Fetch a user's display name by their phone number.
  /// Resolves phone → uid via the getUidByPhone Cloud Function, then fetches
  /// Users/{uid}. The phone number is still used as the decryption identifier
  /// for backward compatibility (data was encrypted with phone as key).
  Future<String?> getContactNameByPhone(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) return null;
    try {
      // Resolve phone → uid via server-side CF (phone never stored in Firestore path)
      final callable =
          FirebaseFunctions.instance.httpsCallable('getUidByPhone');
      final result = await callable.call({'phoneNumber': phoneNumber});
      final found = (result.data as Map)['found'] as bool? ?? false;
      if (!found) return null;
      final uid = (result.data as Map)['uid'] as String?;
      if (uid == null) return null;

      final doc = await _firestore.collection('Users').doc(uid).get();
      if (!doc.exists) return null;
      final data = doc.data();
      if (data == null) return null;
      // Decrypt name using original phone as identifier (backward compat)
      if (data['name'] != null && data['name']['name'] != null) {
        final encryptedName = data['name']['name'];
        final decryptedName = StringEncryptionService.decryptData(
          encryptedData: encryptedName,
          identifier: phoneNumber,
        );
        return decryptedName;
      }
      // Fallback to username if name is not available
      if (data['username'] != null) {
        return data['username'];
      }
      return null;
    } catch (e) {
      print('Error fetching contact name: $e');
      return null;
    }
  }
}
