import 'package:chattik/global_widgets/popup_menu/custom_popup_menu.dart';
import 'package:chattik/global_widgets/profile_avatar/custom_profile_avatar.dart';
import 'package:chattik/screens/drawer/manage_groups/screens/group_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../model/group_chat_model.dart';

class GroupChatTile extends StatefulWidget {
  final GroupChatModel group;

  const GroupChatTile({super.key, required this.group});

  @override
  State<GroupChatTile> createState() => _GroupChatTileState();
}

class _GroupChatTileState extends State<GroupChatTile> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: ListTile(
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GroupChatScreen(
                  groupModel: widget.group,
                ),
              ));
        },
        minTileHeight: 51.h,
        contentPadding: EdgeInsets.zero,
        leading: SizedBox(
            height: 50.h,
            width: 50.h,
            child: CustomProfileAvatar(
              image: widget.group.groupImage?.image,
              privacy: widget.group.groupImage?.privacy,
              size: 50.h,
              name: widget.group.groupName,
              username: widget.group.groupName,
            )),
        trailing: CustomPopupMenu(
          choices: [
            "Mute Audio Call",
            "Unmute Video Call",
            "Mute Messages",
            "Pin to Top",
            "Group Settings"
          ],
        ),
        title: Text(
          widget.group.groupName,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 16.sp,
          ),
        ),
        subtitle: Text(
          "${widget.group.members.length} members",
          style: textTheme.bodySmall?.copyWith(
            fontSize: 14.sp,
            color: colorScheme.tertiaryFixed,
          ),
        ),
      ),
    );
  }
}
