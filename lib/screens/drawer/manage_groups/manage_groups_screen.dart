import 'package:chattik/app_data/routes/app_routes.dart';
import 'package:chattik/global_widgets/buttons/small_filled_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/drawer/manage_groups/provider/fetch_group_stream_provider.dart';
import 'package:chattik/screens/drawer/manage_groups/widgets/group_chat_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../app_data/resources/resource.dart';
import '../../auth/service/auth_service.dart';

class ManageGroupsScreen extends ConsumerWidget {
  const ManageGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final asyncUserGroups = ref.watch(
        userGroupChatsProvider(AuthService().getCurrentUser()!.uid));
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.manageGroups,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 20.sp,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 30.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.yourGroups,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
                ),
                SmallFilledButton(
                  text: AppLocalizations.of(context)!.createNewGroup,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.createGroupScreen);
                  },
                )
              ],
            ),
            SizedBox(height: 13.h),
            Container(
                padding: EdgeInsets.only(top: 16.h, left: 16.w, right: 16.w),
                decoration: R.decorations.getContainerBoxDecoration(
                    buildContext: context, color: colorScheme.surface),
                child: asyncUserGroups.when(data: (data) {
                  if (data.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 50.h),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context)!.noGroupsFound,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 16.sp,
                            color: colorScheme.tertiary,
                          ),
                        ),
                      ),
                    );
                  } else {
                    return ListView(
                      physics: NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      children: data
                          .map((group) => GroupChatTile(group: group))
                          .toList(),
                    );
                  }
                }, error: (error, stackTrace) {
                  print('Error fetching groups: $error');
                  return Center(
                    child: Text(
                      AppLocalizations.of(context)!.errorFetchingGroups,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                        color: colorScheme.error,
                      ),
                    ),
                  );
                }, loading: () {
                  return Center(
                    child: CircularProgressIndicator(),
                  );
                }))
          ],
        ),
      ),
    );
  }
}
