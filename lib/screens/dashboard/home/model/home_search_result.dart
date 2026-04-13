// filepath: /Users/mac/astuteTech/Chattick/lib/screens/dashboard/home/model/home_search_result.dart
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/local_database/model/local_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';

/// Aggregated search result for the Home screen global search
class HomeSearchResult {
  final List<ContactUserModel> contacts;
  final List<GroupChatModel>
      groups; // Now using proper GroupChatModel with populated members
  final List<LocalMessageModel> individualMessages;
  final List<LocalGroupMessageModel> groupMessages;

  const HomeSearchResult({
    required this.contacts,
    required this.groups,
    required this.individualMessages,
    required this.groupMessages,
  });

  static const empty = HomeSearchResult(
    contacts: [],
    groups: [],
    individualMessages: [],
    groupMessages: [],
  );

  bool get isEmpty =>
      contacts.isEmpty &&
      groups.isEmpty &&
      individualMessages.isEmpty &&
      groupMessages.isEmpty;
}
