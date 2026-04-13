// filepath: /Users/mac/astuteTech/Chattick/lib/screens/dashboard/home/service/home_search_service.dart
import 'dart:async';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/service/local_chat_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import '../model/home_search_result.dart';

/// Service that performs aggregated search across contacts, groups and messages
class HomeSearchService {
  final _auth = AuthService();
  final _contactsService = ContactsService();
  final _localChatService = LocalChatService();
  final _groupChatService = GroupChatService();

  Future<HomeSearchResult> searchAll(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) return HomeSearchResult.empty;
    final myId = _auth.getCurrentUser()?.phoneNumber;
    if (myId == null) return HomeSearchResult.empty;

    try {
      // Add timeout to prevent hanging searches
      final searchTimeout = Duration(seconds: 10);

      final contactsFuture = _contactsService
          .searchMyContacts(query, myId)
          .first
          .timeout(searchTimeout)
          .catchError((_) => <ContactUserModel>[]);

      final groupChatsFuture =
          LocalGroupChatService.searchGroupChats(query, myId)
              .timeout(searchTimeout)
              .catchError((_) => <GroupChatModel>[]);

      final groupMessagesFuture =
          LocalGroupChatService.searchGroupMessages(query, myId)
              .timeout(searchTimeout)
              .catchError((_) => <LocalGroupMessageModel>[]);

      final individualMessagesFuture = _localChatService
          .searchMessages(query, myId)
          .timeout(searchTimeout)
          .catchError((_) => <LocalMessageModel>[]);

      final results = await Future.wait([
        contactsFuture, // 0
        groupChatsFuture, //1
        groupMessagesFuture, //2
        individualMessagesFuture, //3
      ]);

      final contacts = results[0] as List<ContactUserModel>;
      final groups = results[1] as List<GroupChatModel>;
      final groupMessages = results[2] as List<LocalGroupMessageModel>;
      final individualMessages = results[3] as List<LocalMessageModel>;

      return HomeSearchResult(
        contacts: contacts,
        groups: groups,
        individualMessages: individualMessages,
        groupMessages: groupMessages,
      );
    } catch (e) {
      // Log error and return empty result instead of throwing
      print('Search error: $e');
      return HomeSearchResult.empty;
    }
  }

  /// Get enriched individual messages with proper contact info
  Future<List<EnrichedIndividualMessage>> getEnrichedIndividualMessages(
      List<LocalMessageModel> messages) async {
    final enriched = <EnrichedIndividualMessage>[];

    for (final message in messages) {
      try {
        // Use existing getContactNameByPhone method and create contact model
        final contactName =
            await _contactsService.getContactNameByPhone(message.senderId);
        final contact = contactName != null
            ? _createContactFromName(message.senderId, contactName)
            : _createFallbackContact(message.senderId);

        enriched.add(EnrichedIndividualMessage(
          message: message,
          contact: contact,
        ));
      } catch (e) {
        // Create fallback contact if fetch fails
        enriched.add(EnrichedIndividualMessage(
          message: message,
          contact: _createFallbackContact(message.senderId),
        ));
      }
    }

    return enriched;
  }

  /// Get enriched group messages with proper group info
  Future<List<EnrichedGroupMessage>> getEnrichedGroupMessages(
      List<LocalGroupMessageModel> messages) async {
    final enriched = <EnrichedGroupMessage>[];

    for (final message in messages) {
      try {
        final group = await _groupChatService.getGroupById(message.groupId);
        if (group != null) {
          enriched.add(EnrichedGroupMessage(
            message: message,
            group: group,
          ));
        }
      } catch (e) {
        print('Failed to fetch group ${message.groupId}: $e');
        // Skip messages where group fetch fails
      }
    }

    return enriched;
  }

  ContactUserModel _createContactFromName(String phoneNumber, String name) {
    return ContactUserModel(
      username: phoneNumber,
      email: EmailModel(
        email: '',
        privacy: PrivacyLevel.private,
        isVerified: false,
        canFind: false,
      ),
      phone: PhoneNoModel(
        number: phoneNumber,
        dialCode: '',
        canFind: false,
      ),
      name: NameModel(
        name: name,
        privacy: PrivacyLevel.public,
      ),
      address: null,
      bio: null,
      dob: null,
      profileImage: null,
      gender: null,
      points: 0,
    );
  }

  ContactUserModel _createFallbackContact(String phoneNumber) {
    return ContactUserModel(
      username: phoneNumber,
      email: EmailModel(
        email: '',
        privacy: PrivacyLevel.private,
        isVerified: false,
        canFind: false,
      ),
      phone: PhoneNoModel(
        number: phoneNumber,
        dialCode: '',
        canFind: false,
      ),
      name: NameModel(
        name: phoneNumber,
        privacy: PrivacyLevel.public,
      ),
      address: null,
      bio: null,
      dob: null,
      profileImage: null,
      gender: null,
      points: 0,
    );
  }
}

// Helper classes for enriched results
class EnrichedIndividualMessage {
  final LocalMessageModel message;
  final ContactUserModel contact;

  EnrichedIndividualMessage({
    required this.message,
    required this.contact,
  });
}

class EnrichedGroupMessage {
  final LocalGroupMessageModel message;
  final GroupChatModel group;

  EnrichedGroupMessage({
    required this.message,
    required this.group,
  });
}
