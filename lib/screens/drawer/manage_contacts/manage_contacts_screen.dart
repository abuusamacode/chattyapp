import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/shimmer/contact_tile_shimmer.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/filtered_contacts_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/widgets/contacts_options_row.dart';
import 'package:chattik/screens/drawer/manage_contacts/widgets/my_contact_info_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app_data/resources/resource.dart';
import '../../auth/service/auth_service.dart';

import 'dart:async';

class ManageContactsScreen extends ConsumerStatefulWidget {
  const ManageContactsScreen({super.key});

  @override
  ConsumerState<ManageContactsScreen> createState() =>
      _ManageContactsScreenState();
}

class _ManageContactsScreenState extends ConsumerState<ManageContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final myId = AuthService().getCurrentUser()!.phoneNumber!;
    final searchQuery = _searchController.text.trim();
    final searchActive = searchQuery.isNotEmpty;

    // Use the filtered and sorted contacts provider
    final contactsAsync = ref.watch(filteredAndSortedContactsProvider((
      myId: myId,
      searchActive: searchActive,
      searchQuery: searchActive ? searchQuery : null,
    )));

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(AppLocalizations.of(context)!.manageContacts,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            )),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.r),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 20.h,
              ),
              CustomFormField(
                controller: _searchController,
                showSuffixIcon: true,
                hintText: AppLocalizations.of(context)!.nameUsernamePhone,
                onChanged: _onSearchChanged,
              ),
              SizedBox(
                height: 15.h,
              ),
              ContactsOptionsRow(
                onTapInvite: () {
                  Navigator.pushNamed(context, AppRoutes.referralDashboard);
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
                child: contactsAsync.when(
                  data: (contacts) {
                    print(
                        "Contacts length: ${contacts.length}"); // Debugging line
                    if (contacts.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.h),
                          child: Text(
                            _searchController.text.trim().isEmpty
                                ? AppLocalizations.of(context)!
                                    .addContactsToChat
                                : AppLocalizations.of(context)!.noContactsFound,
                            style:
                                textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,

                      ///physics: const NeverScrollableScrollPhysics(),
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        return MyContactInfoTile(contact: contacts[index]);
                      },
                    );
                  },
                  loading: () {
                    print("Loading contacts..."); // Debugging line
                    return Column(
                      children: [
                        ContactTileShimmer(),
                        SizedBox(height: 10.h),
                        ContactTileShimmer(),
                      ],
                    );
                  },
                  error: (e, _) => Center(
                      child: Text(
                          AppLocalizations.of(context)!.errorLoadingContacts,
                          style:
                              textTheme.bodyMedium?.copyWith(fontSize: 16.sp))),
                ),
              ),
              SizedBox(
                height: 40.h,
              ),
            ],
          ),
        ),
      ),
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
