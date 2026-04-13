import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../app_data/resources/resource.dart';
import '../../app_data/model/user_custom_variables.dart';

class CustomProfileAvatar extends StatelessWidget {
  final double size;
  final Future<File?>? image;
  final Color? iconColor;
  final Color? backgroundColor;
  final double iconPadding;
  final PrivacyLevel? privacy;
  final bool forceShow;
  final String? name;
  final String? username;
  final PrivacyLevel? namePrivacy;

  const CustomProfileAvatar(
      {super.key,
      required this.size,
      required this.image,
      this.iconColor,
      this.backgroundColor,
      this.iconPadding = 15,
      this.privacy,
      this.forceShow = false,
      this.name,
      this.username,
      this.namePrivacy});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isPrivateAndHidden =
        (privacy == PrivacyLevel.private) && (forceShow == false);
    return SizedBox(
      height: size.h,
      width: size.h,
      child: isPrivateAndHidden
          ? _placeholder(colorScheme)
          : FutureBuilder<File?>(
              future: image,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _placeholder(colorScheme);
                }
                if (snapshot.hasError) {
                  return _placeholder(colorScheme);
                }
                return ClipOval(
                  child: snapshot.data != null
                      ? Image.file(
                          snapshot.data!,
                          fit: BoxFit.cover,
                        )
                      : _placeholder(colorScheme),
                );
              }),
    );
  }

  String _extractInitials() {
    // Determine which name to use based on privacy level
    final nameToUse = (namePrivacy == PrivacyLevel.private) ? username : name;

    if (nameToUse == null || nameToUse.isEmpty) {
      return '?';
    }

    // Extract initials from the name
    final parts = nameToUse.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      // Single word: take first letter
      return parts[0].substring(0, 1).toUpperCase();
    } else {
      // Multiple words: take first letter of first and last word
      return (parts[0].substring(0, 1) +
              parts[parts.length - 1].substring(0, 1))
          .toUpperCase();
    }
  }

  Widget _placeholder(ColorScheme colorScheme) {
    final hasNameData = name != null && name!.isNotEmpty;
    final hasUsername = username != null && username!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? colorScheme.primary,
        shape: BoxShape.circle,
      ),
      child: hasNameData || hasUsername
          ? Center(
              child: Text(
                _extractInitials(),
                style: TextStyle(
                  fontSize: (size * 0.4).sp,
                  fontWeight: FontWeight.bold,
                  color: iconColor ?? colorScheme.onSurface,
                ),
              ),
            )
          : Padding(
              padding: EdgeInsets.all(iconPadding.h),
              child: ImageIcon(
                AssetImage(
                  R.images.profileIcon,
                ),
                color: iconColor ?? colorScheme.onSurface,
              ),
            ),
    );
  }
}
