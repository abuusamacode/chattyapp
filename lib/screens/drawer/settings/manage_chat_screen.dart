import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'service/manage_chat_settings_service.dart';
import 'package:chattik/screens/drawer/manage_groups/widgets/group_wallpaper_selection_screen.dart';

import '../../../global_widgets/popup_menu/custom_popup_menu.dart';
import '../../../app_data/resources/resource.dart';

class ManageChatScreen extends StatefulWidget {
  const ManageChatScreen({super.key});

  @override
  State<ManageChatScreen> createState() => _ManageChatScreenState();
}

class _ManageChatScreenState extends State<ManageChatScreen> {
  double selectedFontSize = 12; // Default font size
  final List<String> fontSizes = [
    "12",
    "14",
    "16",
    "18",
    "20"
  ]; // Available font sizes

  final _manageService = ManageChatSettingsService();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(AppLocalizations.of(context)!.manageChats,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 20.sp,
            )),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            // SizedBox(
            //   height: 40.h,
            // ),
            // Row(
            //   children: [
            //     Expanded(
            //         child: _iconButtonBuilder(
            //             iconPath: R.images.backupChatIcon,
            //             title: "Backup Chats")),
            //     SizedBox(width: 12.w),
            //     Expanded(
            //         child: _iconButtonBuilder(
            //             iconPath: R.images.exportChatIcon,
            //             title: "Export Chats")),
            //   ],
            // ),
            SizedBox(
              height: 18.h,
            ),
            Container(
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 24.w),
              decoration: R.decorations.getContainerBoxDecoration(
                buildContext: context,
                color: colorScheme.surface,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () async {
                          // Reuse the group wallpaper picker UI for consistency
                          final selected = await Navigator.push<String?>(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  GroupWallpaperSelectionScreen(
                                currentWallpaper: '',
                                onWallpaperSelected: (wallpaper) {
                                  Navigator.pop(context, wallpaper);
                                },
                              ),
                            ),
                          );
                          if (selected != null && selected.isNotEmpty) {
                            LoadingIndicatorDialog(context).show();
                            try {
                              await _manageService
                                  .updateWallpaperForAllChats(selected);
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .wallpaperUpdatedForAllChats,
                                isError: false,
                              );
                            } catch (e) {
                              CustomSnackBar(context).show(
                                message: AppLocalizations.of(context)!
                                    .failedToUpdateWallpaper,
                              );
                            } finally {
                              LoadingIndicatorDialog(context).hide();
                            }
                          }
                        },
                        child: Text(AppLocalizations.of(context)!.wallpaper,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 14.sp,
                            )),
                      ),
                      Icon(Icons.arrow_forward_ios,
                          color: colorScheme.tertiary, size: 20.sp),
                    ],
                  ),
                  SizedBox(
                    height: 25.h,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppLocalizations.of(context)!.fontSize,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                          )),
                      CustomPopupMenu(
                        icon: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 6.w),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(
                              color: colorScheme.outline,
                              width: 1.w,
                            ),
                          ),
                          child: Center(
                            child: Row(
                              children: [
                                Text(
                                  "${selectedFontSize.round()}px",
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 14.sp,
                                    color: colorScheme.tertiaryFixed,
                                  ),
                                ),
                                SizedBox(width: 5.w),
                                Icon(
                                  Icons.expand_more,
                                  size: 20.sp,
                                  color: colorScheme.tertiaryFixed,
                                ),
                              ],
                            ),
                          ),
                        ),
                        choices: fontSizes,
                        onSelected: (value) async {
                          setState(() {
                            selectedFontSize = double.parse(value);
                          });
                          LoadingIndicatorDialog(context).show();
                          try {
                            await _manageService
                                .updateFontSizeForAllChats(selectedFontSize);
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .fontSizeUpdatedForAllChats,
                              isError: false,
                            );
                          } catch (e) {
                            CustomSnackBar(context).show(
                              message: AppLocalizations.of(context)!
                                  .failedToUpdateFontSize,
                            );
                          } finally {
                            LoadingIndicatorDialog(context).hide();
                          }
                        },
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _iconButtonBuilder({required String iconPath, required String title}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 12.w),
      decoration: R.decorations.getContainerBoxDecoration(
        buildContext: context,
        color: colorScheme.surface,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
            ),
          ),
          ImageIcon(
            AssetImage(iconPath),
            color: colorScheme.tertiary,
          ),
        ],
      ),
    );
  }
}
