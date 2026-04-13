import 'package:chattik/app_data/resources/app_strings.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:chattik/core/logging/app_logger.dart';

import '../../../drawer/manage_contacts/model/contact_user_model.dart';

class HomeService {
  final FirebaseDatabase _realTimeDb = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: AppStrings().rtdbUrl,
  );
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ContactUserModel>> streamConversationContacts(String myId) {
    final conversationRef =
        _realTimeDb.ref().child('users/$myId/conversations');

    return conversationRef.onValue.asyncMap((event) async {
      try {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;

        if (data == null) return [];

        final List<ContactUserModel> contacts = [];

        for (var entry in data.entries) {
          try {
            final map = Map<String, dynamic>.from(entry.value);
            final contactId = map['contactId'] as String;

            // Fetch contact detail from Firestore
            final contactSnap =
                await _firestore.collection('Users').doc(contactId).get();
            if (!contactSnap.exists) continue;

            final contactDetail = ContactUserModel.fromJson(
              json: contactSnap.data()!,
              identifier: contactId,
            );

            contacts.add(contactDetail);
          } catch (e) {
            AppLogger.instance.e('Error fetching contact for conversation', e);
          }
        }

        return contacts;
      } catch (e) {
        AppLogger.instance.e('Error in streamConversationContacts', e);
        return [];
      }
    });
  }

  Stream<int> streamTotalUnseenMessageCount(String myId) {
    final userConversationsRef = _realTimeDb.ref('users/$myId/conversations');

    return userConversationsRef.onValue.asyncMap((event) async {
      try {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;

        if (data == null) return 0;

        int totalUnseen = 0;

        for (var entry in data.entries) {
          try {
            final map = Map<String, dynamic>.from(entry.value);
            final chatRoomId = map['chatRoomId'] as String;

            final messagesSnapshot =
                await _realTimeDb.ref('chatRooms/$chatRoomId/messages').get();

            if (!messagesSnapshot.exists) continue;

            final messageData = messagesSnapshot.value as Map<dynamic, dynamic>;

            for (var messageEntry in messageData.entries) {
              final messageMap = Map<String, dynamic>.from(messageEntry.value);

              final deletedBy = messageMap['deletedBy'];
              final senderId = messageMap['senderId'];
              final status = messageMap['status'];

              final isDeleted = deletedBy is List && deletedBy.contains(myId);
              final isUnread = (status == 'sent' || status == 'delivered') &&
                  senderId != myId;

              if (!isDeleted && isUnread) {
                totalUnseen++;
              }
            }
          } catch (e) {
            AppLogger.instance
                .e('Error counting unseen messages in chatRoom', e);
          }
        }

        return totalUnseen;
      } catch (e) {
        AppLogger.instance.e('Error in streamTotalUnseenMessageCount', e);
        return 0;
      }
    });
  }
}
