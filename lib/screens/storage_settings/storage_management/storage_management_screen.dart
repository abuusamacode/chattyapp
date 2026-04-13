import 'package:chattik/global_widgets/buttons/custom_back_button.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../app_data/service/storage/janitor_service.dart';
import '../../../../app_data/service/storage/janitor_background_manager.dart';

/// Storage management settings screen with janitor controls
class StorageManagementScreen extends ConsumerStatefulWidget {
  const StorageManagementScreen({super.key});

  @override
  ConsumerState<StorageManagementScreen> createState() =>
      _StorageManagementScreenState();
}

class _StorageManagementScreenState
    extends ConsumerState<StorageManagementScreen> {
  CleanupEstimate? _estimate;
  Map<String, dynamic>? _lastCleanupStats;
  bool _isLoading = false;
  bool _backgroundTasksEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final estimate =
          await JanitorBackgroundManager.instance.getCleanupEstimate();
      final stats = await JanitorService.instance.getLastCleanupStats();
      final backgroundEnabled =
          await JanitorBackgroundManager.instance.isBackgroundTasksEnabled();

      setState(() {
        _estimate = estimate;
        _lastCleanupStats = stats;
        _backgroundTasksEnabled = backgroundEnabled;
      });
    } catch (e) {
      if (mounted) {
        CustomSnackBar(context).show(
          message: "Failed to load storage information",
          isError: true,
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _performManualCleanup() async {
    if (_isLoading) return;

    LoadingIndicatorDialog(context).show();

    try {
      final result =
          await JanitorBackgroundManager.instance.triggerManualCleanup();

      LoadingIndicatorDialog(context).hide();

      if (result.hasErrors) {
        CustomSnackBar(context).show(
          message: "Cleanup completed with some errors: ${result.errorMessage}",
          isError: true,
        );
      } else {
        CustomSnackBar(context).show(
          message:
              "Storage cleanup completed! Freed ${_formatBytes(result.totalSpaceFreed)} and deleted ${result.totalFilesDeleted} files",
          isError: false,
        );
      }

      // Refresh the data
      await _loadData();
    } catch (e) {
      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.cleanupFailed,
        isError: true,
      );
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String _formatLastCleanup(int? timestamp) {
    if (timestamp == null) return 'Never';

    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}${AppLocalizations.of(context)!.day}${difference.inDays == 1 ? '' : 's'} ${AppLocalizations.of(context)!.ago}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}${AppLocalizations.of(context)!.hour}${difference.inHours == 1 ? '' : 's'} ${AppLocalizations.of(context)!.ago}';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}${AppLocalizations.of(context)!.minute}${difference.inMinutes == 1 ? '' : 's'} ${AppLocalizations.of(context)!.ago}';
    } else {
      return AppLocalizations.of(context)!.justNow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: const CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.storageManagement,
          style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Storage Overview Card
                    _buildStorageOverviewCard(textTheme, colorScheme),
                    SizedBox(height: 20.h),

                    // Manual Cleanup Card
                    _buildManualCleanupCard(textTheme, colorScheme),
                    SizedBox(height: 20.h),

                    // Automatic Cleanup Card
                    _buildAutomaticCleanupCard(textTheme, colorScheme),
                    SizedBox(height: 20.h),

                    // Cleanup Categories Card
                    _buildCleanupCategoriesCard(textTheme, colorScheme),
                    SizedBox(height: 20.h),

                    // Last Cleanup Stats Card
                    if (_lastCleanupStats != null)
                      _buildLastCleanupCard(textTheme, colorScheme),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStorageOverviewCard(
      TextTheme textTheme, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.storage, color: colorScheme.primary),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context)!.storageOverview,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            if (_estimate != null) ...[
              _buildStorageItem(AppLocalizations.of(context)!.temporaryFiles,
                  _estimate!.tempSize, Icons.folder_delete),
              _buildStorageItem(AppLocalizations.of(context)!.oldThumbnails,
                  _estimate!.thumbnailSize, Icons.image),
              _buildStorageItem(AppLocalizations.of(context)!.cacheFiles,
                  _estimate!.cacheSize, Icons.cached),
              _buildStorageItem(AppLocalizations.of(context)!.orphanedFiles,
                  _estimate!.orphanedSize, Icons.delete_sweep),
              Divider(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.totalCleanable,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatBytes(_estimate!.totalEstimatedSize),
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 14.sp,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ] else
              Text(
                AppLocalizations.of(context)!.loadingStorageInformation,
                style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageItem(String label, int size, IconData icon) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Icon(icon, size: 20.sp, color: colorScheme.tertiary),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
            ),
          ),
          Text(
            _formatBytes(size),
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
              color: size > 0 ? colorScheme.primary : colorScheme.tertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualCleanupCard(TextTheme textTheme, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cleaning_services, color: colorScheme.primary),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context)!.manualCleanup,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              AppLocalizations.of(context)!
                  .manuallyCleanUpTemporaryFilesOldThumbnailsExpiredCacheAndOrphanedFiles,
              style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _estimate?.totalEstimatedSize != 0
                    ? _performManualCleanup
                    : null,
                icon: Icon(Icons.delete_sweep, size: 20.sp),
                label: Text(
                  _estimate?.totalEstimatedSize != 0
                      ? '${AppLocalizations.of(context)!.cleanNow} (${_formatBytes(_estimate?.totalEstimatedSize ?? 0)})'
                      : AppLocalizations.of(context)!.nothingToClean,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAutomaticCleanupCard(
      TextTheme textTheme, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule, color: colorScheme.primary),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context)!.automaticCleanup,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              AppLocalizations.of(context)!
                  .automaticDailyCleanupRunsInTheBackgroundToKeepYourStorageOptimized,
              style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.backgroundCleanup,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                ),
                Row(
                  children: [
                    Icon(
                      _backgroundTasksEnabled
                          ? Icons.check_circle
                          : Icons.error,
                      color: _backgroundTasksEnabled
                          ? Colors.green
                          : Colors.orange,
                      size: 20.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _backgroundTasksEnabled
                          ? AppLocalizations.of(context)!.enabled
                          : AppLocalizations.of(context)!.disabled,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        color: _backgroundTasksEnabled
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (!_backgroundTasksEnabled) ...[
              SizedBox(height: 8.h),
              Text(
                AppLocalizations.of(context)!
                    .backgroundTasksMayBeDisabledInDeviceSettingsPleaseEnableBackgroundAppRefreshForAutomaticCleanup,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: colorScheme.tertiary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCleanupCategoriesCard(
      TextTheme textTheme, ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, color: colorScheme.primary),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context)!.cleanupCategories,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _buildCategoryItem(
              AppLocalizations.of(context)!.temporaryFiles,
              AppLocalizations.of(context)!.filesOlderThan24Hours,
              Icons.folder_delete,
              textTheme,
              colorScheme,
            ),
            _buildCategoryItem(
              AppLocalizations.of(context)!.oldThumbnails,
              AppLocalizations.of(context)!.thumbnailsOlderThan30Days,
              Icons.image,
              textTheme,
              colorScheme,
            ),
            _buildCategoryItem(
              AppLocalizations.of(context)!.expiredCache,
              AppLocalizations.of(context)!.networkCacheAndExpiredFiles,
              Icons.cached,
              textTheme,
              colorScheme,
            ),
            _buildCategoryItem(
              AppLocalizations.of(context)!.orphanedFiles,
              AppLocalizations.of(context)!.filesNotReferencedInDatabase,
              Icons.delete_sweep,
              textTheme,
              colorScheme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(
    String title,
    String description,
    IconData icon,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(icon, size: 24.sp, color: colorScheme.primary),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                ),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: colorScheme.tertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastCleanupCard(TextTheme textTheme, ColorScheme colorScheme) {
    final lastCleanup = _lastCleanupStats?['lastCleanup'] as int?;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: colorScheme.primary),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context)!.lastCleanup,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 16.sp),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.lastRun,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                ),
                Text(
                  _formatLastCleanup(lastCleanup),
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
