import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/chats/chat/service/chat_settings_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_profile/wallpaper/service/wallpaper_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/chat_profile/wallpaper/provider/wallpaper_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:chattik/core/cache/custom_cache_manager.dart';

class WallpaperSelectionScreen extends ConsumerStatefulWidget {
  final String chatRoomId;
  final ChatSettingsModel chatSettings;

  const WallpaperSelectionScreen({
    super.key,
    required this.chatRoomId,
    required this.chatSettings,
  });

  @override
  ConsumerState<WallpaperSelectionScreen> createState() =>
      _WallpaperSelectionScreenState();
}

class _WallpaperSelectionScreenState
    extends ConsumerState<WallpaperSelectionScreen> {
  final WallpaperService _wallpaperService = WallpaperService();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Watch providers for wallpaper data
    final defaultWallpapersAsync = ref.watch(defaultWallpapersProvider);
    final recentWallpapersAsync = ref.watch(recentWallpapersProvider);

    // Watch wallpaper selection state
    final selectedWallpaper =
        ref.watch(wallpaperSelectionProvider(widget.chatSettings.wallpaper));

    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        centerTitle: true,
        title: Text(
          AppLocalizations.of(context)!.selectWallpaper,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
        actions: [
          TextButton(
            onPressed: selectedWallpaper != null
                ? () => _saveWallpaper(selectedWallpaper)
                : null,
            child: Text(
              AppLocalizations.of(context)!.save,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16.sp,
                color: selectedWallpaper != null
                    ? colorScheme.primary
                    : colorScheme.tertiary,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),

              // Current wallpaper preview
              Container(
                height: 200.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: colorScheme.outline),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: selectedWallpaper != null
                      ? CachedNetworkImage(
                          imageUrl: selectedWallpaper,
                          cacheManager: CustomCacheManager.instance,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: colorScheme.secondaryContainer,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: colorScheme.secondaryContainer,
                            child: Icon(
                              Icons.error,
                              color: colorScheme.error,
                            ),
                          ),
                        )
                      : Container(
                          color: colorScheme.secondaryContainer,
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context)!.noWallpaperSelected,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.tertiary,
                              ),
                            ),
                          ),
                        ),
                ),
              ),

              SizedBox(height: 30.h),

              // Wallpaper Options
              Text(
                AppLocalizations.of(context)!.wallpaperOptions,
                style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
              ),
              SizedBox(height: 16.h),

              // Upload from gallery option
              _buildWallpaperOption(
                context: context,
                wallpaperUrl: 'gallery',
                title: AppLocalizations.of(context)!.uploadFromGallery,
                isSelected: false,
                isUploadOption: true,
              ),

              SizedBox(height: 20.h),

              // Recent wallpapers section
              recentWallpapersAsync.when(
                data: (recentWallpapers) {
                  if (recentWallpapers.isEmpty) return SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.recentWallpapers,
                        style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
                      ),
                      SizedBox(height: 16.h),
                      SizedBox(
                        height: 120.h,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: recentWallpapers.length,
                          itemBuilder: (context, index) {
                            final wallpaper = recentWallpapers[index];
                            return Padding(
                              padding: EdgeInsets.only(right: 12.w),
                              child: _buildRecentWallpaperTile(
                                context: context,
                                wallpaperUrl: wallpaper,
                                isSelected: selectedWallpaper == wallpaper,
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 20.h),
                    ],
                  );
                },
                loading: () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.recentWallpapers,
                      style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
                    ),
                    SizedBox(height: 16.h),
                    SizedBox(
                      height: 120.h,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
                error: (error, stackTrace) => SizedBox.shrink(),
              ),

              // Default wallpapers
              Text(
                AppLocalizations.of(context)!.defaultWallpapers,
                style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
              ),
              SizedBox(height: 16.h),

              defaultWallpapersAsync.when(
                data: (defaultWallpapers) {
                  if (defaultWallpapers.isEmpty) {
                    return Center(
                      child: Text(
                        AppLocalizations.of(context)!
                            .noDefaultWallpapersAvailable,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.tertiary,
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    physics: NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.w,
                      mainAxisSpacing: 16.h,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: defaultWallpapers.length,
                    itemBuilder: (context, index) {
                      final wallpaper = defaultWallpapers[index];
                      return _buildWallpaperTile(
                        context: context,
                        wallpaperUrl: wallpaper,
                        isSelected: selectedWallpaper == wallpaper,
                      );
                    },
                  );
                },
                loading: () => Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    AppLocalizations.of(context)!.failedToLoadWallpapers,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      color: colorScheme.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWallpaperOption({
    required BuildContext context,
    required String? wallpaperUrl,
    required String title,
    required bool isSelected,
    bool isUploadOption = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () {
        if (isUploadOption) {
          _pickImageFromGallery();
        } else {
          ref
              .read(wallpaperSelectionProvider(widget.chatSettings.wallpaper)
                  .notifier)
              .selectWallpaper(wallpaperUrl);
        }
      },
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.1)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.h,
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: isUploadOption
                  ? Icon(
                      Icons.add_photo_alternate,
                      color: colorScheme.primary,
                      size: 20.sp,
                    )
                  : wallpaperUrl == null
                      ? Icon(
                          Icons.not_interested,
                          color: colorScheme.tertiary,
                          size: 20.sp,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: CachedNetworkImage(
                            imageUrl: wallpaperUrl,
                            cacheManager: CustomCacheManager.instance,
                            fit: BoxFit.cover,
                            width: 40.w,
                            height: 40.h,
                          ),
                        ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  color: isSelected ? colorScheme.primary : null,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: colorScheme.primary,
                size: 20.sp,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentWallpaperTile({
    required BuildContext context,
    required String wallpaperUrl,
    required bool isSelected,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        ref
            .read(wallpaperSelectionProvider(widget.chatSettings.wallpaper)
                .notifier)
            .selectWallpaper(wallpaperUrl);
      },
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: 100.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: wallpaperUrl,
                fit: BoxFit.cover,
                width: 100.w,
                height: 120.h,
                placeholder: (context, url) => Container(
                  color: colorScheme.secondaryContainer,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: colorScheme.secondaryContainer,
                  child: Icon(
                    Icons.error,
                    color: colorScheme.error,
                  ),
                ),
              ),
            ),
            if (isSelected)
              Positioned(
                top: 8.h,
                right: 8.w,
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    color: colorScheme.onPrimary,
                    size: 16.sp,
                  ),
                ),
              ),
            // Delete button for recent wallpapers
            Positioned(
              top: 8.h,
              left: 8.w,
              child: InkWell(
                onTap: () => _deleteRecentWallpaper(wallpaperUrl),
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.error.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    color: colorScheme.onError,
                    size: 16.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWallpaperTile({
    required BuildContext context,
    required String wallpaperUrl,
    required bool isSelected,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        ref
            .read(wallpaperSelectionProvider(widget.chatSettings.wallpaper)
                .notifier)
            .selectWallpaper(wallpaperUrl);
      },
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: CachedNetworkImage(
                imageUrl: wallpaperUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                placeholder: (context, url) => Container(
                  color: colorScheme.secondaryContainer,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: colorScheme.secondaryContainer,
                  child: Icon(
                    Icons.error,
                    color: colorScheme.error,
                  ),
                ),
              ),
            ),
            if (isSelected)
              Positioned(
                top: 8.h,
                right: 8.w,
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    color: colorScheme.onPrimary,
                    size: 20.sp,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteRecentWallpaper(String wallpaperUrl) async {
    try {
      LoadingIndicatorDialog(context).show();

      // Get current selected wallpaper
      final currentSelectedWallpaper =
          ref.read(wallpaperSelectionProvider(widget.chatSettings.wallpaper));

      // Check if the wallpaper being deleted is currently applied
      final bool isDeletingCurrentWallpaper =
          currentSelectedWallpaper == wallpaperUrl;

      await _wallpaperService.deleteWallpaper(wallpaperUrl);

      // If the deleted wallpaper was currently applied, apply fallback logic
      if (isDeletingCurrentWallpaper) {
        // Get default wallpapers
        final defaultWallpapers =
            await _wallpaperService.getDefaultWallpapers();

        // Get updated recent wallpapers list (after deletion)
        final updatedRecentWallpapers =
            await _wallpaperService.getRecentWallpapers();

        String? fallbackWallpaper;

        if (updatedRecentWallpapers.isNotEmpty) {
          // Apply the first wallpaper from the updated recent list
          fallbackWallpaper = updatedRecentWallpapers.first;
        } else if (defaultWallpapers.isNotEmpty) {
          // Apply the first default wallpaper if no recent wallpapers available
          fallbackWallpaper = defaultWallpapers.first;
        } else {
          // Set to default (null) if no wallpapers are available
          fallbackWallpaper = null;
        }

        // Update the provider state
        ref
            .read(wallpaperSelectionProvider(widget.chatSettings.wallpaper)
                .notifier)
            .selectWallpaper(fallbackWallpaper);

        // Save the fallback wallpaper immediately
        ChatSettingsService().updateMyChatSettings(
          chatRoomId: widget.chatRoomId,
          chatSettings: widget.chatSettings.copyWith(
            wallpaper: fallbackWallpaper ?? '',
          ),
        );
      }

      // Refresh the providers
      ref.invalidate(recentWallpapersProvider);

      LoadingIndicatorDialog(context).hide();

      String message =
          AppLocalizations.of(context)!.wallpaperDeletedSuccessfully;
      if (isDeletingCurrentWallpaper) {
        final newSelectedWallpaper =
            ref.read(wallpaperSelectionProvider(widget.chatSettings.wallpaper));
        if (newSelectedWallpaper != null) {
          message += AppLocalizations.of(context)!
              .andReplacedWithNextAvailableWallpaper;
        } else {
          message += AppLocalizations.of(context)!.andRevertedToDefault;
        }
      }

      CustomSnackBar(context).show(
        message: message,
        isError: false,
      );
    } catch (e) {
      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToDeleteWallpaper,
      );
    }
  }

  void _saveWallpaper(String? wallpaper) {
    ChatSettingsService().updateMyChatSettings(
      chatRoomId: widget.chatRoomId,
      chatSettings: widget.chatSettings.copyWith(
        wallpaper: wallpaper ?? '',
      ),
    );

    Navigator.pop(context);
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image != null) {
        LoadingIndicatorDialog(context).show();

        final imageFile = File(image.path);
        final uploadedUrl = await _wallpaperService.uploadWallpaper(imageFile);

        LoadingIndicatorDialog(context).hide();

        if (uploadedUrl != null) {
          // Update the provider state
          ref
              .read(wallpaperSelectionProvider(widget.chatSettings.wallpaper)
                  .notifier)
              .selectWallpaper(uploadedUrl);

          // Refresh recent wallpapers provider
          ref.invalidate(recentWallpapersProvider);

          CustomSnackBar(context).show(
            message:
                AppLocalizations.of(context)!.wallpaperUploadedSuccessfully,
            isError: false,
          );
        } else {
          CustomSnackBar(context).show(
            message: AppLocalizations.of(context)!.failedToUploadWallpaper,
          );
        }
      }
    } catch (e) {
      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.errorSelectingImage,
      );
    }
  }
}
