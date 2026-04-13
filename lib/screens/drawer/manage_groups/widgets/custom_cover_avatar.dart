import 'dart:io';
import 'package:chattik/app_data/resources/resource.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomGroupAvatar extends StatelessWidget {
  final double height;
  final Future<File?>? coverImage;
  final Future<File?>? groupImage;
  final Color? iconColor;
  final Color? backgroundColor;
  final double iconPadding;
  final String groupName;
  final String memberCount;

  const CustomGroupAvatar({
    super.key,
    required this.height,
    required this.coverImage,
    required this.groupImage,
    required this.memberCount,
    required this.groupName,
    this.iconColor,
    this.backgroundColor,
    this.iconPadding = 15,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final double groupSize = 124.h;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Cover Image with cutout
        SizedBox(
          height: height.h,
          width: double.infinity,
          child: FutureBuilder<File?>(
            future: coverImage,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting ||
                  snapshot.hasError ||
                  snapshot.data == null) {
                return Container(
                  padding: EdgeInsets.all(iconPadding.h),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(Icons.landscape,
                      size: 50.sp, color: iconColor ?? colorScheme.onPrimary),
                );
              }
              return ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Image.file(snapshot.data!, fit: BoxFit.fill));
            },
          ),
        ),

        // Group image (overlapping)
        Positioned(
          bottom: -groupSize / 1.2, // Half below the cover
          left: 0.w, // Padding from left
          child: Row(
            children: [
              SizedBox(
                height: groupSize,
                width: groupSize,
                child: FutureBuilder<File?>(
                  future: groupImage,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting ||
                        snapshot.hasError ||
                        snapshot.data == null) {
                      return Container(
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: colorScheme.surface, width: 5),
                        ),
                        padding: EdgeInsets.all(iconPadding.h),
                        child: ImageIcon(
                          AssetImage(R.images.profileIcon),
                          color: iconColor ?? colorScheme.onSurface,
                        ),
                      );
                    }

                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: colorScheme.surface, width: 5),
                      ),
                      child: ClipOval(
                        child: Image.file(
                          snapshot.data!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: 16.w), // Spacing between group image and text
              // Group name and member count
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    groupName,
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 22.sp,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "${AppLocalizations.of(context)!.groupMembers} $memberCount",
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// class BottomLeftCutoutClipper extends CustomClipper<Path> {
//   final double groupSize;

//   BottomLeftCutoutClipper({required this.groupSize});

//   @override
//   Path getClip(Size size) {
//     final path = Path();
//     path.lineTo(0, size.height - groupSize / 2);
//     path.arcToPoint(
//       Offset(groupSize / 2, size.height),
//       radius: Radius.circular(groupSize),
//       clockwise: false,
//     );
//     path.lineTo(size.width, size.height);
//     path.lineTo(size.width, 0);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => true;
// }
