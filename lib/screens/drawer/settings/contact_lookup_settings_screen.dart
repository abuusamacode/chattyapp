import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/settings/provider/contact_lookup_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../global_widgets/form_field/custom_form_field.dart';
import '../../../global_widgets/switch/custom_switch.dart';
import '../../../app_data/resources/resource.dart';

class ContactLookupSettingsScreen extends ConsumerStatefulWidget {
  const ContactLookupSettingsScreen({super.key});

  @override
  ConsumerState<ContactLookupSettingsScreen> createState() =>
      _ContactLookupSettingsScreenState();
}

class _ContactLookupSettingsScreenState
    extends ConsumerState<ContactLookupSettingsScreen> {
  // final bool _isUsernameSelected = false;
  bool _expandAllowContactRequest = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Watch email, phone canFind streams and contact request permission
    final emailCanFindAsync = ref.watch(emailCanFindStreamProvider);
    final phoneCanFindAsync = ref.watch(phoneCanFindStreamProvider);
    final contactRequestPermissionAsync =
        ref.watch(contactRequestPermissionStreamProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(AppLocalizations.of(context)!.contactLookupSettings,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            )),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            SizedBox(
              height: 40.h,
            ),
            Text(AppLocalizations.of(context)!.peopleCanFindYouWith,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                )),
            SizedBox(
              height: 10.h,
            ),
            Container(
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
              decoration: R.decorations.getContainerBoxDecoration(
                buildContext: context,
                color: colorScheme.surface,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppLocalizations.of(context)!.withEmail,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                          )),
                      emailCanFindAsync.when(
                        data: (isEmailSelected) => CustomSwitch(
                          value: isEmailSelected,
                          onTap: () async {
                            LoadingIndicatorDialog(context).show();
                            try {
                              await ref
                                  .read(contactLookupServiceProvider)
                                  .updateEmailCanFind(
                                      canFind: !isEmailSelected);
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .emailLookupSettingUpdated,
                                isError: false,
                              );
                            } catch (e) {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .failedToUpdateEmailLookupSetting,
                              );
                            }
                          },
                        ),
                        loading: () => const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        error: (_, __) => CustomSwitch(
                          value: true,
                          onTap: () {
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .failedToLoadEmailSetting,
                            );
                          },
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 24.h,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppLocalizations.of(context)!.withPhone,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                          )),
                      phoneCanFindAsync.when(
                        data: (isPhoneSelected) => CustomSwitch(
                          value: isPhoneSelected,
                          onTap: () async {
                            LoadingIndicatorDialog(context).show();
                            try {
                              await ref
                                  .read(contactLookupServiceProvider)
                                  .updatePhoneCanFind(
                                      canFind: !isPhoneSelected);
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .phoneLookupSettingUpdated,
                                isError: false,
                              );
                            } catch (e) {
                              LoadingIndicatorDialog(context).hide();
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .failedToUpdatePhoneLookupSetting,
                              );
                            }
                          },
                        ),
                        loading: () => const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        error: (_, __) => CustomSwitch(
                          value: true,
                          onTap: () {
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .failedToLoadPhoneSetting,
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Text(AppLocalizations.of(context)!.allowContactRequestsFrom,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                )),
            SizedBox(
              height: 8.h,
            ),
            contactRequestPermissionAsync.when(
              data: (permission) => CustomFormField(
                hintText: permission == ContactRequestPermission.all
                    ? AppLocalizations.of(context)!.allUsers
                    : AppLocalizations.of(context)!.friendsOfFriends,
                showSuffixIcon: true,
                readOnly: true,
                fillColor: colorScheme.surface,
                onTap: () {
                  setState(() {
                    _expandAllowContactRequest = !_expandAllowContactRequest;
                  });
                },
                suffixIcon: Icon(
                  Icons.expand_more,
                  color: colorScheme.tertiary,
                ),
              ),
              loading: () => CustomFormField(
                hintText: AppLocalizations.of(context)!.loading,
                showSuffixIcon: true,
                readOnly: true,
                fillColor: colorScheme.surface,
                suffixIcon: const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              error: (_, __) => CustomFormField(
                hintText: AppLocalizations.of(context)!.allUsers,
                showSuffixIcon: true,
                readOnly: true,
                fillColor: colorScheme.surface,
                suffixIcon: Icon(
                  Icons.expand_more,
                  color: colorScheme.tertiary,
                ),
              ),
            ),
            if (_expandAllowContactRequest) ...[
              SizedBox(
                height: 8.h,
              ),
              Container(
                padding: EdgeInsets.all(17.h),
                decoration: R.decorations.getContainerBoxDecoration(
                  buildContext: context,
                  color: colorScheme.surface,
                ),
                child: contactRequestPermissionAsync.when(
                  data: (currentPermission) => Column(
                    children: [
                      _allowContactBuilder(
                          text: AppLocalizations.of(context)!.allUsers,
                          selected:
                              currentPermission == ContactRequestPermission.all,
                          onTap: () async {
                            if (currentPermission !=
                                ContactRequestPermission.all) {
                              LoadingIndicatorDialog(context).show();
                              try {
                                await ref
                                    .read(contactLookupServiceProvider)
                                    .updateContactRequestPermission(
                                        permission:
                                            ContactRequestPermission.all);
                                LoadingIndicatorDialog(context).hide();
                                CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .contactRequestSettingUpdated,
                                  isError: false,
                                );
                              } catch (e) {
                                LoadingIndicatorDialog(context).hide();
                                CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .failedToUpdateSetting,
                                );
                              }
                            }
                            setState(() {
                              _expandAllowContactRequest = false;
                            });
                          }),
                      SizedBox(
                        height: 20.h,
                      ),
                      _allowContactBuilder(
                          text: AppLocalizations.of(context)!.friendsOfFriends,
                          selected: currentPermission ==
                              ContactRequestPermission.friendsOfFriends,
                          onTap: () async {
                            if (currentPermission !=
                                ContactRequestPermission.friendsOfFriends) {
                              LoadingIndicatorDialog(context).show();
                              try {
                                await ref
                                    .read(contactLookupServiceProvider)
                                    .updateContactRequestPermission(
                                        permission: ContactRequestPermission
                                            .friendsOfFriends);
                                LoadingIndicatorDialog(context).hide();
                                CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .contactRequestSettingUpdated,
                                  isError: false,
                                );
                              } catch (e) {
                                LoadingIndicatorDialog(context).hide();
                                CustomSnackBar(context).show(
                                  message: AppLocalizations.of(context)!
                                      .failedToUpdateSetting,
                                );
                              }
                            }
                            setState(() {
                              _expandAllowContactRequest = false;
                            });
                          }),
                    ],
                  ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (_, __) => Column(
                    children: [
                      _allowContactBuilder(
                          text: AppLocalizations.of(context)!.allUsers,
                          selected: true,
                          onTap: () {
                            setState(() {
                              _expandAllowContactRequest = false;
                            });
                          }),
                      SizedBox(
                        height: 20.h,
                      ),
                      _allowContactBuilder(
                          text: AppLocalizations.of(context)!.friendsOfFriends,
                          selected: false,
                          onTap: () {
                            setState(() {
                              _expandAllowContactRequest = false;
                            });
                          }),
                    ],
                  ),
                ),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _allowContactBuilder(
      {required String text, bool selected = false, Function()? onTap}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 14.sp,
                color: selected ? colorScheme.primary : colorScheme.tertiary,
              )),
          if (selected) ...[
            Icon(
              Icons.check,
              color: colorScheme.primary,
              size: 20.sp,
            )
          ]
        ],
      ),
    );
  }
}
