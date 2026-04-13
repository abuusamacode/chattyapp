import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:chattik/core/cache/custom_cache_manager.dart';
// removed unused: import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/models/user_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/gifts/service/gift_service.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gif/gif.dart';
import 'package:chattik/app_data/service/media/media_path_helper.dart';

import '../../../../../../app_data/resources/resource.dart';

class GiftCard extends ConsumerWidget {
  final ContactUserModel contactDetails;
  final UserModel userDetails;
  final GiftModel giftModel;
  const GiftCard(
      {super.key,
      required this.contactDetails,
      required this.userDetails,
      required this.giftModel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.only(
        left: 10.w,
        right: 10.w,
        top: 5.h,
        bottom: 10.h,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outline),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              spacing: 5.w,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  giftModel.name,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                  ),
                ),
                Text(
                  "${giftModel.points} Pt",
                  style: textTheme.bodyLarge
                      ?.copyWith(fontSize: 12.sp, color: colorScheme.primary),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 3.h,
          ),
          InkWell(
            onTap: () {
              _showDetailDialog(context, ref, giftModel);
            },
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              height: 150.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.r),
                // image: giftModel.type == GiftType.img
                //     ? DecorationImage(
                //         image: NetworkImage(giftModel.giftImage!),
                //         fit: BoxFit.cover,
                //       )
                //     : null,
              ),
              child: giftModel.type == GiftType.gif
                  ? Gif(
                      // Use NetworkImage directly with gif package to avoid bytes init error
                      image: NetworkImage(giftModel.gifUrl!),
                      fit: BoxFit.cover,
                      autostart: Autostart.loop,
                      placeholder: (context) => Center(
                          child: CachedNetworkImage(
                              imageUrl: giftModel.giftImage!,
                              cacheManager: CustomCacheManager.instance,
                              placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator(),
                                  ))))
                  : CachedNetworkImage(
                      imageUrl: giftModel.giftImage!,
                      cacheManager: CustomCacheManager.instance,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Center(
                            child: CircularProgressIndicator(
                              color: colorScheme.primary,
                            ),
                          ),
                      errorWidget: (context, url, error) => Icon(
                            Icons.error,
                            color: colorScheme.error,
                          )),
            ),
          ),
          SizedBox(
            height: 6.h,
          ),
          GestureDetector(
            onTap: () async {
              // Show confirmation before sending from grid view
              await _confirmAndSend(context, ref, giftModel, closeDialogs: 1);
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 5.w,
                vertical: 8.h,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border.all(color: colorScheme.primaryFixed),
                borderRadius: BorderRadius.circular(5.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppLocalizations.of(context)!.send,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 11.sp,
                      color: colorScheme.primaryFixed,
                    ),
                  ),
                  Image.asset(
                    R.images.points,
                    width: 14.w,
                    height: 14.h,
                  ),
                  Text(
                    " ${giftModel.price}",
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 11.sp,
                      color: colorScheme.primaryFixed,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Future<File> storeGifInAppDirectory(String assetPath) async {
    // Load asset as bytes from the network
    final response = await HttpClient().getUrl(Uri.parse(assetPath));
    final bytes = await response.close().then((res) =>
        res.fold<List<int>>(<int>[], (buffer, data) => buffer..addAll(data)));

    // Use temporary directory for pre-upload/temporary files only
    // These files are used immediately for sending and don't need persistence
    final directory = await MediaPathHelper.getTempDirectory();

    // Create a file in the temporary directory with unique name to avoid conflicts
    final fileName =
        MediaPathHelper.generateTempFileName(assetPath.split('/').last);
    final file = File('${directory.path}/$fileName');

    // Write the bytes to the file
    await file.writeAsBytes(bytes);

    return file;
  }

  Future<void> _confirmAndSend(
      BuildContext context, WidgetRef ref, GiftModel giftModel,
      {int closeDialogs = 1}) async {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          title: Text(
            giftModel.name,
            style: textTheme.bodyLarge?.copyWith(fontSize: 14.sp),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${giftModel.points} Pt • ${giftModel.price} ${AppLocalizations.of(context)!.points}",
                style: textTheme.bodyMedium
                    ?.copyWith(fontSize: 12.sp, color: colorScheme.primary),
              ),
              SizedBox(height: 8.h),
              Text(
                "${AppLocalizations.of(context)!.send} to ${contactDetails.name.name}",
                style: textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(false),
                child: Text('Cancel')),
            ElevatedButton(
                onPressed: () => Navigator.of(dialogCtx).pop(true),
                child: Text(AppLocalizations.of(context)!.send)),
          ],
        );
      },
    );

    if (confirmed != true) return;

    // Proceed with send flow
    LoadingIndicatorDialog(context).show();
    try {
      final filePath = await storeGifInAppDirectory(
          giftModel.type == GiftType.gif
              ? giftModel.gifUrl!
              : giftModel.giftImage!);
      await GiftService().sendGift(
          contactId: contactDetails.phone.completePhoneNo,
          contactName: contactDetails.name.name,
          myName: userDetails.name.name,
          giftPoints: giftModel.points,
          giftPrice: giftModel.price,
          giftImagePath: filePath.path,
          ref: ref,
          onFailed: (error) {
            LoadingIndicatorDialog(context).hide();
            CustomSnackBar(context)
                .show(message: AppLocalizations.of(context)!.failedToSendGift);
          },
          onSuccess: () {
            LoadingIndicatorDialog(context).hide();
            // Close parent dialogs according to caller intent
            for (int i = 0; i < closeDialogs; i++) {
              Navigator.pop(context);
            }
            CustomSnackBar(context).show(
                message: AppLocalizations.of(context)!.giftHasBeenSent,
                isError: false);
          });
    } catch (e) {
      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context)
          .show(message: AppLocalizations.of(context)!.failedToSendGift);
    }
  }

  void _showDetailDialog(
      BuildContext context, WidgetRef ref, GiftModel giftModel) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    CustomDialogBox(context).show(
        height: 560,
        title: giftModel.name,
        child: Column(
          children: [
            Container(
                height: 297.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                  // image: giftModel.type == GiftType.img
                  //     ? DecorationImage(
                  //         image: CachedNetworkImageProvider(giftModel.giftImage!),
                  //         fit: BoxFit.cover,
                  //       )
                  //     : null,
                ),
                child: giftModel.type == GiftType.gif
                    ? Gif(
                        // Use NetworkImage directly with gif package to avoid bytes init error
                        image: NetworkImage(giftModel.gifUrl!),
                        fit: BoxFit.cover,
                        autostart: Autostart.loop,
                        placeholder: (context) => Center(
                            child: CachedNetworkImage(
                                imageUrl: giftModel.giftImage!,
                                cacheManager: CustomCacheManager.instance,
                                placeholder: (context, url) => const Center(
                                      child: CircularProgressIndicator(),
                                    ))),
                      )
                    : CachedNetworkImage(
                        imageUrl: giftModel.giftImage!,
                        cacheManager: CustomCacheManager.instance,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Center(
                              child: CircularProgressIndicator(
                                color: colorScheme.primary,
                              ),
                            ),
                        errorWidget: (context, url, error) => Icon(
                              Icons.error,
                              color: colorScheme.error,
                            ))),
            SizedBox(
              height: 5.h,
            ),
            SizedBox(
              height: 30.h,
              child: Text(
                giftModel.description,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 10.sp,
                ),
              ),
            ),
            Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "${giftModel.points} Pt",
                  style: textTheme.bodyLarge
                      ?.copyWith(fontSize: 16.sp, color: colorScheme.primary),
                ),
              ],
            ),
            SizedBox(
              height: 2.h,
            ),
            GestureDetector(
              onTap: () async {
                // Show confirmation before sending from detail view
                await _confirmAndSend(context, ref, giftModel, closeDialogs: 2);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 11.h),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  border: Border.all(color: colorScheme.primaryFixed),
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.send,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 16.sp,
                        color: colorScheme.primaryFixed,
                      ),
                    ),
                    Image.asset(
                      R.images.points,
                      width: 14.w,
                      height: 14.h,
                    ),
                    Text(
                      " ${giftModel.price}",
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 16.sp,
                        color: colorScheme.primaryFixed,
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ));
  }
}
