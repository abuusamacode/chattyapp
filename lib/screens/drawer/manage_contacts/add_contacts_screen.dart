import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/search_contacts_stream_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/widgets/search_contact_info_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/form_field/custom_form_field.dart';
import '../../../global_widgets/shimmer/contact_tile_shimmer.dart';
import '../../../app_data/resources/resource.dart';

import 'dart:async';

class AddContactsScreen extends ConsumerStatefulWidget {
  const AddContactsScreen({super.key});

  @override
  ConsumerState<AddContactsScreen> createState() => _AddContactsScreenState();
}

class _AddContactsScreenState extends ConsumerState<AddContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce; // Make it nullable

  @override
  void dispose() {
    _debounce?.cancel(); // Safely cancel if it's not null
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final searchContactsAsync = ref.watch(searchContactsStreamProvider((
      _searchController.text.trim(),
      AuthService().getCurrentUser()!.phoneNumber!,
    )));

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.addContacts,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 20.sp,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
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
                            _searchController.text.trim().isEmpty
                                ? AppLocalizations.of(context)!
                                    .searchForContacts
                                : AppLocalizations.of(context)!.noContactsFound,
                            style:
                                textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      //  physics: const NeverScrollableScrollPhysics(),
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        return SearchContactInfoTile(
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
              ),
            ),
          ],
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
