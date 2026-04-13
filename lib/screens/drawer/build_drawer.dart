import 'package:chattik/app_data/model/user_visibility_status.dart';
import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:chattik/app_data/service/user_visibility_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/app_data/service/auth/logout_manager.dart';
import 'package:chattik/screens/dashboard/chats/chat/starred_messages/starred_messages_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../app_data/resources/resource.dart';

class BuildDrawer extends ConsumerWidget {
  const BuildDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserVisibilityService visibilityService = UserVisibilityService();

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(userProvider);
    return Drawer(
      width: 360.w,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                Column(
                  children: [
                    SizedBox(height: 20),
                    // CustomFormField(
                    //   hintText: "Search",
                    //   showSuffixIcon: true,
                    // ),
                    // SizedBox(height: 16),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.myProfileScreen);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 18.h, horizontal: 12.h),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                        child: Row(
                          children: [
                            CustomProfileAvatar(
                                size: 60,
                                image: user?.profileImage?.image,
                                privacy: user?.profileImage?.privacy,
                                forceShow: true,
                                name: user?.name.name,
                                username: user?.username,
                                namePrivacy: user?.name.privacy),
                            SizedBox(width: 15.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user!.name.name,
                                      style: textTheme.bodyLarge?.copyWith(
                                        fontSize: 18.sp,
                                      )),
                                  Row(
                                    children: [
                                      Image.asset(
                                        R.images.points,
                                        height: 17.h,
                                        width: 17.w,
                                      ),
                                      SizedBox(width: 4.w),
                                      StreamBuilder<UserPointsBalance>(
                                          stream: PointsLedgerService.instance
                                              .watchBalance(AuthService()
                                                  .getCurrentUser()!
                                                  .phoneNumber!),
                                          builder: (context, snapshot) {
                                            final bal = snapshot.data ??
                                                const UserPointsBalance(
                                                    earned: 0, purchased: 0);
                                            final total = bal.total;
                                            AppLogger.instance
                                                .i("Balance: ${bal.total}");
                                            return Text(
                                                '${AppLocalizations.of(context)!.points}: '
                                                '$total',
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                        fontSize: 16.sp,
                                                        color: colorScheme
                                                            .tertiaryFixed));
                                          }),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios,
                                color: colorScheme.primary),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // _buildDrawerItem(
                //   colorScheme: colorScheme,
                //   textTheme: textTheme,
                //   icon: R.images.myProfile,
                //   title: 'My Profile',
                //   onTap: () {
                //     Navigator.pushNamed(context, AppRoutes.myProfileScreen);
                //   },
                // ),
                _buildDrawerItem(
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                    icon: R.images.subscriptionManagement,
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.subscriptionPlanScreen),
                    title:
                        AppLocalizations.of(context)!.subscriptionManagement),
                _buildDrawerItem(
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                  icon: R.images.manageGroups,
                  title: AppLocalizations.of(context)!.manageGroups,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.manageGroupScreen);
                  },
                ),
                // Custom starred messages item with Flutter icon
                ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const StarredMessagesScreen(),
                      ),
                    );
                  },
                  leading: Icon(
                    Icons.star,
                    color: colorScheme.tertiary,
                    size: 25.sp,
                  ),
                  title: Text(
                    AppLocalizations.of(context)!.starredMessages,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 18.sp,
                    ),
                  ),
                ),
                ExpansionTile(
                    shape: Border.all(color: Colors.transparent),
                    iconColor: colorScheme.tertiary,
                    collapsedIconColor: colorScheme.tertiary,
                    title: Align(
                      alignment: Alignment.topLeft,
                      child: Row(
                        children: [
                          ImageIcon(
                            AssetImage(
                              R.images.manageContacts,
                            ),
                            color: colorScheme.tertiary,
                            size: 25.sp,
                          ),
                          SizedBox(width: 20.w),
                          Text(
                            AppLocalizations.of(context)!.manageContacts,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 18.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, AppRoutes.addContactsScreen);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: 50.w,
                                  ),
                                  child: Text(
                                    AppLocalizations.of(context)!.addContact,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                )),
                            GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, AppRoutes.manageContactsScreen);
                                },
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(left: 50.w, top: 6.h),
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .activeContacts,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                )),
                            GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, AppRoutes.blockedContactsScreen);
                                },
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(left: 50.w, top: 6.h),
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .blockedContacts,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                )),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(context,
                                    AppRoutes.customContactListsScreen);
                              },
                              child: Padding(
                                padding: EdgeInsets.only(left: 50.w, top: 6.h),
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .customContactLists,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ]),
                ExpansionTile(
                    shape: Border.all(color: Colors.transparent),
                    iconColor: colorScheme.tertiary,
                    collapsedIconColor: colorScheme.tertiary,
                    title: Align(
                      alignment: Alignment.topLeft,
                      child: Row(
                        children: [
                          ImageIcon(
                            AssetImage(
                              R.images.helpSupport,
                            ),
                            color: colorScheme.tertiary,
                            size: 25.sp,
                          ),
                          SizedBox(width: 20.w),
                          Text(
                            AppLocalizations.of(context)!.helpSupport,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 18.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, AppRoutes.supportRequestScreen);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: 50.w,
                                  ),
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .supportRequest,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                )),
                            GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(context,
                                      AppRoutes.bugFeatureRequestScreen);
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: 50.w,
                                  ),
                                  child: Text(
                                    'Report Bug / Request Feature',
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                )),
                            GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, AppRoutes.tutorialsScreen);
                                },
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(left: 50.w, top: 6.h),
                                  child: Text(
                                    AppLocalizations.of(context)!.tutorials,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                )),
                            GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, AppRoutes.faqsScreen);
                                },
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(left: 50.w, top: 6.h),
                                  child: Text(
                                    AppLocalizations.of(context)!.faqs,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ),
                    ]),
                _buildDrawerItem(
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.themeChangeScreen);
                    },
                    icon: R.images.themeIcon,
                    title: AppLocalizations.of(context)!.themes),
                _buildDrawerItem(
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                    onTap: () {
                      Navigator.pushNamed(
                          context, AppRoutes.rearwardsAndWithdrawalsScreen);
                    },
                    icon: R.images.withdrawalMethods,
                    title: AppLocalizations.of(context)!.withdrawalMethods),
                // Referral Program item with Flutter icon
                // ListTile(
                //   onTap: () {
                //     Navigator.pushNamed(context, AppRoutes.referralDashboard);
                //   },
                //   leading: Icon(
                //     Icons.card_giftcard,
                //     color: colorScheme.tertiary,
                //     size: 25.sp,
                //   ),
                //   title: Text(
                //     'Referral Program',
                //     style: textTheme.bodyMedium?.copyWith(
                //       fontSize: 18.sp,
                //     ),
                //   ),
                // ),
                _buildDrawerItem(
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                    onTap: () {
                      Navigator.pushNamed(
                          context, AppRoutes.paymentMethodsScreen);
                    },
                    icon: R.images.paymentMethods,
                    title: AppLocalizations.of(context)!.paymentMethods),
                ExpansionTile(
                  shape: Border.all(color: Colors.transparent),
                  iconColor: colorScheme.tertiary,
                  collapsedIconColor: colorScheme.tertiary,
                  title: Align(
                    alignment: Alignment.topLeft,
                    child: Row(
                      children: [
                        ImageIcon(
                          AssetImage(
                            R.images.setting,
                          ),
                          color: colorScheme.tertiary,
                          size: 25.sp,
                        ),
                        SizedBox(width: 20.w),
                        Text(
                          AppLocalizations.of(context)!.settings,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 18.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                                context, AppRoutes.contactLookupSettingsScreen);
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 50.w),
                            child: Text(
                              AppLocalizations.of(context)!
                                  .contactLookupSettings,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                                context, AppRoutes.manageChatScreen);
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 50.w, top: 6.h),
                            child: Text(
                              AppLocalizations.of(context)!.chats,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        ),
                        ExpansionTile(
                          dense: true,
                          childrenPadding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          iconColor: colorScheme.tertiary,
                          collapsedIconColor: colorScheme.tertiary,
                          shape: Border.all(color: Colors.transparent),
                          expandedAlignment: Alignment.centerLeft,
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          title: Padding(
                            padding: EdgeInsets.only(
                              left: 30.w,
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.security,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                    context, AppRoutes.mfaSettingsScreen);
                              },
                              child: Padding(
                                padding: EdgeInsets.only(left: 50.w, top: 6.h),
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .multiFactorAuthentication,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                    context, AppRoutes.changePasswordScreen);
                              },
                              child: Padding(
                                padding: EdgeInsets.only(left: 50.w, top: 6.h),
                                child: Text(
                                  AppLocalizations.of(context)!.changePassword,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                    context, AppRoutes.logoutAllSessionsScreen);
                              },
                              child: Padding(
                                padding: EdgeInsets.only(left: 50.w, top: 6.h),
                                child: Text(
                                  AppLocalizations.of(context)!
                                      .logoutAllSessions,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                                context, AppRoutes.languageSelectionScreen);
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 50.w, top: 6.h),
                            child: Text(
                              AppLocalizations.of(context)!.language,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                                context, AppRoutes.storageSettingsScreen);
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 50.w, top: 6.h),
                            child: Text(
                              AppLocalizations.of(context)!.storage,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        ),
                        // ExpansionTile(
                        //   dense: true,
                        //   childrenPadding: EdgeInsets.zero,
                        //   visualDensity: VisualDensity.compact,
                        //   iconColor: colorScheme.tertiary,
                        //   collapsedIconColor: colorScheme.tertiary,
                        //   shape: Border.all(color: Colors.transparent),
                        //   title: Padding(
                        //     padding: EdgeInsets.only(
                        //       left: 30.w,
                        //     ),
                        //     child: Text(
                        //       "Privacy",
                        //       style: textTheme.bodySmall?.copyWith(
                        //         fontSize: 16.sp,
                        //       ),
                        //     ),
                        //   ),
                        //   children: [
                        //     GestureDetector(
                        //       onTap: () {
                        //         Navigator.pushNamed(
                        //             context, AppRoutes.systemVisibilityScreen);
                        //       },
                        //       child: Text(
                        //         "System Active Visibility",
                        //         style: textTheme.bodySmall?.copyWith(
                        //           fontSize: 14.sp,
                        //         ),
                        //       ),
                        //     ),
                        //   ],
                        // ),
                      ],
                    )
                  ],
                ),
                SizedBox(height: 30.h),
                Container(
                  padding: EdgeInsets.only(
                      left: 16.w, right: 8.w, top: 10.h, bottom: 10.h),
                  decoration: BoxDecoration(
                      color: colorScheme.secondary.withValues(alpha: 0.15),
                      border: Border.all(
                          width: 1, color: colorScheme.secondaryFixed),
                      borderRadius: BorderRadius.circular(15.r)),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.referralDashboard);
                    },
                    child: Row(
                      children: [
                        ImageIcon(
                          AssetImage(
                            R.images.send,
                          ),
                          color: colorScheme.primary,
                          size: 25.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          AppLocalizations.of(context)!.inviteEarnPoints,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 18.sp,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                InkWell(
                  onTap: () async {
                    try {
                      LoadingIndicatorDialog(context).show();
                      // Update last seen timestamp
                      await visibilityService.updateLastSeen();

                      // Get current visibility settings
                      final currentSettings =
                          await visibilityService.getUserVisibilitySettings();

                      // Only change status for system-generated, online, or away users
                      if (currentSettings.currentStatus ==
                              VisibilityStatus.systemGenerated ||
                          currentSettings.currentStatus ==
                              VisibilityStatus.online ||
                          currentSettings.currentStatus ==
                              VisibilityStatus.away) {
                        await _updateRealtimeStatus(VisibilityStatus.offline);
                      }
                      // For other statuses (do not disturb, invisible), maintain them
                    } catch (e) {
                      print('Error handling app terminated: $e');
                    }

                    // Use centralized logout manager with delayed invalidation.
                    // The callback ensures providers are invalidated AFTER navigation
                    // completes, preventing null errors while dashboard is on stack.
                    if (context.mounted) {
                      // Dismiss loading dialog immediately for better UX
                      Navigator.pop(context);
                    }

                    // Perform logout with navigation callback
                    await LogoutManager.instance.completeLogout(
                      ref: ref,
                      onNavigateCallback: () {
                        // This runs after the frame, during navigation transition
                        // Dashboard will be off the stack by now
                      },
                    );

                    if (context.mounted) {
                      AppLogger.instance.i("Logout successful");
                      Navigator.pushNamedAndRemoveUntil(
                          context, AppRoutes.authGate, (route) => false);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: colorScheme.error),
                        SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context)!.logout,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 18.sp,
                            color: colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _updateRealtimeStatus(VisibilityStatus status) async {
    try {
      final UserVisibilityService visibilityService = UserVisibilityService();

      final currentSettings =
          await visibilityService.getUserVisibilitySettings();

      // Create a temporary settings object with the new status for real-time update
      final tempSettings = currentSettings.copyWith(
        currentStatus: status,
        lastUpdated: DateTime.now(),
      );

      // Update only the real-time database, not the user's stored preferences
      await visibilityService.updateRealtimeStatus(tempSettings);
    } catch (e) {
      print('Error updating real-time status');
    }
  }

  Widget _buildDrawerItem(
      {required ColorScheme colorScheme,
      required TextTheme textTheme,
      required String icon,
      required String title,
      Function()? onTap}) {
    return ListTile(
      onTap: onTap,
      leading: ImageIcon(
        AssetImage(
          icon,
        ),
        color: colorScheme.tertiary,
        size: 25.sp,
      ),
      title: Text(
        title,
        style: textTheme.bodyMedium?.copyWith(
          fontSize: 18.sp,
        ),
      ),
    );
  }
}
