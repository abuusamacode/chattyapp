import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/app_data/service/network/network_status_provider.dart';
import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/buttons/global_plus_button.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/global_widgets/usage_row/custom_usage_row.dart';
import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/app_data/provider/user_visibility_provider.dart';
import 'package:chattik/app_data/provider/firestore_notification_provider.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/conversation_stream_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/filtered_conversations_provider.dart';
import 'package:chattik/screens/dashboard/chats/conversations/provider/local_conversation_provider.dart';
import 'package:chattik/screens/dashboard/home/provider/unread_messages_stream_provider.dart';
import 'package:chattik/screens/dashboard/home/widgets/frequent_interaction_profile_tile.dart';
import 'package:chattik/screens/dashboard/main_screens_handler.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_contacts/service/contacts_service.dart';
import 'package:chattik/screens/drawer/manage_groups/service/group_chat_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/settings/user_visibility_status_screen.dart';
import 'package:chattik/themes/provider/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'provider/home_search_providers.dart';
import 'package:chattik/screens/drawer/manage_contacts/widgets/search_contact_info_tile.dart';
import 'package:chattik/screens/drawer/manage_groups/widgets/group_chat_tile.dart';
import 'package:chattik/screens/dashboard/chats/conversations/widgets/search_result_message_tile.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final void Function()? onTapDrawer;

  const HomeScreen({
    super.key,
    this.onTapDrawer,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool _showSearchOverlay = false;
  final FocusNode _searchFocus = FocusNode();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final user = ref.watch(userProvider);
    // Also watch local conversations as fallback
    final localConversationsAsync = ref.watch(
        localCombinedConversationListProvider(user!.phone.completePhoneNo));
    // Watch network status to decide offline fallback behavior
    final net = ref.watch(NetworkStatusProvider);
    final myId = AuthService().getCurrentUser()!.uid;

    // Use filtered conversations instead of the original provider
    final filteredConversationsAsync =
        ref.watch(filteredConversationsProvider(myId));
    final unseenMessages = ref.watch(unseenMessageCountStreamProvider(myId));
    final searchResultAsync = ref.watch(homeSearchResultProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 15.h),
                        CustomFormField(
                          hintText:
                              AppLocalizations.of(context)!.chatGroupsContacts,
                          showSuffixIcon: true,
                          controller: _searchController,
                          onTap: () {
                            showSearchOverlay();
                          },
                          onChanged: (val) {
                            ref.read(homeSearchQueryProvider.notifier).state =
                                val;
                          },
                          focusNode: _searchFocus,
                          readOnly:
                              true, // Make it read-only to prevent editing outside overlay
                        ),
                        SizedBox(height: 11.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.usage,
                              style: textTheme.bodyMedium
                                  ?.copyWith(fontSize: 14.sp),
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            MainScreensHandler(
                                              initialIndex: 4,
                                            )));
                              },
                              child: Text(
                                AppLocalizations.of(context)!.viewAllUsage,
                                style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 14.sp,
                                    color: colorScheme.primary),
                              ),
                            )
                          ],
                        ),
                        SizedBox(
                          height: 16.h,
                        ),
                        CustomUsageRow(),
                        SizedBox(height: 5.h),
                        Text(
                          AppLocalizations.of(context)!.frequentInteractions,
                          style:
                              textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                        ),
                        SizedBox(height: 10.h),
                        Builder(
                          builder: (context) {
                            AppLogger.instance.d(
                                '[HomeScreen] Android Debug - Frequent Interactions - AsyncValue state: ${filteredConversationsAsync.runtimeType}');
                            return filteredConversationsAsync.when(
                                data: (data) {
                              AppLogger.instance.d(
                                  '[HomeScreen] Android Debug - Frequent Interactions DATA: ${data.length} conversations');
// If Firebase data is available and not empty, use it
                              if (data.isNotEmpty) {
                                // Sort by pinned status first.
                                data.sort((a, b) {
                                  final aPinned = a.isPinned == true ? 1 : 0;
                                  final bPinned = b.isPinned == true ? 1 : 0;
                                  return bPinned.compareTo(aPinned);
                                });
                                // Limit to top 4 frequent interactions
                                final topFrequent = data.take(4).toList();
                                return SizedBox(
                                  height: 110.h,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    shrinkWrap: true,
                                    physics: const ClampingScrollPhysics(),
                                    itemCount: topFrequent.length,
                                    itemBuilder: (context, index) {
                                      final isRegularConversation =
                                          topFrequent[index]
                                              is RegularConversationItem;
                                      final isGroupConversation =
                                          topFrequent[index]
                                              is GroupConversationItem;

                                      // Get specific data based on conversation type
                                      final regularConv = isRegularConversation
                                          ? (topFrequent[index]
                                                  as RegularConversationItem)
                                              .conversation
                                          : null;
                                      final groupConv = isGroupConversation
                                          ? (topFrequent[index]
                                                  as GroupConversationItem)
                                              .groupConversation
                                          : null;

                                      final chatRoomId =
                                          regularConv?.contactId ??
                                              groupConv?.groupId ??
                                              '';

                                      if (chatRoomId.isEmpty ||
                                          (isRegularConversation &&
                                              regularConv == null) ||
                                          (isGroupConversation &&
                                              groupConv == null)) {
                                        return SizedBox.shrink();
                                      }

                                      return FrequentInteractionProfile(
                                        contactId: chatRoomId,
                                        isGroup: isGroupConversation,
                                      );
                                    },
                                  ),
                                );
                              }

                              return _emptyInteraction();
                            }, error: (error, stackTrace) {
                              AppLogger.instance.e(
                                  '[HomeScreen] Android Debug - Frequent Interactions ERROR',
                                  error,
                                  stackTrace);
                              return _emptyInteraction();
                            }, loading: () {
                              AppLogger.instance.d(
                                  '[HomeScreen] Android Debug - Frequent Interactions LOADING - falling back to local');
                              // If offline, try to show local conversations even while Firebase streams are loading
                              if (!net.hasInternet) {
                                return localConversationsAsync.when(
                                    data: (localConversations) {
                                      if (localConversations.isEmpty) {
                                        return _emptyInteraction();
                                      }
                                      // Limit to top 4 local conversations
                                      final topLocal =
                                          localConversations.take(4).toList();
                                      return SizedBox(
                                        height: 110.h,
                                        child: ListView.builder(
                                            scrollDirection: Axis.horizontal,
                                            shrinkWrap: true,
                                            physics:
                                                const ClampingScrollPhysics(),
                                            itemCount: topLocal.length,
                                            itemBuilder: (context, index) {
                                              if (topLocal[index]
                                                          .contactName
                                                          .toString() ==
                                                      "unknown" ||
                                                  topLocal[index]
                                                      .contactName
                                                      .toString()
                                                      .isEmpty ||
                                                  topLocal[index]
                                                      .chatRoomId
                                                      .isEmpty) {
                                                return SizedBox.shrink();
                                              }
                                              return FrequentInteractionProfile(
                                                  contactId:
                                                      topLocal[index].contactId,
                                                  isGroup:
                                                      topLocal[index].isGroup);
                                            }),
                                      );
                                    },
                                    loading: () => _emptyInteraction(),
                                    error: (e, _) => _emptyInteraction());
                              }

                              return _emptyInteraction();
                            });
                          },
                        ),
                        SizedBox(height: 17.h),
                        unseenMessages.when(
                          data: (data) {
                            return _customQuickAccessTile(
                              onTap: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            MainScreensHandler(
                                              initialIndex: 2,
                                            )));
                              },
                              icon: R.images.groupMessage,
                              title: AppLocalizations.of(context)!.chats,
                              showNewTag: data == 0 ? false : true,
                              subTitle: data == 0
                                  ? AppLocalizations.of(context)!.startAChat
                                  : "$data ${AppLocalizations.of(context)!.messages}",
                            );
                          },
                          error: (error, stackTrace) {
                            return _customQuickAccessTile(
                              onTap: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            MainScreensHandler(
                                              initialIndex: 2,
                                            )));
                              },
                              icon: R.images.groupMessage,
                              title: AppLocalizations.of(context)!.chats,
                              showNewTag: false,
                              subTitle:
                                  AppLocalizations.of(context)!.startAChat,
                            );
                          },
                          loading: () {
                            return _customQuickAccessTile(
                              onTap: () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            MainScreensHandler(
                                              initialIndex: 2,
                                            )));
                              },
                              icon: R.images.groupMessage,
                              title: AppLocalizations.of(context)!.chats,
                              showNewTag: false,
                              subTitle:
                                  AppLocalizations.of(context)!.startAChat,
                            );
                          },
                        ),
                        SizedBox(height: 10.h),
                        _customQuickAccessTile(
                          onTap: () {
                            Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => MainScreensHandler(
                                          initialIndex: 2,
                                        )));
                          },
                          icon: R.images.groupchat,
                          title: AppLocalizations.of(context)!.groups,
                          showNewTag: false,
                          subTitle:
                              AppLocalizations.of(context)!.joinOrCreateGroups,
                        ),
                        SizedBox(height: 10.h),
                        _customQuickAccessTile(
                          onTap: () {
                            Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => MainScreensHandler(
                                          initialIndex: 1,
                                        )));
                          },
                          showNewTag: false,
                          icon: R.images.reward,
                          title: AppLocalizations.of(context)!.contests,
                          subTitle: AppLocalizations.of(context)!.viewContests,
                        ),
                        SizedBox(height: 10.h),
                        StreamBuilder<UserPointsBalance>(
                          stream: PointsLedgerService.instance.watchBalance(
                              AuthService().getCurrentUser()!.phoneNumber!),
                          builder: (context, snapshot) {
                            final bal = snapshot.data ??
                                const UserPointsBalance(
                                    earned: 0, purchased: 0);
                            AppLogger.instance.i("Balance: ${bal.total}");
                            final total = bal.total;
                            return _customQuickAccessTile(
                              onTap: () {
                                Navigator.pushNamed(context,
                                    AppRoutes.rearwardsAndWithdrawalsScreen);
                              },
                              showNewTag: false,
                              icon: R.images.points2,
                              title: AppLocalizations.of(context)!.rewards,
                              subTitle:
                                  "${AppLocalizations.of(context)!.yourPoints} $total",
                            );
                          },
                        ),
                        // _customQuickAccessTile(
                        //   onTap: () {
                        //     Navigator.pushNamed(context,
                        //         AppRoutes.rearwardsAndWithdrawalsScreen);
                        //   },
                        //   showNewTag: false,
                        //   icon: R.images.points2,
                        //   title: "Rewards",
                        //   subTitle: "Your Points: ${user.points}",
                        // ),
                        SizedBox(height: 40.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          GlobalPlusButton(),
          if (_showSearchOverlay) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  _closeSearchOverlay();
                },
                child: Container(color: Colors.black.withValues(alpha: 0.4)),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: SlideTransition(
                position: _slideAnimation,
                child: Material(
                  color: Theme.of(context).colorScheme.surface,
                  elevation: 8,
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 10.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: CustomFormField(
                                  hintText: AppLocalizations.of(context)!
                                      .searchContactsGroups,
                                  autofocus: true,
                                  controller: _searchController,
                                  onChanged: (v) => ref
                                      .read(homeSearchQueryProvider.notifier)
                                      .state = v,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.close),
                                onPressed: _closeSearchOverlay,
                              )
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Expanded(
                            child: searchResultAsync.when(
                              data: (result) {
                                if (_searchController.text.isNotEmpty &&
                                    result.isEmpty) {
                                  return Center(
                                      child: Text(AppLocalizations.of(context)!
                                          .noResults));
                                }
                                return ListView(
                                  children: [
                                    if (result.contacts.isNotEmpty) ...[
                                      Text(
                                          AppLocalizations.of(context)!
                                              .contacts,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                      SizedBox(height: 8.h),
                                      ...result.contacts.map((c) =>
                                          SearchContactInfoTile(contact: c)),
                                      SizedBox(height: 16.h),
                                    ],
                                    if (result.groups.isNotEmpty) ...[
                                      Text(AppLocalizations.of(context)!.groups,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                      SizedBox(height: 8.h),
                                      ...result.groups
                                          .map((g) => GroupChatTile(group: g)),
                                      SizedBox(height: 16.h),
                                    ],
                                    if (result
                                        .individualMessages.isNotEmpty) ...[
                                      Text(
                                          AppLocalizations.of(context)!
                                              .messages,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                      SizedBox(height: 8.h),
                                      ...result.individualMessages.map((m) {
                                        final currentUserId = AuthService()
                                            .getCurrentUser()
                                            ?.phoneNumber;
                                        final isCurrentUserSender =
                                            m.senderId == currentUserId;
                                        final otherUserId = isCurrentUserSender
                                            ? m.receiverId
                                            : m.senderId;

                                        return FutureBuilder<ContactUserModel>(
                                          future: _getContactForMessage(
                                              otherUserId),
                                          builder: (context, snapshot) {
                                            final contact = snapshot.data ??
                                                _createFallbackContact(
                                                    otherUserId);
                                            return SearchResultIndividualMessageTile(
                                              message: m,
                                              contact: contact,
                                            );
                                          },
                                        );
                                      }),
                                      SizedBox(height: 16.h),
                                    ],
                                    if (result.groupMessages.isNotEmpty) ...[
                                      Text(
                                          AppLocalizations.of(context)!
                                              .groupMessages,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                      SizedBox(height: 8.h),
                                      ...result.groupMessages.map((gm) =>
                                          FutureBuilder<GroupChatModel?>(
                                            future: GroupChatService()
                                                .getGroupById(gm.groupId),
                                            builder: (context, snapshot) {
                                              final group = snapshot.data ??
                                                  _createFallbackGroupModel(
                                                      gm.groupId, gm.timestamp);
                                              return SearchResultGroupMessageTile(
                                                message: gm,
                                                groupModel: group,
                                              );
                                            },
                                          )),
                                    ],
                                    SizedBox(height: 40.h)
                                  ],
                                );
                              },
                              loading: () =>
                                  Center(child: CircularProgressIndicator()),
                              error: (e, _) => Center(
                                  child: Text(AppLocalizations.of(context)!
                                      .searchError)),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          ]
        ],
      ),
    );
  }

  void showSearchOverlay() {
    setState(() => _showSearchOverlay = true);
    _animationController.forward();
  }

  void _closeSearchOverlay() {
    _animationController.reverse().then((_) {
      setState(() => _showSearchOverlay = false);
    });
    _searchController.clear();
    ref.read(homeSearchQueryProvider.notifier).state = '';
    FocusScope.of(context).unfocus();
  }

  Future<ContactUserModel> _getContactForMessage(String senderId) async {
    try {
      final contactName =
          await ContactsService().getContactNameByPhone(senderId);
      return contactName != null
          ? _createContactFromName(senderId, contactName)
          : _createFallbackContact(senderId);
    } catch (e) {
      return _createFallbackContact(senderId);
    }
  }

  ContactUserModel _createContactFromName(String phoneNumber, String name) {
    return ContactUserModel(
      username: phoneNumber,
      email: EmailModel(
          email: '',
          privacy: PrivacyLevel.private,
          isVerified: false,
          canFind: false),
      phone: PhoneNoModel(number: phoneNumber, dialCode: '', canFind: false),
      name: NameModel(name: name, privacy: PrivacyLevel.public),
      address: null,
      bio: null,
      dob: null,
      profileImage: null,
      gender: null,
      points: 0,
    );
  }

  ContactUserModel _createFallbackContact(String phoneNumber) {
    return ContactUserModel(
      username: phoneNumber,
      email: EmailModel(
          email: '',
          privacy: PrivacyLevel.private,
          isVerified: false,
          canFind: false),
      phone: PhoneNoModel(number: phoneNumber, dialCode: '', canFind: false),
      name: NameModel(name: phoneNumber, privacy: PrivacyLevel.public),
      address: null,
      bio: null,
      dob: null,
      profileImage: null,
      gender: null,
      points: 0,
    );
  }

  GroupChatModel _createFallbackGroupModel(String groupId, DateTime timestamp) {
    return GroupChatModel(
      groupId: groupId,
      groupName: groupId,
      members: [],
      groupImage: null,
      groupAdmins: [],
      createdAt: Timestamp.fromDate(timestamp),
      groupCover: null,
      groupDescription: null,
      permissions: GroupPermissionsSettings(
          allowMessages: '',
          allowAudioCalls: '',
          allowVideoCalls: '',
          fileSharing: '',
          allowLinks: '',
          deleteSeenMessages: '',
          deleteUnSendMessages: '',
          messageDisappearing: '',
          clearMessageOnScreenOff: false,
          sendGroupInvitation: ''),
      sharedSettings: GroupSharedSettings(
          screenShots: false,
          messageCopy: false,
          messageForwarding: false,
          messageSharing: false,
          messageExport: false,
          messageDeliveryStatus: false,
          saveMediaToGallery: false,
          clearMessageOffscreen: false),
      customSettings: CustomGroupSettings(
          wallpaper: '',
          fontSize: 14,
          muteVoiceCalls: false,
          muteVideoCalls: false,
          muteMessages: false),
      notification: '',
      groupCreator: null,
    );
  }

  Widget _emptyInteraction() {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 15.w,
        vertical: 12.h,
      ),
      height: 110.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        children: [
          ImageIcon(
            AssetImage(R.images.frequentInteractionIcon),
            color: colorScheme.secondaryFixed,
            size: 50.sp,
          ),
          Text(
            "${AppLocalizations.of(context)!.startChattingFrequentInteractions}\n${AppLocalizations.of(context)!.willBeShownHere}",
            textAlign: TextAlign.center,
            style: textTheme.bodySmall
                ?.copyWith(fontSize: 12.sp, color: colorScheme.secondaryFixed),
          )
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final themeNotifier = ref.read(themeProvider.notifier);
    final user = ref.watch(userProvider);
    final visibilityStream = ref.watch(userVisibilityStreamProvider);
    AppColorScheme currentScheme = themeNotifier.currentColorScheme;

    return Container(
      padding:
          EdgeInsets.only(top: 65.h, left: 20.w, right: 25.w, bottom: 20.h),
      decoration: BoxDecoration(
        color: currentScheme == AppColorScheme.default_
            ? null
            : colorScheme.primary,
        gradient: currentScheme != AppColorScheme.default_
            ? null
            : LinearGradient(
                stops: [0.1, 1],
                begin: Alignment.topCenter, // Dark Blue starts here
                end: Alignment.bottomCenter, // Derived from the given degrees
                colors: [
                  colorScheme.secondary,
                  colorScheme.primary,
                ],
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomProfileAvatar(
                        size: 70,
                        image: user?.profileImage?.image,
                        privacy: user?.profileImage?.privacy,
                        forceShow: true,
                        name: user?.name.name,
                        username: user?.username,
                        namePrivacy: user?.name.privacy),
                    Positioned(
                      right: -12.w,
                      top: -12.h,
                      child: visibilityStream.when(
                        data: (visibilityModel) => GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    UserVisibilityStatusScreen(),
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: colorScheme.onSurface,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color:
                                    visibilityModel.currentStatus.statusColor,
                                width: 2.w,
                              ),
                            ),
                            child: Container(
                              width: 8.w,
                              height: 8.h,
                              decoration: BoxDecoration(
                                color:
                                    visibilityModel.currentStatus.statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        loading: () => Container(
                          width: 15.h,
                          height: 15.h,
                          decoration: BoxDecoration(
                            color: colorScheme.onSurface,
                            border: Border.all(
                              color: Color(0xff0ED290),
                              width: 4,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                        error: (error, stack) => Container(
                          width: 15.h,
                          height: 15.h,
                          decoration: BoxDecoration(
                            color: colorScheme.onSurface,
                            border: Border.all(
                              color: Color(0xff0ED290),
                              width: 4,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                        bottom: 0,
                        left: 0,
                        child: GestureDetector(
                          onTap: widget.onTapDrawer,
                          child: Padding(
                            padding: EdgeInsets.all(5.h),
                            child: Container(
                              width: 24.h,
                              height: 24.h,
                              padding: EdgeInsets.all(5.h),
                              decoration: BoxDecoration(
                                color: colorScheme.onSurface,
                                shape: BoxShape.circle,
                              ),
                              child: ImageIcon(
                                AssetImage(R.images.drawerIcon),
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        )),
                  ],
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.hey,
                        style: textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontSize: 16.sp,
                            height: 1),
                      ),
                      Text(user!.name.name.split(" ").first,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurface,
                            height: 1,
                            fontSize: 22.sp,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.pushNamed(
                    context, AppRoutes.rearwardsAndWithdrawalsScreen),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface,
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        R.images.points,
                        height: 14.h,
                        width: 14.w,
                      ),
                      SizedBox(width: 5.w),
                      StreamBuilder<UserPointsBalance>(
                          stream: PointsLedgerService.instance.watchBalance(
                              AuthService().getCurrentUser()!.phoneNumber!),
                          builder: (context, snapshot) {
                            final bal = snapshot.data ??
                                const UserPointsBalance(
                                    earned: 0, purchased: 0);
                            final total = bal.total;
                            return Text(
                              '${AppLocalizations.of(context)!.points} $total',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.shadow,
                              ),
                            );
                          }),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Consumer(
                builder: (context, ref, child) {
                  final unreadCount =
                      ref.watch(firestoreNotificationBadgeCountProvider);

                  return InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                          context, AppRoutes.notificationScreen);
                    },
                    child: Badge(
                      backgroundColor: colorScheme.secondary,
                      label: unreadCount.when(
                        data: (notCount) => notCount > 0
                            ? Text(
                                notCount > 99 ? '99+' : notCount.toString(),
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.sp,
                                  color: colorScheme.onSurface,
                                ),
                              )
                            : null,
                        loading: () => null,
                        error: (_, __) => null,
                      ),
                      child: ImageIcon(
                        AssetImage(R.images.bell),
                        color: colorScheme.onSurface,
                        size: 24.sp,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _customQuickAccessTile(
      {required String title,
      required String subTitle,
      required String icon,
      Function()? onTap,
      bool showNewTag = true}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border.all(color: colorScheme.outline, width: 1),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset(
                  icon,
                  height: 30.h,
                  width: 30.w,
                  color: colorScheme.primary,
                  colorBlendMode: BlendMode.srcIn,
                ),
                SizedBox(width: 15.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 18.sp),
                    ),
                    Text(
                      subTitle,
                      style: textTheme.bodySmall?.copyWith(fontSize: 14.sp),
                    ),
                  ],
                )
              ],
            ),
            Row(
              children: [
                if (showNewTag) ...[
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: colorScheme.secondary,
                      borderRadius: BorderRadius.circular(10.5.r),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.newL,
                      style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp, color: colorScheme.onSurface),
                    ),
                  ),
                  SizedBox(width: 15.w),
                ],
              ],
            )
          ],
        ),
      ),
    );
  }
}
