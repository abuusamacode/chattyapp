import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_conversation_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';

/// Dialog to forward multiple messages to selected contacts/groups in a single action
class BatchForwardDialog extends ConsumerStatefulWidget {
  final List<BaseMessage> messages;

  const BatchForwardDialog({
    super.key,
    required this.messages,
  });

  @override
  ConsumerState<BatchForwardDialog> createState() => _BatchForwardDialogState();
}

class _BatchForwardDialogState extends ConsumerState<BatchForwardDialog> {
  List<String> selectedIds = [];
  List<ContactUserModel> contacts = [];
  List<ContactUserModel> filteredContacts = [];
  List<GroupConversationModel> groups = [];
  List<GroupConversationModel> filteredGroups = [];
  bool isLoading = true;
  bool isForwarding = false;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _fetchContactsAndGroups();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredContacts = contacts;
        filteredGroups = groups;
      } else {
        filteredContacts = contacts.where((contact) {
          // Only search in name if privacy allows it
          final nameMatch = contact.name.privacy != PrivacyLevel.private
              ? contact.name.name.toLowerCase().contains(query)
              : false;
          // Always allow search by phone number
          final phoneMatch = contact.phone.completePhoneNo.contains(query);
          // Allow search by username
          final usernameMatch = contact.username.toLowerCase().contains(query);
          return nameMatch || phoneMatch || usernameMatch;
        }).toList();
        filteredGroups = groups
            .where((group) =>
                group.groupDetails.groupName.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  Future<void> _fetchContactsAndGroups() async {
    final myId = AuthService().getCurrentUser()?.phoneNumber;
    if (myId == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      // Fetch contacts
      final contactsStream = ContactsService().fetchMyContacts(myId: myId);
      final groupsStream =
          GroupChatService().streamUserGroupConversations(myId);

      // Listen to contacts stream
      contactsStream.listen((contactList) {
        setState(() {
          contacts = contactList;
          filteredContacts = contactList;
        });
      });

      // Listen to groups stream
      groupsStream.listen((groupList) {
        setState(() {
          groups = groupList;
          filteredGroups = groupList;
          isLoading = false;
        });
      });
    } catch (e) {
      AppLogger.instance.e('Error fetching contacts and groups: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  /// Get display name for contact respecting privacy settings
  String _getContactDisplayName(ContactUserModel contact) {
    if (contact.name.privacy != PrivacyLevel.private) {
      return contact.name.name.isNotEmpty
          ? contact.name.name
          : contact.username;
    }
    return contact.username;
  }

  /// Check if phone number should be displayed based on privacy
  bool _shouldShowPhoneNumber(ContactUserModel contact) {
    // Phone number privacy is controlled by the canFind flag
    // Only show if canFind is true (user allowed their number to be discoverable)
    return contact.phone.canFind;
  }

  Future<void> _forwardMessages() async {
    if (selectedIds.isEmpty) {
      CustomSnackBar(context).show(
        message: 'Please select at least one recipient',
        isError: true,
      );
      return;
    }

    setState(() {
      isForwarding = true;
    });

    try {
      final chatService = ChatService();
      final groupChatService = GroupChatService();
      int failureCount = 0;

      for (final recipientId in selectedIds) {
        try {
          // Check if it's a group or contact
          final isGroup = groups.any((g) => g.groupId == recipientId);

          if (isGroup) {
            // Forward to group
            for (final message in widget.messages) {
              try {
                await groupChatService.sendGroupMessage(
                  groupId: recipientId,
                  message: message.message,
                  type: message.type.toShortString(),
                  ref: ref,
                  onFailed: (error) => failureCount++,
                );
              } catch (e) {
                AppLogger.instance.w('Failed to forward message to group: $e');
                failureCount++;
              }
            }
          } else {
            // Forward to contact
            for (final message in widget.messages) {
              try {
                await chatService.sendMessage(
                  contactId: recipientId,
                  message: message.message,
                  type: message.type.toShortString(),
                  ref: ref,
                  onFailed: (error) => failureCount++,
                );
              } catch (e) {
                AppLogger.instance
                    .w('Failed to forward message to contact: $e');
                failureCount++;
              }
            }
          }
        } catch (e) {
          AppLogger.instance
              .w('Error forwarding to recipient $recipientId: $e');
          failureCount += widget.messages.length;
        }
      }

      if (mounted) {
        setState(() {
          isForwarding = false;
        });

        // Show summary
        String summary =
            'Forwarded ${widget.messages.length} message(s) to ${selectedIds.length} recipient(s)';
        if (failureCount > 0) {
          summary += ' ($failureCount failed)';
        }

        CustomSnackBar(context).show(
          message: summary,
          isError: failureCount > 0,
        );

        Navigator.pop(context);
      }
    } catch (e) {
      AppLogger.instance.e('Error forwarding messages: $e');
      if (mounted) {
        setState(() {
          isForwarding = false;
        });
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.error,
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        AppLocalizations.of(context)!.forward,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Info about messages being forwarded
                    Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'Forwarding ${widget.messages.length} message(s)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    // Search field
                    TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!
                            .searchContactsAndGroups,
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    // Contacts list
                    if (filteredContacts.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          AppLocalizations.of(context)!.contacts,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      ...filteredContacts.map((contact) {
                        final recipientId = contact.phone.completePhoneNo;
                        final isSelected = selectedIds.contains(recipientId);
                        final displayName = _getContactDisplayName(contact);
                        final shouldShowPhone = _shouldShowPhoneNumber(contact);

                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                selectedIds.add(recipientId);
                              } else {
                                selectedIds.remove(recipientId);
                              }
                            });
                          },
                          title: Text(
                            displayName,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          subtitle: null,
                          contentPadding: EdgeInsets.zero,
                        );
                      }),
                      SizedBox(height: 12.h),
                    ],
                    // Groups list
                    if (filteredGroups.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          AppLocalizations.of(context)!.groups,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      ...filteredGroups.map((group) {
                        final isSelected = selectedIds.contains(group.groupId);
                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                selectedIds.add(group.groupId);
                              } else {
                                selectedIds.remove(group.groupId);
                              }
                            });
                          },
                          title: Text(
                            group.groupDetails.groupName,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          contentPadding: EdgeInsets.zero,
                        );
                      }),
                    ],
                    // Empty state
                    if (filteredContacts.isEmpty && filteredGroups.isEmpty)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          child: Text(
                            AppLocalizations.of(context)!
                                .noContactsOrGroupsFound,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: isForwarding ? null : () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        ElevatedButton(
          onPressed: isForwarding ? null : _forwardMessages,
          child: isForwarding
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(AppLocalizations.of(context)!.forward),
        ),
      ],
    );
  }
}
