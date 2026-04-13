import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_chat_screen.dart';
import 'package:flutter/material.dart';
import '../../chat/local_database/model/local_chat_room_model.dart';

import '../../chat/chat_screen.dart';

class SearchResultIndividualMessageTile extends StatelessWidget {
  final LocalMessageModel message;
  final ContactUserModel contact;
  const SearchResultIndividualMessageTile(
      {super.key, required this.message, required this.contact});

  @override
  Widget build(BuildContext context) {
    final currentUserId = AuthService().getCurrentUser()?.phoneNumber ?? '';
    final isCurrentUserSender = message.senderId == currentUserId;
    final senderName = isCurrentUserSender ? 'You' : contact.name.name;

    return ListTile(
      leading: Icon(Icons.message),
      title: Text(message.message),
      subtitle: Text('${AppLocalizations.of(context)!.from} $senderName'),
      onTap: () {
        // Open chat with the other user in the conversation
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              contactDetail: contact,
              initialMessageId: message.messageId,
            ),
          ),
        );
      },
    );
  }
}

class SearchResultGroupMessageTile extends StatelessWidget {
  final LocalGroupMessageModel message;
  final GroupChatModel groupModel;
  const SearchResultGroupMessageTile(
      {super.key, required this.message, required this.groupModel});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.groups),
      title: Text(message.message),
      subtitle: Text(
          '${AppLocalizations.of(context)!.group} ${groupModel.groupName}'),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GroupChatScreen(
              groupModel: groupModel,
              // You may need to add initialMessageId to GroupChatScreen if not present
            ),
          ),
        );
      },
    );
  }
}
