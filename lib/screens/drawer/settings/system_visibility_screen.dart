import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/settings/widgets/visibility_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app_data/resources/resource.dart';

class SystemVisibilityScreen extends StatefulWidget {
  const SystemVisibilityScreen({super.key});

  @override
  State<SystemVisibilityScreen> createState() => _SystemVisibilityScreenState();
}

class _SystemVisibilityScreenState extends State<SystemVisibilityScreen> {
  String _selectedVisibility = "Online";
  String _visibleTo = "My Contacts";
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(AppLocalizations.of(context)!.systemGeneratedVisibility,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            )),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 40.h,
            ),
            Center(
              child: Text(
                AppLocalizations.of(context)!
                    .yourAutomaticVisibilityBasedOneUse,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                ),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Container(
              padding: EdgeInsets.all(12.h),
              decoration: R.decorations.getContainerBoxDecoration(
                buildContext: context,
                color: colorScheme.surface,
              ),
              child: Column(
                children: [
                  VisibilityTile(
                      onTap: () {
                        setState(() {
                          _selectedVisibility =
                              AppLocalizations.of(context)!.online;
                        });
                      },
                      status: AppLocalizations.of(context)!.online,
                      statusColor: Color(0xff12A90A),
                      selected: _selectedVisibility ==
                          AppLocalizations.of(context)!.online),
                  VisibilityTile(
                      onTap: () {
                        setState(() {
                          _selectedVisibility =
                              AppLocalizations.of(context)!.offline;
                        });
                      },
                      status: AppLocalizations.of(context)!.offline,
                      statusColor: colorScheme.secondaryFixed,
                      selected: _selectedVisibility ==
                          AppLocalizations.of(context)!.offline),
                  VisibilityTile(
                      onTap: () {
                        setState(() {
                          _selectedVisibility =
                              AppLocalizations.of(context)!.away;
                        });
                      },
                      status: AppLocalizations.of(context)!.away,
                      statusColor: Color(0xffE57E25),
                      selected: _selectedVisibility ==
                          AppLocalizations.of(context)!.away),
                ],
              ),
            ),
            SizedBox(
              height: 20.h,
            ),
            Text(AppLocalizations.of(context)!.visibleTo,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                )),
            SizedBox(
              height: 10.h,
            ),
            Row(
              children: [
                _buttonBuilder(
                    text: AppLocalizations.of(context)!.myContacts,
                    selected:
                        _visibleTo == AppLocalizations.of(context)!.myContacts,
                    onTap: () {
                      setState(() {
                        _visibleTo = AppLocalizations.of(context)!.myContacts;
                      });
                    }),
                SizedBox(
                  width: 10.w,
                ),
                _buttonBuilder(
                    text: AppLocalizations.of(context)!.listA,
                    selected: _visibleTo == AppLocalizations.of(context)!.listA,
                    onTap: () {
                      setState(() {
                        _visibleTo = AppLocalizations.of(context)!.listA;
                      });
                    }),
                SizedBox(
                  width: 10.w,
                ),
                _buttonBuilder(
                    text: AppLocalizations.of(context)!.createList,
                    filled: true)
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buttonBuilder(
      {bool filled = false,
      required String text,
      bool selected = false,
      Function()? onTap}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 11.h,
        ),
        decoration: R.decorations.getContainerBoxDecoration(
            buildContext: context,
            color:
                filled ? colorScheme.primary : colorScheme.secondaryContainer,
            radius: 8,
            borderColor: filled
                ? colorScheme.primary
                : selected
                    ? colorScheme.primary
                    : colorScheme.secondaryFixed),
        child: Text(text,
            style: textTheme.bodyMedium?.copyWith(
                fontSize: 12.sp,
                color: filled
                    ? colorScheme.surface
                    : selected
                        ? colorScheme.primary
                        : colorScheme.tertiary)),
      ),
    );
  }
}
