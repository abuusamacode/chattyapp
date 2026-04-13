import 'dart:async';

import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
// import 'package:chattik/global_widgets/popup_menu/custom_popup_menu.dart';
import 'package:chattik/global_widgets/shimmer/contact_tile_shimmer.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/global_widgets/buttons/small_filled_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/custom_contact_list_users_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/filtered_custom_contacts_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/custom_contact_lists_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/selected_contacts_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/widgets/contact_list_tile.dart';
import 'package:chattik/screens/drawer/manage_contacts/widgets/contacts_options_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../global_widgets/buttons/custom_back_button.dart';
import '../../../../global_widgets/form_field/custom_form_field.dart';
import '../../../../app_data/resources/resource.dart';

class CustomContactListsScreen extends ConsumerStatefulWidget {
  const CustomContactListsScreen({super.key});

  @override
  ConsumerState<CustomContactListsScreen> createState() =>
      _CustomContactListsScreenState();
}

class _CustomContactListsScreenState
    extends ConsumerState<CustomContactListsScreen> {
  String? _selectedCustomList;
  // bool _messageSwitch = true;
  // bool _audioCallSwitch = false;
  // bool _videoCallSwitch = false;
  // bool _voiceMessageSwitch = false;
  // String _notificationSound = "Sweet";
  final List<ContactUserModel> _selectedContacts = [];

  // Add search controller for searching within custom list
  final TextEditingController _searchController = TextEditingController();
  // Add message controller for sending messages
  final TextEditingController _messageController = TextEditingController();
  Timer? _debounce;
  bool _hasInitialized = false; // Track if we've initialized the selected list

  bool get isAnySelected =>
      _selectedContacts.isNotEmpty; // Check if any contact is selected

  // void _handleSelection(ContactUserModel contact) {
  //   setState(() {
  //     if (_selectedContacts.contains(contact)) {
  //       _selectedContacts.remove(contact);
  //     } else {
  //       _selectedContacts.add(contact);
  //     }
  //   });
  // }

  // Initialize the first custom list as selected if available
  void _initializeFirstList(Map<String, int> customLists) {
    if (!_hasInitialized &&
        customLists.isNotEmpty &&
        _selectedCustomList == null) {
      // Use WidgetsBinding to ensure the state update happens after the current build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _selectedCustomList = customLists.keys.first;
            _hasInitialized = true;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // Debounced function to avoid too many calls
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) {
      _debounce?.cancel();
    }
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(
          () {}); // Trigger rebuild when the query has stopped changing for 500ms
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final customContactsAsync = ref.watch(customContactListsStreamProvider);

    // Pre-watch the selected custom list's contacts to keep them loaded
    // This prevents the loading toast from appearing when sending a message
    if (_selectedCustomList != null) {
      ref.watch(customContactListUsersProvider(_selectedCustomList!));
    }

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        ref.read(selectedContactsProvider.notifier).clearSelection();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: CustomBackButton(),
          centerTitle: true,
          title: Text(
            AppLocalizations.of(context)!.customContactLists,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 20.h,
                ),
                // Add search field for searching within the selected list
                if (_selectedCustomList != null)
                  CustomFormField(
                    controller: _searchController,
                    showSuffixIcon: true,
                    hintText: AppLocalizations.of(context)!.usernamePhoneEmail,
                    onChanged: _onSearchChanged,
                  ),
                SizedBox(
                  height: 15.h,
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      customContactsAsync.when(
                        data: (contactLists) {
                          if (contactLists.isEmpty) {
                            return Padding(
                              padding: EdgeInsets.only(right: 15.w),
                              child: Text(
                                AppLocalizations.of(context)!
                                    .tapToCreateACustomList,
                                style: textTheme.bodyMedium,
                              ),
                            );
                          }

                          // Initialize the first list automatically if not already done
                          _initializeFirstList(contactLists);

                          return Row(
                            children: contactLists.entries.map((entry) {
                              final listName = entry.key;
                              final contactCount = entry.value;

                              return Padding(
                                padding: EdgeInsets.only(right: 15.w),
                                child: SmallFilledButton(
                                  verticalPadding: 5,
                                  horizontalPadding: 10,
                                  borderRadius: 10,
                                  fontSize: 14,
                                  onTap: () {
                                    if (_selectedCustomList == listName) {
                                      setState(() {
                                        _selectedCustomList = null;
                                      });
                                    } else {
                                      setState(() {
                                        _selectedCustomList = listName;
                                      });
                                    }
                                  },
                                  filled: _selectedCustomList == listName,
                                  text: "$listName ($contactCount)",
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () => CircularProgressIndicator(),
                        error: (e, _) => Text(AppLocalizations.of(context)!
                            .errorLoadingCustomLists),
                      ),
                      SmallFilledButton(
                        onTap: () {
                          ref
                              .read(selectedContactsProvider.notifier)
                              .clearSelection();
                          Navigator.pushNamed(
                            context,
                            AppRoutes.addCustomContactScreen,
                          );
                        },
                        verticalPadding: 5,
                        horizontalPadding: 10,
                        borderRadius: 10,
                        fontSize: 14,
                        filled: false,
                        text: "+",
                      ),
                    ],
                  ),
                ),
                if (_selectedCustomList != null) ...[
                  // SizedBox(
                  //   height: 20.h,
                  // ),
                  // _listSettingBuilder(
                  //     textTheme: textTheme,
                  //     value: _messageSwitch,
                  //     title: "Mute/Unmute Message",
                  //     onTap: () {
                  //       setState(() {
                  //         _messageSwitch = !_messageSwitch;
                  //       });
                  //     }),
                  // SizedBox(
                  //   height: 15.h,
                  // ),
                  // _listSettingBuilder(
                  //     textTheme: textTheme,
                  //     value: _audioCallSwitch,
                  //     title: "Mute/Unmute Audio Calls",
                  //     onTap: () {
                  //       setState(() {
                  //         _audioCallSwitch = !_audioCallSwitch;
                  //       });
                  //     }),
                  // SizedBox(
                  //   height: 15.h,
                  // ),
                  // _listSettingBuilder(
                  //     textTheme: textTheme,
                  //     value: _videoCallSwitch,
                  //     title: "Mute/Unmute Video Calls",
                  //     onTap: () {
                  //       setState(() {
                  //         _videoCallSwitch = !_videoCallSwitch;
                  //       });
                  //     }),
                  // SizedBox(
                  //   height: 15.h,
                  // ),
                  // _listSettingBuilder(
                  //     textTheme: textTheme,
                  //     value: _voiceMessageSwitch,
                  //     title: "Mute/Unmute Voice Messages",
                  //     onTap: () {
                  //       setState(() {
                  //         _voiceMessageSwitch = !_voiceMessageSwitch;
                  //       });
                  //     }),
                  // SizedBox(
                  //   height: 10.h,
                  // ),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //   crossAxisAlignment: CrossAxisAlignment.center,
                  //   children: [
                  //     Text(
                  //       "Notification Sound",
                  //       style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                  //     ),
                  //     CustomPopupMenu(
                  //       icon: Container(
                  //         padding: EdgeInsets.symmetric(
                  //             horizontal: 12.w, vertical: 8.w),
                  //         decoration: BoxDecoration(
                  //           color: colorScheme.secondaryContainer,
                  //           borderRadius: BorderRadius.circular(6.r),
                  //           border: Border.all(
                  //             color: colorScheme.outline,
                  //             width: 1.w,
                  //           ),
                  //         ),
                  //         child: Center(
                  //           child: Row(
                  //             children: [
                  //               Text(
                  //                 _notificationSound,
                  //                 style: textTheme.bodySmall?.copyWith(
                  //                   fontSize: 14.sp,
                  //                   color: colorScheme.tertiaryFixed,
                  //                 ),
                  //               ),
                  //               SizedBox(width: 5.w),
                  //               Icon(
                  //                 Icons.expand_more,
                  //                 size: 20.sp,
                  //                 color: colorScheme.tertiaryFixed,
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ),
                  //       onSelected: (value) {
                  //         setState(() {
                  //           _notificationSound = value;
                  //         });
                  //       },
                  //       choices: [
                  //         "Sweet",
                  //         "Ting",
                  //         "Ding",
                  //         "Ring",
                  //       ],
                  //     )
                  //   ],
                  // ),
                  SizedBox(
                    height: 15.h,
                  ),
                  CustomFormField(
                      controller: _messageController,
                      showSuffixIcon: true,
                      suffixIcon: InkWell(
                        onTap: () {
                          if (_selectedCustomList == null) {
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .pleaseSelectACustomListFirst,
                              isError: true,
                            );
                            return;
                          }

                          final message = _messageController.text.trim();
                          if (message.isEmpty) {
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .pleaseEnterAMessage,
                              isError: true,
                            );
                            return;
                          }

                          // Get all contacts from the selected custom list
                          final contactsAsync = ref.read(
                              customContactListUsersProvider(
                                  _selectedCustomList!));

                          contactsAsync.when(
                            data: (contacts) {
                              if (contacts.isEmpty) {
                                CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .noContactsFoundInTheSelectedList,
                                  isError: true,
                                );
                                return;
                              }

                              // Show loading indicator
                              LoadingIndicatorDialog(context).show();

                              // Extract contact IDs from all contacts in the list
                              final contactIds = contacts
                                  .map((contact) =>
                                      contact.phone.completePhoneNo)
                                  .toList();

                              // Send message to all contacts in the custom list
                              ChatService().sendMessageToCustomList(
                                contactIds: contactIds,
                                message: message,
                                type: "text",
                                ref: ref,
                                onSuccess: () {
                                  LoadingIndicatorDialog(context).hide();
                                  CustomSnackBar(context).show(
                                    message: AppLocalizations.of(context)!
                                        .messageSentSuccessfullyToAllContactsInTheList,
                                    isError: false,
                                  );
                                  // Clear the message input
                                  _messageController.clear();
                                },
                                onFailed: (error) {
                                  LoadingIndicatorDialog(context).hide();
                                  CustomSnackBar(context).show(
                                    message: AppLocalizations.of(context)!
                                        .failedToSendMessage,
                                    isError: true,
                                  );
                                },
                                onProgress: (sent, total) {
                                  // Optional: You could show progress here
                                  print("Sent $sent of $total messages");
                                },
                              );
                            },
                            loading: () {
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .loadingContacts,
                                isError: false,
                              );
                            },
                            error: (error, stackTrace) {
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .errorLoadingContactsFromList,
                                isError: true,
                              );
                            },
                          );
                        },
                        child: Container(
                          margin: EdgeInsets.all(5.h),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Transform.rotate(
                            angle: -3.14 / 4,
                            child: Icon(
                              Icons.send_outlined,
                              color: colorScheme.surface,
                            ),
                          ),
                        ),
                      ),
                      hintText:
                          AppLocalizations.of(context)!.sendMessageToThatList)
                ],
                SizedBox(
                  height: 15.h,
                ),
                if (_selectedCustomList != null)
                  ContactsOptionsRow(
                    onTapDelete: () {
                      LoadingIndicatorDialog(context).show();

                      final selectedContacts =
                          ref.read(selectedContactsProvider);

                      ContactsService().removeContactFromCustomList(
                        contactIds: selectedContacts
                            .map((contact) => contact.phone.completePhoneNo)
                            .toList(),
                        listName: _selectedCustomList!,
                        onFailed: (error) {
                          LoadingIndicatorDialog(context).hide();
                          debugPrint("Error deleting: $error");
                          CustomSnackBar(context).show(
                            message: AppLocalizations.of(context)!
                                .failedToDeleteContact,
                            isError: true,
                          );
                        },
                        onSuccess: () {
                          LoadingIndicatorDialog(context).hide();

                          CustomSnackBar(context).show(
                            message: AppLocalizations.of(context)!
                                .contactListUpdatedSuccessfully,
                            isError: false,
                          );
                        },
                      );
                      ref
                          .read(selectedContactsProvider.notifier)
                          .clearSelection();
                    },
                    onTapAdd: () {
                      ref
                          .read(selectedContactsProvider.notifier)
                          .clearSelection();

                      Navigator.pushNamed(
                        context,
                        AppRoutes.addCustomContactScreen,
                        arguments: _selectedCustomList,
                      );
                    },
                  ),
                SizedBox(
                  height: 20.h,
                ),
                Container(
                  padding: EdgeInsets.only(top: 15.h),
                  decoration: R.decorations.getContainerBoxDecoration(
                    buildContext: context,
                    color: colorScheme.surface,
                  ),
                  child: _selectedCustomList == null
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: Text(
                              AppLocalizations.of(context)!
                                  .selectACustomListToViewContacts,
                              style: textTheme.bodyMedium
                                  ?.copyWith(fontSize: 16.sp),
                            ),
                          ),
                        )
                      : _buildContactsList(),
                ),
                SizedBox(
                  height: 40.h,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactsList() {
    final textTheme = Theme.of(context).textTheme;
    final searchQuery = _searchController.text.trim();
    final searchActive = searchQuery.isNotEmpty;

    // Use the filtered and sorted contacts provider
    final contactsAsync = ref.watch(filteredAndSortedCustomContactsProvider((
      listName: _selectedCustomList ?? '',
      searchActive: searchActive,
      searchQuery: searchActive ? searchQuery : null,
    )));

    return Column(
      children: [
        // Display contacts
        contactsAsync.when(
          data: (contacts) {
            if (contacts.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  child: Text(
                    searchQuery.isEmpty
                        ? "${AppLocalizations.of(context)!.noContactsIn} $_selectedCustomList ${AppLocalizations.of(context)!.list}"
                        : "${AppLocalizations.of(context)!.noContactsFoundFor} '$searchQuery'",
                    style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                return ContactListTile(
                  contact: contacts[index],
                );
              },
            );
          },
          loading: () => Column(
            children: [
              ContactTileShimmer(),
              SizedBox(height: 10.h),
              ContactTileShimmer(),
            ],
          ),
          error: (e, _) => Center(
            child: Text(
              AppLocalizations.of(context)!.errorLoadingContacts,
              style: textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
            ),
          ),
        ),
      ],
    );
  }
}
