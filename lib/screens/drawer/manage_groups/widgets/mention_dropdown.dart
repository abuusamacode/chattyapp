import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Dropdown widget showing filtered members for @ mentions
class MentionDropdown extends StatelessWidget {
  final List<ContactUserModel> members;
  final VoidCallback onMemberSelected;
  final Function(ContactUserModel member) onMemberTap;

  const MentionDropdown({
    super.key,
    required this.members,
    required this.onMemberSelected,
    required this.onMemberTap,
  });

  /// Get display name respecting privacy settings
  String _getDisplayName(ContactUserModel member) {
    // If name is private, only show username
    if (member.name.privacy == PrivacyLevel.private) {
      return '@${member.username}';
    }
    // If name is public and not empty, show name
    if (member.name.name.isNotEmpty) {
      return member.name.name;
    }
    // Fallback to username
    return '@${member.username}';
  }

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      constraints: BoxConstraints(maxHeight: 250.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(
          color: colorScheme.outline.withAlpha(100),
          width: 0.5,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12.r),
          topRight: Radius.circular(12.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: members.length,
        itemBuilder: (context, index) {
          final member = members[index];
          final displayName = _getDisplayName(member);
          final showUsername = displayName != '@${member.username}';

          return InkWell(
            onTap: () {
              onMemberTap(member);
              onMemberSelected();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                border: index < members.length - 1
                    ? Border(
                        bottom: BorderSide(
                          color: colorScheme.outline.withAlpha(50),
                          width: 0.5,
                        ),
                      )
                    : null,
              ),
              child: Row(
                children: [
                  // Member avatar icon
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primary.withAlpha(50),
                    ),
                    child: Icon(
                      Icons.person,
                      color: colorScheme.primary,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // Member info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (showUsername)
                          Text(
                            '@${member.username}',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurface.withAlpha(150),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
