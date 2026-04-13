import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/global_widgets/buttons/custom_main_button.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/conversation_stream_provider.dart';
import '../model/chat_filter_model.dart';
import '../provider/chat_filter_provider.dart';

class CreateFilterDialog extends ConsumerStatefulWidget {
  final ChatFilterType type;
  final ChatFilterModel? existingFilter;

  const CreateFilterDialog({
    super.key,
    required this.type,
    this.existingFilter,
  });

  @override
  ConsumerState<CreateFilterDialog> createState() => _CreateFilterDialogState();
}

class _CreateFilterDialogState extends ConsumerState<CreateFilterDialog> {
  final TextEditingController _nameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  List<String> _selectedChatIds = [];
  List<String> _selectedContactIds = [];
  List<String> _selectedGroupIds = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingFilter != null) {
      _nameController.text = widget.existingFilter!.name;
      _selectedChatIds = List.from(widget.existingFilter!.includedChatIds);
      _selectedContactIds =
          List.from(widget.existingFilter!.includedContactIds);
      _selectedGroupIds = List.from(widget.existingFilter!.includedGroupIds);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final myId = AuthService().getCurrentUser()?.phoneNumber;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: 400.w,
        ),
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              widget.existingFilter != null ? 'Edit Filter' : 'Create Filter',
              style: textTheme.titleLarge?.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 20.h),

            // Filter name input
            Form(
              key: _formKey,
              child: CustomFormField(
                controller: _nameController,
                hintText: 'Filter name',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a filter name';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(height: 20.h),

            // Filter type info
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                children: [
                  Icon(
                    _getFilterIcon(),
                    color: colorScheme.primary,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      _getFilterDescription(),
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                        color: colorScheme.tertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Chat/Contact selection for custom filters
            if (widget.type == ChatFilterType.custom) ...[
              Expanded(
                child: _buildSelectionSection(myId),
              ),
              SizedBox(height: 20.h),
            ],

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancel',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: CustomMainButton(
                    buttonText:
                        widget.existingFilter != null ? 'Update' : 'Create',
                    onPressed: _isLoading ? null : _handleSave,
                    //    isLoading: _isLoading,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFilterIcon() {
    switch (widget.type) {
      case ChatFilterType.unread:
        return Icons.mark_chat_unread_outlined;
      case ChatFilterType.groups:
        return Icons.group_outlined;
      case ChatFilterType.archived:
        return Icons.archive_outlined;
      case ChatFilterType.broadcast:
        return Icons.campaign_outlined;
      case ChatFilterType.custom:
        return Icons.filter_list_outlined;
      default:
        return Icons.chat_outlined;
    }
  }

  String _getFilterDescription() {
    switch (widget.type) {
      case ChatFilterType.unread:
        return 'Shows only conversations with unread messages';
      case ChatFilterType.groups:
        return 'Shows only group conversations';
      case ChatFilterType.archived:
        return 'Shows only archived conversations';
      case ChatFilterType.broadcast:
        return 'Shows only broadcast lists';
      case ChatFilterType.custom:
        return 'Select specific chats to include in this filter';
      default:
        return 'Shows all conversations';
    }
  }

  Widget _buildSelectionSection(String? myId) {
    if (myId == null) return  Center(child: Text(AppLocalizations.of(context)!.pleaseLogIn));

    final conversationsAsync =
        ref.watch(combinedConversationStreamProvider(myId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Chats',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(height: 10.h),
        Expanded(
          child: conversationsAsync.when(
            data: (conversations) {
              if (conversations.isEmpty) {
                return  Center(child: Text(AppLocalizations.of(context)!.noConversationsFound));
              }

              return ListView.builder(
                itemCount: conversations.length,
                itemBuilder: (context, index) {
                  final conversation = conversations[index];
                  final isSelected = _isConversationSelected(conversation);

                  return CheckboxListTile(
                    value: isSelected,
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          _selectConversation(conversation);
                        } else {
                          _deselectConversation(conversation);
                        }
                      });
                    },
                    title: Text(
                      conversation is GroupConversationItem
                          ? (conversation
                              .groupConversation.groupDetails.groupName)
                          : ((conversation as RegularConversationItem)
                              .conversation
                              .contactDetail
                              .name
                              .name),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                          ),
                    ),
                    subtitle: conversation.lastMessage.trim().isNotEmpty
                        ? Text(
                            conversation.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                    ),
                          )
                        : null,
                    secondary: conversation is GroupConversationItem
                        ? Icon(Icons.group, size: 20.sp)
                        : Icon(Icons.person, size: 20.sp),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Text(AppLocalizations.of(context)!.errorLoadingConversations),
            ),
          ),
        ),
      ],
    );
  }

  bool _isConversationSelected(ConversationItem conversation) {
    final isRegularConversation = conversation is RegularConversationItem;
    final isGroupConversation = conversation is GroupConversationItem;
    final regularConv =
        isRegularConversation ? (conversation).conversation : null;
    final groupConv =
        isGroupConversation ? (conversation).groupConversation : null;
    final chatRoomId = regularConv?.chatRoomId ?? groupConv?.groupId ?? '';
    // final contactId = regularConv?.contactId ?? '';
    if (_selectedChatIds.contains(chatRoomId)) return true;

    if (groupConv != null) {
      return _selectedGroupIds.contains(groupConv.groupId);
    } else if (regularConv != null) {
      return _selectedContactIds
          .contains(regularConv.contactDetail.phone.completePhoneNo);
    }

    return false;
  }

  void _selectConversation(ConversationItem conversation) {
    final isRegularConversation = conversation is RegularConversationItem;
    final isGroupConversation = conversation is GroupConversationItem;
    final regularConv =
        isRegularConversation ? (conversation).conversation : null;
    final groupConv =
        isGroupConversation ? (conversation).groupConversation : null;
    final chatRoomId = regularConv?.chatRoomId ?? groupConv?.groupId ?? '';
    _selectedChatIds.add(chatRoomId);

    if (groupConv != null) {
      if (!_selectedGroupIds.contains(groupConv.groupId)) {
        _selectedGroupIds.add(groupConv.groupId);
      }
    } else if (regularConv != null) {
      if (!_selectedContactIds
          .contains(regularConv.contactDetail.phone.completePhoneNo)) {
        _selectedContactIds
            .add(regularConv.contactDetail.phone.completePhoneNo);
      }
    }
  }

  void _deselectConversation(ConversationItem conversation) {
    final isRegularConversation = conversation is RegularConversationItem;
    final isGroupConversation = conversation is GroupConversationItem;
    final regularConv =
        isRegularConversation ? (conversation).conversation : null;
    final groupConv =
        isGroupConversation ? (conversation).groupConversation : null;
    final chatRoomId = regularConv?.chatRoomId ?? groupConv?.groupId ?? '';
    _selectedChatIds.remove(chatRoomId);

    if (groupConv != null) {
      _selectedGroupIds.remove(groupConv.groupId);
    } else if (regularConv != null) {
      _selectedContactIds
          .remove(regularConv.contactDetail.phone.completePhoneNo);
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.type == ChatFilterType.custom &&
        _selectedChatIds.isEmpty &&
        _selectedContactIds.isEmpty &&
        _selectedGroupIds.isEmpty) {
      CustomSnackBar(context).show(
        message: 'Please select at least one chat',
        isError: true,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.existingFilter != null) {
        // Update existing filter
        await ref.read(chatFilterNotifierProvider.notifier).updateFilter(
              filterId: widget.existingFilter!.id,
              name: _nameController.text.trim(),
              includedChatIds: _selectedChatIds,
              includedContactIds: _selectedContactIds,
              includedGroupIds: _selectedGroupIds,
            );
      } else {
        // Create new filter
        await ref.read(chatFilterNotifierProvider.notifier).createFilter(
              name: _nameController.text.trim(),
              type: widget.type,
              includedChatIds: _selectedChatIds,
              includedContactIds: _selectedContactIds,
              includedGroupIds: _selectedGroupIds,
            );
      }

      if (mounted) {
        Navigator.of(context).pop();
        CustomSnackBar(context).show(
          message: widget.existingFilter != null
              ? 'Filter updated successfully'
              : 'Filter created successfully',
          isError: false,
        );
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar(context).show(
          message:
              'Error ${widget.existingFilter != null ? 'updating' : 'creating'} filter: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
