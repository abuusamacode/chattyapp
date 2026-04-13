import 'dart:async';

import 'package:chattik/global_widgets/buttons/custom_outline_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/custom_contact_lists_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/my_contacts_stream_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/search_my_contacts_stream_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/selected_contacts_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/widgets/contact_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';
import '../../../../global_widgets/buttons/custom_back_button.dart';
import '../../../../global_widgets/form_field/custom_form_field.dart';
import '../../../../global_widgets/shimmer/contact_tile_shimmer.dart';

class AddCustomContactScreen extends ConsumerStatefulWidget {
  const AddCustomContactScreen({super.key});

  @override
  ConsumerState<AddCustomContactScreen> createState() =>
      _AddCustomContactsScreenState();
}

class _AddCustomContactsScreenState
    extends ConsumerState<AddCustomContactScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _listNameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  Timer? _debounce;
  List<String> _excludeContactIds = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // We'll fetch excluded contacts in didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Get the custom list name from route arguments
    final customContact = ModalRoute.of(context)?.settings.arguments as String?;
    if (customContact != null && _excludeContactIds.isEmpty && !_isLoading) {
      _loadExistingContacts(customContact);
    }
  }

  // Load existing contacts from a custom list to exclude them
  Future<void> _loadExistingContacts(String customContact) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final existingContactIds =
          await ContactsService().getCustomContactListIds(customContact);
      setState(() {
        _excludeContactIds = existingContactIds;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading existing contacts: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final customContact = ModalRoute.of(context)!.settings.arguments as String?;

    // Watch existing custom lists for validation
    final existingListsAsync = ref.watch(customContactListsStreamProvider);

    // Use the updated providers with record syntax for parameters
    final searchContactsAsync = ref.watch(_searchController.text.trim().isEmpty
        ? myContactsStreamProvider((
            myId: AuthService().getCurrentUser()!.phoneNumber!,
            excludeIds: _excludeContactIds,
          ))
        : searchMyContactsStreamProvider((
            query: _searchController.text.trim(),
            myId: AuthService().getCurrentUser()!.phoneNumber!,
            excludeIds: _excludeContactIds,
          )));

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        // Clear selected contacts when popping back
        ref.read(selectedContactsProvider.notifier).clearSelection();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: CustomBackButton(),
          title: Text(
            customContact == null
                ? AppLocalizations.of(context)!.createCustomList
                : '${AppLocalizations.of(context)!.add} $customContact ${AppLocalizations.of(context)!.contacts}',
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                SizedBox(height: 20.h),
                CustomFormField(
                  keyboardType: TextInputType.text,
                  controller: _searchController,
                  showSuffixIcon: true,
                  hintText: AppLocalizations.of(context)!.emailUsernamePhone,
                  onChanged: _onSearchChanged,
                ),

                SizedBox(height: 15.h),
                if (customContact == null) ...[
                  CustomFormField(
                    keyboardType: TextInputType.text,
                    controller: _listNameController,
                    validator: (value) =>
                        _validateListName(value, existingListsAsync),
                    hintText: AppLocalizations.of(context)!.listName,
                  ),
                  SizedBox(height: 15.h),
                ],

                // Display contacts
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 25.h),
                    padding: EdgeInsets.only(top: 15.h),
                    decoration: R.decorations.getContainerBoxDecoration(
                      buildContext: context,
                      color: colorScheme.surface,
                    ),
                    child: searchContactsAsync.when(
                      data: (contacts) {
                        if (contacts.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.h),
                              child: Text(
                                customContact != null &&
                                        _excludeContactIds.isNotEmpty
                                    ? AppLocalizations.of(context)!
                                        .allContactsAreAlreadyInThisList
                                    : _searchController.text.trim().isEmpty
                                        ? AppLocalizations.of(context)!
                                            .searchForContacts
                                        : AppLocalizations.of(context)!
                                            .noContactsFound,
                                style: textTheme.bodyMedium
                                    ?.copyWith(fontSize: 16.sp),
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const AlwaysScrollableScrollPhysics(),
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
                          style:
                              textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                        ),
                      ),
                    ),
                  ),
                ),
                // Create button
                SizedBox(
                  width: 242.w,
                  child: CustomOutlineButton(
                    onTap: () async {
                      if (customContact == null) {
                        if (!_formKey.currentState!.validate()) {
                          CustomSnackBar(context).show(
                            message: AppLocalizations.of(context)!
                                .pleaseEnterAValidListName,
                          );
                          return;
                        }
                      }

                      final selectedContacts =
                          ref.read(selectedContactsProvider);
                      if (selectedContacts.isEmpty) {
                        CustomSnackBar(context).show(
                          message: AppLocalizations.of(context)!
                              .pleaseSelectAtLeastOneContact,
                        );
                        return;
                      }

                      LoadingIndicatorDialog(context).show();

                      if (customContact == null) {
                        await ContactsService().saveCustomContact(
                          contactId: selectedContacts
                              .map((contact) => contact.phone.completePhoneNo)
                              .toList(),
                          contactList: _listNameController.text.trim(),
                          onFailed: (error) {
                            LoadingIndicatorDialog(context).hide();
                            debugPrint("Error saving contact list: $error");
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .failedToSaveContactList,
                            );
                          },
                          onSuccess: () {
                            LoadingIndicatorDialog(context).hide();
                            Navigator.pop(
                                context, _listNameController.text.trim());
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .contactListSavedSuccessfully,
                              isError: false,
                            );
                          },
                        );
                      } else {
                        await ContactsService().addToExistingCustomList(
                          listName: customContact,
                          contactIdsToAdd: selectedContacts
                              .map((contact) => contact.phone.completePhoneNo)
                              .toList(),
                          onFailed: (error) {
                            LoadingIndicatorDialog(context).hide();
                            debugPrint("Error adding contacts: $error");
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .failedToAddContacts,
                            );
                          },
                          onSuccess: () {
                            LoadingIndicatorDialog(context).hide();
                            Navigator.pop(context, customContact);
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .contactsAddedSuccessfully,
                              isError: false,
                            );
                          },
                        );
                      }
                    },
                    buttonText: customContact == null
                        ? AppLocalizations.of(context)!.createList
                        : AppLocalizations.of(context)!.addContacts,
                  ),
                ),
                SizedBox(height: 50.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Custom validator for list names to prevent duplicates
  String? _validateListName(
      String? value, AsyncValue<Map<String, int>> existingListsAsync) {
    // First check if the value is empty
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context)!.pleaseEnterAListName;
    }

    // Then check for duplicates using the async value
    return existingListsAsync.when(
      data: (existingLists) {
        if (existingLists.containsKey(value.trim())) {
          return AppLocalizations.of(context)!.listNameAlreadyExists;
        }
        return null; // Valid name
      },
      loading: () => null, // Don't show error while loading
      error: (_, __) =>
          null, // Don't block user if there's an error fetching existing lists
    );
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
}
