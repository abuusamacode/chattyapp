import 'package:chattik/app_data/local/mappers/user_profile_mapper.dart';
import 'package:chattik/app_data/model/user_visibility_status.dart';
import 'package:chattik/app_data/provider/user_visibility_provider.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/screens/drawer/manage_groups/local_database/model/local_group_chat_room_model.dart';
import 'package:chattik/screens/drawer/manage_groups/model/group_chat_model.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_chat_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app_data/resources/resource.dart';
import '../../chats/chat/chat_screen.dart';
import '../../../auth/service/auth_service.dart';
import '../../../drawer/manage_groups/service/group_chat_service.dart';
import '../../../drawer/manage_groups/local_database/service/local_group_chat_service.dart';
import '../../../../global_widgets/snack_bar/custom_snack_bar.dart';

class FrequentInteractionProfile extends StatefulWidget {
  final String? contactId;
  final bool isGroup;
  const FrequentInteractionProfile(
      {super.key, this.contactId, required this.isGroup});

  @override
  State<FrequentInteractionProfile> createState() =>
      _FrequentInteractionProfileState();
}

class _FrequentInteractionProfileState
    extends State<FrequentInteractionProfile> {
  ContactUserModel? _contactUser;
  GroupChatModel? _groupChat;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    _loadContact();
  }

  void _loadContact() async {
    if (!widget.isGroup && widget.contactId != null) {
      _contactUser = await getLocalContactModel(widget.contactId!);
    } else {
      _groupChat = await getLocalGroupModel(widget.contactId!);

      // CRITICAL FIX: If group image is missing, fetch from Firebase to get complete data
      if (_groupChat != null &&
          (_groupChat!.groupImage == null ||
              _groupChat!.groupName.isEmpty ||
              _groupChat!.members.isEmpty)) {
        try {
          final completeGroup =
              await GroupChatService().getGroupById(widget.contactId!);
          if (completeGroup != null) {
            _groupChat = completeGroup;
            // CRITICAL FIX: Cache the fetched complete data to local database
            await LocalGroupChatService.storeGroupChatRoomLocally(
              groupChatModel: completeGroup,
            );
          }
        } catch (e) {
          print('Error fetching complete group data: $e');
          // Continue with local data if Firebase fetch fails
        }
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : _contactUser == null && _groupChat == null
            ? const SizedBox.shrink()
            : InkWell(
                onTap: () async {
                  if (widget.isGroup) {
                    // Navigate to group chat - ensure complete data
                    GroupChatModel? groupModel = _groupChat;

                    // CRITICAL FIX: Check if group data is null, incomplete, or missing members
                    // Fetch from Firebase if group name is empty OR members list is empty/incomplete
                    if (groupModel == null ||
                        groupModel.groupName.isEmpty ||
                        groupModel.members.isEmpty) {
                      try {
                        groupModel = await GroupChatService()
                            .getGroupById(widget.contactId!);

                        // Verify we got complete data with members
                        if (groupModel == null || groupModel.members.isEmpty) {
                          CustomSnackBar(context).show(
                            message: AppLocalizations.of(context)!
                                .groupChatNotFoundLocally,
                            isError: true,
                          );
                          return;
                        }

                        // CRITICAL FIX: Cache the fetched complete data to local database
                        await LocalGroupChatService.storeGroupChatRoomLocally(
                          groupChatModel: groupModel,
                        );
                      } catch (e) {
                        print('Error fetching group from Firebase: $e');
                        CustomSnackBar(context).show(
                          message: AppLocalizations.of(context)!
                              .groupChatNotFoundLocally,
                          isError: true,
                        );
                        return;
                      }
                    }

                    if (groupModel.members.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              GroupChatScreen(groupModel: groupModel!),
                        ),
                      );
                    } else {
                      CustomSnackBar(context).show(
                        message: AppLocalizations.of(context)!
                            .groupChatNotFoundLocally,
                        isError: true,
                      );
                    }
                  } else {
                    // Navigate to individual chat - ensure complete data
                    ContactUserModel? contact = _contactUser;

                    // Check if using phone number fallback (name equals phone number)
                    if (contact == null ||
                        contact.name.name == contact.phone.completePhoneNo ||
                        contact.name.name.isEmpty) {
                      // Fetch from Firebase
                      try {
                        contact = await AuthService()
                            .getContactDetails(widget.contactId!);
                      } catch (e) {
                        print('Error fetching contact from Firebase: $e');
                        CustomSnackBar(context).show(
                          message:
                              AppLocalizations.of(context)!.contactNotFound,
                          isError: true,
                        );
                        return;
                      }
                    }

                    // contact is guaranteed to be non-null here (either from local, Firebase, or early return)
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ChatScreen(contactDetail: contact!),
                      ),
                    );
                  }
                },
                child: Container(
                  width: 92.w,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  margin: EdgeInsets.only(right: 10.w, top: 5.h, bottom: 5.h),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CustomProfileAvatar(
                              size: 55,
                              image: widget.isGroup
                                  ? _groupChat?.groupImage?.image
                                  : _contactUser?.profileImage?.image,
                              privacy: widget.isGroup
                                  ? _groupChat?.groupImage?.privacy
                                  : _contactUser?.profileImage?.privacy,
                              name: _contactUser?.name.name,
                              username: _contactUser?.username,
                              namePrivacy: _contactUser?.name.privacy),
                          if (!widget.isGroup)
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Consumer(
                                builder: (context, ref, child) {
                                  final statusStream = ref.watch(
                                    userRealtimeStatusProvider(
                                        _contactUser!.phone.completePhoneNo),
                                  );

                                  return statusStream.when(
                                    data: (statusData) {
                                      if (statusData.isEmpty) {
                                        return Container(
                                          width: 10.h,
                                          height: 10.h,
                                          decoration: BoxDecoration(
                                            color: colorScheme.surface,
                                            border: Border.all(
                                              color: const Color(
                                                  0xFF757575), // Grey for offline
                                              width: 3,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                        );
                                      }

                                      final status =
                                          VisibilityStatus.fromString(
                                        statusData['status'] ?? 'offline',
                                      );
                                      // final lastSeen = statusData['lastSeen'] != null
                                      //     ? DateTime.fromMillisecondsSinceEpoch(
                                      //         statusData['lastSeen'])
                                      //     : null;

                                      // // Determine the actual display status
                                      // final displayStatus =
                                      //     _getDisplayStatus(status, lastSeen);

                                      return Container(
                                        width: 10.h,
                                        height: 10.h,
                                        decoration: BoxDecoration(
                                          color: colorScheme.surface,
                                          border: Border.all(
                                            color: status.statusColor,
                                            width: 3,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      );
                                    },
                                    loading: () => Container(
                                      width: 10.h,
                                      height: 10.h,
                                      decoration: BoxDecoration(
                                        color: colorScheme.surface,
                                        border: Border.all(
                                          color: const Color(0xFF757575),
                                          width: 3,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    error: (error, stack) => Container(
                                      width: 10.h,
                                      height: 10.h,
                                      decoration: BoxDecoration(
                                        color: colorScheme.surface,
                                        border: Border.all(
                                          color: const Color(0xFF757575),
                                          width: 3,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 24.h,
                                height: 24.h,
                                padding: EdgeInsets.all(5.h),
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  shape: BoxShape.circle,
                                ),
                                child: ImageIcon(
                                  AssetImage(R.images.messageIcon),
                                  color: colorScheme.primary,
                                ),
                              )),
                        ],
                      ),
                      // SizedBox(
                      //   height: 8.h,
                      // ),
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //   children: [
                      //     ImageIcon(
                      //       AssetImage(R.images.messageIcon),
                      //       color: colorScheme.primary,
                      //       size: 16.sp,
                      //     ),
                      //     ImageIcon(
                      //       AssetImage(R.images.voice),
                      //       color: colorScheme.primary,
                      //       size: 16.sp,
                      //     ),
                      //     ImageIcon(
                      //       AssetImage(R.images.visible),
                      //       color: colorScheme.primary,
                      //       size: 16.sp,
                      //     ),
                      //   ],
                      // ),
                      SizedBox(
                        height: 10.h,
                      ),
                      FittedBox(
                        child: Text(
                          widget.isGroup
                              ? _groupChat?.groupName ??
                                  AppLocalizations.of(context)!.unknownGroup
                              : _contactUser?.name.privacy !=
                                      PrivacyLevel.private
                                  ? (_contactUser?.name.name ??
                                      AppLocalizations.of(context)!.unknown)
                                  : '@${_contactUser?.username ?? AppLocalizations.of(context)!.unknown}',
                          //maxLines: 1,
                          // overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                          textAlign: TextAlign.center,
                        ),
                      )
                    ],
                  ),
                ),
              );
  }

  Future<ContactUserModel> getLocalContactModel(String contactId) async {
    try {
      // Fetch from local Drift database first
      final db = LocalDatabaseHelper.database;
      final localProfile =
          await db.localUserProfileDao.getProfileById(contactId);

      if (localProfile != null) {
        // Convert LocalUserProfile (Drift) to ContactUserModel
        final contact =
            toContactUserModelFromDrift(localProfile, identifier: contactId);
        // Verify data is complete (not using phone number as name)
        if (contact.name.name != contactId && contact.name.name.isNotEmpty) {
          return contact;
        }
      }
    } catch (e) {
      print('Error fetching contact from local database: $e');
    }

    // Fetch from Firebase if local data not found or incomplete
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(contactId)
          .get();

      if (userDoc.exists) {
        return ContactUserModel.fromJson(
          json: userDoc.data()!,
          identifier: contactId,
        );
      }
    } catch (e) {
      print('Error fetching contact from Firebase: $e');
    }

    // Only use phone number as absolute last resort
    return ContactUserModel(
      username: contactId,
      email: EmailModel(
        email: '',
        privacy: PrivacyLevel.private,
        isVerified: false,
        canFind: false,
      ),
      phone: PhoneNoModel(
        number: contactId,
        dialCode: '',
        canFind: false,
      ),
      name: NameModel(
        name: contactId,
        privacy: PrivacyLevel.public,
      ),
      address: null,
      bio: null,
      dob: null,
      profileImage: null,
      gender: null,
      points: 0,
    );
  }

  Future<GroupChatModel?> getLocalGroupModel(String groupId) async {
    try {
      final db = LocalDatabaseHelper.database;
      final row = await db.localGroupChatRoomsDao.getGroupById(groupId);

      if (row != null) {
        final localGroup = LocalGroupChatRoomModel.fromDriftRow(row);
        return localGroup.toRemote();
      }
    } catch (e) {
      print('Error fetching group from local database: $e');
    }

    return null; // Return null if not found locally
  }
}
