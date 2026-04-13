import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/base_message.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/app_data/provider/defualt_chat_room_settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';

class ForwardMessageDialog extends ConsumerStatefulWidget {
  final Function(List<String> selectedIds) onConfirm;
  final BaseMessage message;

  const ForwardMessageDialog({
    super.key,
    required this.onConfirm,
    required this.message,
  });

  @override
  ConsumerState<ForwardMessageDialog> createState() =>
      _ForwardMessageDialogState();
}

class _ForwardMessageDialogState extends ConsumerState<ForwardMessageDialog> {
  List<String> selectedIds = [];
  List<ContactUserModel> contacts = [];
  List<ContactUserModel> filteredContacts = [];
  List<GroupChatModel> groups = [];
  List<GroupChatModel> filteredGroups = [];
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
          // Always allow search by username and phone
          final usernameMatch = contact.username.toLowerCase().contains(query);
          final phoneMatch = contact.phone.completePhoneNo.contains(query);
          return nameMatch || usernameMatch || phoneMatch;
        }).toList();
        filteredGroups = groups
            .where((group) => group.groupName.toLowerCase().contains(query))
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
          groups = groupList.map((g) => g.groupDetails).toList();
          filteredGroups = groups;
          isLoading = false;
        });
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.failedToLoadContactsAndGroups,
          isError: true,
        );
      }
    }
  }

  void _toggleSelection(String id) {
    setState(() {
      if (selectedIds.contains(id)) {
        selectedIds.remove(id);
      } else {
        selectedIds.add(id);
      }
    });
  }

  Future<void> _forwardMessage() async {
    if (selectedIds.isEmpty || isForwarding) return;

    setState(() {
      isForwarding = true;
    });

    try {
      // Ensure default chat room settings are available
      final defaultSettings = ref.read(defaultChatRoomSettingsProvider);
      if (defaultSettings == null) {
        await ref
            .read(defaultChatRoomSettingsProvider.notifier)
            .fetchDefaultChatSettings();
      }

      int successCount = 0;
      int failureCount = 0;

      for (final id in selectedIds) {
        try {
          // Check if it's a contact
          final contact = contacts.firstWhere(
            (c) => c.phone.completePhoneNo == id,
            orElse: () =>
                throw Exception(AppLocalizations.of(context)!.contactNotFound),
          );

          // Forward to individual contact
          if (widget.message.type == MessageType.text) {
            await ChatService().sendMessage(
              contactId: contact.phone.completePhoneNo,
              message: widget.message.message,
              type: widget.message.type.toShortString(),
              ref: ref,
              onFailed: (error) {
                print(
                    'Failed to forward to contact ${contact.phone.completePhoneNo}: $error');
                failureCount++;
              },
              onSuccess: () {
                print(
                    'Successfully forwarded to contact ${contact.phone.completePhoneNo}');
                successCount++;
              },
            );
          } else if (widget.message.type == MessageType.image ||
              widget.message.type == MessageType.video ||
              widget.message.type == MessageType.document ||
              widget.message.type == MessageType.audio) {
            await ChatService().sendMessageWithMedia(
              contactId: contact.phone.completePhoneNo,
              filePaths: [widget.message.media!.url!],
              type: widget.message.type,
              ref: ref,
              onFailed: (error) {
                print(
                    'Failed to forward media to contact ${contact.phone.completePhoneNo}: $error');
                failureCount++;
              },
              onSuccess: () {
                print(
                    'Successfully forwarded media to contact ${contact.phone.completePhoneNo}');
                successCount++;
              },
            );
          }
        } catch (e) {
          print('Error forwarding to $id: $e');
          if (e.toString().contains('Contact not found')) {
            // If contact not found, check if it's a group
            final group = groups.firstWhere(
              (g) => g.groupId == id,
              orElse: () =>
                  throw Exception(AppLocalizations.of(context)!.groupNotFound),
            );

            if (widget.message.type == MessageType.text) {
              // Forward to group
              await GroupChatService().sendGroupMessage(
                groupId: group.groupId,
                message: widget.message.message,
                type: widget.message.type.toShortString(),
                ref: ref,
                onFailed: (error) {
                  print('Failed to forward to group ${group.groupId}: $error');
                  failureCount++;
                },
                onSuccess: () {
                  print('Successfully forwarded to group ${group.groupId}');
                  successCount++;
                },
              );
            } else if (widget.message.type == MessageType.image ||
                widget.message.type == MessageType.video ||
                widget.message.type == MessageType.document ||
                widget.message.type == MessageType.audio) {
              await GroupChatService().sendGroupMessageWithMedia(
                groupId: group.groupId,
                filePaths: [widget.message.media!.url!],
                type: widget.message.type,
                ref: ref,
                onFailed: (error) {
                  print(
                      'Failed to forward media to group ${group.groupId}: $error');
                  failureCount++;
                },
                onSuccess: () {
                  print(
                      'Successfully forwarded media to group ${group.groupId}');
                  successCount++;
                },
              );
            }
          } else {
            failureCount++;
          }
        }

        // Small delay to avoid overwhelming the server
        await Future.delayed(const Duration(milliseconds: 100));
      }

      if (mounted) {
        Navigator.pop(context);

        String message;
        if (failureCount == 0) {
          message = AppLocalizations.of(context)!.messageForwarded;
        } else if (successCount == 0) {
          message = AppLocalizations.of(context)!.failedToForwardMessage;
        } else {
          message = AppLocalizations.of(context)!.messageForwarded;
        }

        CustomSnackBar(context).show(
          message: message,
          isError: failureCount > 0,
        );

        widget.onConfirm(selectedIds);
      }
    } catch (e) {
      print('Error in _forwardMessage: $e');
      if (mounted) {
        CustomSnackBar(context).show(
          message: AppLocalizations.of(context)!.failedToForwardMessage,
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isForwarding = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 350.w,
        height: 600.h,
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.forwardTo,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            SizedBox(height: 12.h),

            // Search Bar
            TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchContactsAndGroups,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
              ),
            ),

            SizedBox(height: 16.h),

            // Content
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Recent contacts section (can be enhanced later)
                          if (selectedIds.isNotEmpty) ...[
                            Text(
                              '${selectedIds.length} ${AppLocalizations.of(context)!.selected}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Divider(),
                            SizedBox(height: 8.h),
                          ],

                          // Contacts Section
                          if (filteredContacts.isNotEmpty) ...[
                            Text(
                              AppLocalizations.of(context)!.contacts,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            ...filteredContacts
                                .map((contact) => _buildContactTile(contact)),
                            SizedBox(height: 16.h),
                          ],

                          // Groups Section
                          if (filteredGroups.isNotEmpty) ...[
                            Text(
                              AppLocalizations.of(context)!.groups,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface.withOpacity(0.7),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            ...filteredGroups
                                .map((group) => _buildGroupTile(group)),
                          ],

                          if (filteredContacts.isEmpty &&
                              filteredGroups.isEmpty &&
                              !isLoading)
                            Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 32.h),
                                child: Text(
                                  _searchController.text.isEmpty
                                      ? AppLocalizations.of(context)!
                                          .noContactsOrGroupsFound
                                      : AppLocalizations.of(context)!
                                          .noResultsFound,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color:
                                        colorScheme.onSurface.withOpacity(0.5),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),

            SizedBox(height: 16.h),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: isForwarding ? null : () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
                SizedBox(width: 12.w),
                ElevatedButton(
                  onPressed: selectedIds.isEmpty || isForwarding
                      ? null
                      : _forwardMessage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: isForwarding
                      ? SizedBox(
                          width: 16.w,
                          height: 16.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colorScheme.onPrimary,
                            ),
                          ),
                        )
                      : Text(AppLocalizations.of(context)!.send),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactTile(ContactUserModel contact) {
    final isSelected = selectedIds.contains(contact.phone.completePhoneNo);
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => _toggleSelection(contact.phone.completePhoneNo),
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
        child: Row(
          children: [
            // Profile Avatar
            CircleAvatar(
              radius: 20.r,
              backgroundColor: colorScheme.primary.withOpacity(0.1),
              child: Text(
                (contact.name.privacy != PrivacyLevel.private
                            ? contact.name.name
                            : contact.username)
                        .trim()
                        .isNotEmpty
                    ? (contact.name.privacy != PrivacyLevel.private
                            ? contact.name.name
                            : contact.username)
                        .trim()[0]
                        .toUpperCase()
                    : '?',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ),

            SizedBox(width: 12.w),

            // Contact Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name.privacy != PrivacyLevel.private
                        ? (contact.name.name.isNotEmpty
                            ? contact.name.name
                            : contact.username)
                        : contact.username,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  if (contact.name.name.isNotEmpty &&
                      contact.username.isNotEmpty)
                    Text(
                      '@${contact.username}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                    ),
                ],
              ),
            ),

            // Selection Indicator
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurface.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupTile(GroupChatModel group) {
    final isSelected = selectedIds.contains(group.groupId);
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => _toggleSelection(group.groupId),
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
        child: Row(
          children: [
            // Group Avatar
            CircleAvatar(
              radius: 20.r,
              backgroundColor: colorScheme.secondary.withOpacity(0.1),
              child: Icon(
                Icons.group,
                color: colorScheme.secondary,
                size: 20.r,
              ),
            ),

            SizedBox(width: 12.w),

            // Group Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.groupName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    '${group.members.length} ${AppLocalizations.of(context)!.members}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                  ),
                ],
              ),
            ),

            // Selection Indicator
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.onSurface.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }
}
