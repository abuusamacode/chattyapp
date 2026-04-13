import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/screens/payments/points/dialog/points_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_data/resources/resource.dart';
import '../popup_menu/custom_icon_popup_menu.dart';

class GlobalPlusButton extends ConsumerWidget {
  const GlobalPlusButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    return Positioned(
      right: 0,
      bottom: 90.h,
      child: InkWell(
        onTapUp: (position) {
          final Offset buttonPosition = position.globalPosition;
          final double menuHeight = R.lists.plusButtonOptionText.length * 48.h;
          CustomIconPopupMenu(context).show(
            position: Offset(
              buttonPosition.dx,
              buttonPosition.dy -
                  menuHeight -
                  10, // adjust 10 for padding above button
            ),
            optionIcons: R.lists.plusButtonIcons,
            optionText: R.lists.plusButtonOptionText,
            onChanged: (selected) {
              switch (selected) {
                case "Buy Points":
                  PointsDialog(context).buyPointsDialog();
                  break;
                case "Invite Contact":
                  Navigator.pushNamed(context, AppRoutes.referralDashboard);
                  break;
                case "Create New Chat":
                  Navigator.pushNamed(context, AppRoutes.manageContactsScreen);
                  break;
                case "Add New Contact":
                  Navigator.pushNamed(context, AppRoutes.addContactsScreen);
                  break;
                case "Create New Group":
                  Navigator.pushNamed(context, AppRoutes.createGroupScreen);
                  break;
                default:
                  break;
              }
            },
          );
        },
        borderRadius: BorderRadius.horizontal(left: Radius.circular(39.r)),
        child: Container(
          width: 70.w,
          height: 50.h,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.horizontal(left: Radius.circular(39.r)),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(
                  alpha: 0.2,
                ),
                blurRadius: 10,
                spreadRadius: 0,
                offset: Offset(0, 0), // Shadow effect
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.add,
              color: colorScheme.onSurface,
              size: 40.sp,
            ),
          ),
        ),
      ),
    );
  }
}
