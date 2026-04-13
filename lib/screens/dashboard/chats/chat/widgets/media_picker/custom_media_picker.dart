import 'dart:io';

import 'package:chattik/app_data/service/call/media/media_permissions.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/model/message_model.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../../app_data/resources/resource.dart';

class CustomMediaPicker {
  final BuildContext context;

  CustomMediaPicker(this.context);

  final ImagePicker _picker = ImagePicker();

  Future<void> showMediaOptions({
    Function(List<String>, MessageType)? onMediaSelected,
    required String contactId,
    required WidgetRef ref,
    required String message,
    required Function(String) onFailed,
    required bool fromGallery,
  }) async {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Show options for picking media (image/video)
    showModalBottomSheet(
      backgroundColor: colorScheme.surface,
      context: context,
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: ImageIcon(
              AssetImage(R.images.sendGalleryIcon),
              size: 24.sp,
              color: colorScheme.tertiaryFixed,
            ),
            title: Text(
              fromGallery ? AppLocalizations.of(context)!.choosePhotos : AppLocalizations.of(context)!.takePhoto,
              style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
            ),
            onTap: () async {
              Navigator.pop(context);
              if (fromGallery) {
                final images = await _picker.pickMultiImage(imageQuality: 70);
                if (images.isNotEmpty) {
                  onMediaSelected != null
                      ? onMediaSelected(
                          images.map((e) => e.path).toList(),
                          MessageType.image,
                        )
                      : ChatService().sendMessageWithMedia(
                          type: MessageType.image,
                          contactId: contactId,
                          filePaths: images.map((e) => e.path).toList(),
                          onFailed: onFailed,
                          ref: ref,
                        );
                }
              } else {
                // Request camera permission before taking photo
                if (Platform.isIOS) {
                  AppLogger.instance
                      .i('Requesting camera permission via method channel');
                  MethodChannel? cameraChannel = Platform.isIOS
                      ? MethodChannel('com.chattick.app/camera')
                      : null;
                  final granted =
                      await cameraChannel?.invokeMethod<bool>('requestCamera');
                  if (granted != true) {
                    AppLogger.instance.i('Camera permission not granted');
                    onFailed(
                        AppLocalizations.of(context)!.cameraPermissionIsRequiredToTakePhotosInIos);
                    return;
                  }
                } else {
                  final cameraStatus =
                      await MediaPermissions.instance.requestCameraPermission();
                  if (cameraStatus != PermissionStatus.granted) {
                    onFailed(AppLocalizations.of(context)!.cameraPermissionIsRequiredToTakePhotos);
                    return;
                  }
                }
                final photo = await _picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 70,
                  preferredCameraDevice: CameraDevice.rear,
                );
                if (photo != null) {
                  onMediaSelected != null
                      ? onMediaSelected([photo.path], MessageType.image)
                      : ChatService().sendMessageWithMedia(
                          type: MessageType.image,
                          contactId: contactId,
                          filePaths: [photo.path],
                          onFailed: onFailed,
                          ref: ref,
                        );
                }
              }
            },
          ),
          Divider(height: 0, color: colorScheme.outline, thickness: 1.h),
          ListTile(
            leading: ImageIcon(
              AssetImage(R.images.videoCallIcon),
              size: 24.sp,
              color: colorScheme.tertiaryFixed,
            ),
            title: Text(
              fromGallery ? AppLocalizations.of(context)!.chooseVideo : AppLocalizations.of(context)!.recordVideo,
              style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
            ),
            onTap: () async {
              Navigator.pop(context);
              if (fromGallery) {
                final video = await _picker.pickVideo(
                  source: ImageSource.gallery,
                );
                if (video != null) {
                  onMediaSelected != null
                      ? onMediaSelected([video.path], MessageType.video)
                      : ChatService().sendMessageWithMedia(
                          type: MessageType.video,
                          contactId: contactId,
                          filePaths: [video.path],
                          onFailed: onFailed,
                          ref: ref,
                        );
                }
              } else {
                // Request camera permission before recording video
                if (Platform.isIOS) {
                  MethodChannel? cameraChannel = Platform.isIOS
                      ? MethodChannel('com.chattick.app/camera')
                      : null;
                  final granted =
                      await cameraChannel?.invokeMethod<bool>('requestCamera');
                  if (granted != true) {
                    onFailed(AppLocalizations.of(context)!.cameraPermissionIsRequiredToTakePhotos);
                    return;
                  }
                } else {
                  final cameraStatus =
                      await MediaPermissions.instance.requestCameraPermission();
                  if (cameraStatus != PermissionStatus.granted) {
                    onFailed(AppLocalizations.of(context)!.cameraPermissionIsRequiredToRecordVideos);
                    return;
                  }
                }
                final video = await _picker.pickVideo(
                  maxDuration: const Duration(minutes: 5),
                  source: ImageSource.camera,
                  preferredCameraDevice: CameraDevice.rear,
                );
                if (video != null) {
                  onMediaSelected != null
                      ? onMediaSelected([video.path], MessageType.video)
                      : ChatService().sendMessageWithMedia(
                          type: MessageType.video,
                          contactId: contactId,
                          filePaths: [video.path],
                          onFailed: onFailed,
                          ref: ref,
                        );
                }
              }
            },
          ),
          SizedBox(
            height: 20.h,
          )
        ],
      ),
    );
  }
}
