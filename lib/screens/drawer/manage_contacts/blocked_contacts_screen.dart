import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/buttons/small_filled_button.dart';
import 'package:chattik/global_widgets/empty_flow/empty_icon_text.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/provider/blocked_contacts_stream_provider.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../app_data/resources/resource.dart';

class BlockedContactsScreen extends ConsumerWidget {
  const BlockedContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentUserPhone = AuthService().getCurrentUser()?.phoneNumber;

    final blockedContacts = ref.watch(
      blockedContactsStreamProvider(currentUserPhone!),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const CustomBackButton(),
        actions: [
          IconButton(
            icon: Icon(
              Icons.search,
              color: colorScheme.tertiary,
            ),
            onPressed: () {
              // Search logic here
            },
          ),
        ],
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.blockedContacts,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: blockedContacts.when(
          data: (data) {
            if (data.isEmpty) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  EmptyIconText(
                      icon: R.images.emptyBlockedIcon,
                      text: AppLocalizations.of(context)!
                          .youDonTHaveAnyBlockedContacts),
                ],
              );
            }

            return ListView.builder(
              itemCount: data.length,
              padding: EdgeInsets.only(top: 20.h, bottom: 40.h),
              itemBuilder: (context, index) {
                final user = data[index];
                return _blockContactTile(
                  context: context,
                  name: user.name.privacy != PrivacyLevel.private
                      ? user.name.name
                      : "@${user.username}",
                  username: user.username,
                  onUnblock: () {
                    ContactsService().unblockContact(
                        contactId: user.phone.completePhoneNo,
                        onSuccess: () {
                          CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .unblockedSuccessfully,
                              isError: false);
                        }); // Placeholder for future unblock logic
                  },
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
              child: Text(
                  AppLocalizations.of(context)!.errorLoadingBlockedContacts)),
        ),
      ),
    );
  }

  Widget _blockContactTile({
    required BuildContext context,
    required String name,
    required String username,
    required VoidCallback onUnblock,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
      decoration: R.decorations.getContainerBoxDecoration(
        buildContext: context,
        color: colorScheme.surface,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
              ),
              Text(
                "@$username",
                style: textTheme.bodyLarge?.copyWith(fontSize: 12.sp),
              ),
            ],
          ),
          SmallFilledButton(
            text: AppLocalizations.of(context)!.unblock,
            fontSize: 14,
            verticalPadding: 7,
            horizontalPadding: 7,
            onTap: onUnblock,
          )
        ],
      ),
    );
  }
}
