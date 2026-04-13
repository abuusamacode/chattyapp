import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../global_widgets/buttons/custom_back_button.dart';
import '../../../global_widgets/buttons/custom_main_button.dart';
import '../../../global_widgets/snack_bar/custom_snack_bar.dart';
import '../../../global_widgets/status/user_status_indicator.dart';
import '../../../app_data/model/user_visibility_status.dart';
import '../../../app_data/provider/user_visibility_provider.dart';
import 'widgets/status_selection_tile.dart';
import 'widgets/per_list_visibility_config.dart';

class UserVisibilityStatusScreen extends ConsumerStatefulWidget {
  const UserVisibilityStatusScreen({super.key});

  @override
  ConsumerState<UserVisibilityStatusScreen> createState() =>
      _UserVisibilityStatusScreenState();
}

class _UserVisibilityStatusScreenState
    extends ConsumerState<UserVisibilityStatusScreen> {
  VisibilityStatus? _selectedStatus;
  List<String> _selectedContactLists = [];
  bool _isLoading = false;
  bool _usePerListMode = false; // Toggle between global and per-list mode

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCurrentSettings();
    });
  }

  void _initializeCurrentSettings() {
    final visibilityState = ref.read(userVisibilityProvider);
    setState(() {
      _selectedStatus = visibilityState.visibilityModel.currentStatus;
      _selectedContactLists =
          List.from(visibilityState.visibilityModel.selectedContactLists);

      // Auto-detect if user is in per-list mode
      _usePerListMode = _isUsingPerListMode(visibilityState.visibilityModel);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final visibilityState = ref.watch(userVisibilityProvider);

    // Listen to errors
    ref.listen(userVisibilityProvider, (previous, current) {
      if (current.error != null) {
        CustomSnackBar(context).show(
          message: current.error!,
          isError: true,
        );
        ref.read(userVisibilityProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: CustomBackButton(),
        title: Text(
          AppLocalizations.of(context)!.visibilityStatus,
          style: textTheme.bodyLarge?.copyWith(fontSize: 20.sp),
        ),
      ),
      body: visibilityState.isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),

                  // Current Status Display
                  _buildCurrentStatusSection(),

                  SizedBox(height: 30.h),

                  // Mode Selection (Global vs Per-List)
                  _buildModeSelectionSection(),

                  SizedBox(height: 30.h),

                  // Content based on selected mode
                  if (_usePerListMode)
                    PerListVisibilityConfig()
                  else
                    _buildGlobalModeContent(),

                  SizedBox(height: 20.h),
                ],
              ),
            ),
    );
  }

  Widget _buildCurrentStatusSection() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final visibilityState = ref.watch(userVisibilityProvider);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.visibility, color: colorScheme.primary, size: 24.sp),
              SizedBox(width: 12.w),
              Text(
                AppLocalizations.of(context)!.currentStatus,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Check if user is in per-list mode (has different statuses per list)
          if (_isUsingPerListMode(visibilityState.visibilityModel))
            _buildPerListStatusSummary(visibilityState, textTheme, colorScheme)
          else
            _buildGlobalStatusSummary(visibilityState, textTheme, colorScheme),

          SizedBox(height: 8.h),
          Text(
            '${AppLocalizations.of(context)!.lastUpdated}: ${_formatDateTime(visibilityState.visibilityModel.lastUpdated)}',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 10.sp,
              color: colorScheme.tertiaryFixedDim,
            ),
          ),
        ],
      ),
    );
  }

  bool _isUsingPerListMode(UserVisibilityModel model) {
    // Check if there are different statuses across contact lists
    if (model.contactListVisibility.isEmpty) return false;

    final statuses = model.contactListVisibility.values.toSet();
    return statuses.length > 1; // Multiple different statuses = per-list mode
  }

  Widget _buildGlobalStatusSummary(
    UserVisibilityState visibilityState,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UserStatusIndicator(
          status: visibilityState.visibilityModel.currentStatus,
          size: 16.sp,
          showText: true,
          textStyle: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
        ),
        if (visibilityState
            .visibilityModel.selectedContactLists.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Text(
            '${AppLocalizations.of(context)!.visibleTo}: ${visibilityState.visibilityModel.selectedContactLists.join(', ')}',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              color: colorScheme.tertiaryFixedDim,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPerListStatusSummary(
    UserVisibilityState visibilityState,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    final contactListVisibility =
        visibilityState.visibilityModel.contactListVisibility;

    if (contactListVisibility.isEmpty) {
      return Text(
        'No visibility settings configured',
        style: textTheme.bodySmall?.copyWith(
          fontSize: 12.sp,
          color: colorScheme.tertiaryFixedDim,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Per-List Status Mode',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: colorScheme.primary,
          ),
        ),
        SizedBox(height: 12.h),
        ...contactListVisibility.entries.map((entry) {
          final listName = entry.key;
          final status = entry.value;

          return Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: status.statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    listName,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  status.displayName,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11.sp,
                    color: colorScheme.tertiaryFixedDim,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildModeSelectionSection() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Visibility Mode',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 16.h),
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Column(
            children: [
              _buildModeSelectionTile(
                title: 'Global Status',
                description: 'Set one visibility status for all contact lists',
                icon: Icons.public,
                isSelected: !_usePerListMode,
                onTap: () => setState(() => _usePerListMode = false),
              ),
              Divider(height: 1, color: colorScheme.outline),
              _buildModeSelectionTile(
                title: 'Per-List Status',
                description: 'Set different visibility for each contact list',
                icon: Icons.list_alt,
                isSelected: _usePerListMode,
                onTap: () => setState(() => _usePerListMode = true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelectionTile({
    required String title,
    required String description,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? colorScheme.primary : colorScheme.outline,
                  width: 2.w,
                ),
                color: isSelected ? colorScheme.primary : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      size: 14.sp,
                      color: colorScheme.onPrimary,
                    )
                  : null,
            ),
            SizedBox(width: 12.w),
            Icon(
              icon,
              size: 24.sp,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlobalModeContent() {
    return Column(
      children: [
        _buildStatusSelectionSection(),
        SizedBox(height: 40.h),
        _buildApplyButton(),
      ],
    );
  }

  Widget _buildStatusSelectionSection() {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.selectStatus,
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 16.h),
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Column(
            children: [
              StatusSelectionTile(
                status: VisibilityStatus.systemGenerated,
                description: AppLocalizations.of(context)!
                    .automaticallyUpdatesBasedOnYourActivity,
                isSelected: _selectedStatus == VisibilityStatus.systemGenerated,
                onTap: () => setState(
                    () => _selectedStatus = VisibilityStatus.systemGenerated),
              ),
              Divider(height: 1, color: colorScheme.outline),
              StatusSelectionTile(
                status: VisibilityStatus.doNotDisturb,
                description:
                    AppLocalizations.of(context)!.othersWillSeeYouAsBusy,
                isSelected: _selectedStatus == VisibilityStatus.doNotDisturb,
                onTap: () => setState(
                    () => _selectedStatus = VisibilityStatus.doNotDisturb),
              ),
              Divider(height: 1, color: colorScheme.outline),
              StatusSelectionTile(
                status: VisibilityStatus.invisible,
                description:
                    AppLocalizations.of(context)!.othersWillSeeYouAsOffline,
                isSelected: _selectedStatus == VisibilityStatus.invisible,
                onTap: () => setState(
                    () => _selectedStatus = VisibilityStatus.invisible),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildApplyButton() {
    final hasChanges = _hasChanges();

    return CustomMainButton(
      buttonText: AppLocalizations.of(context)!.applyStatus,
      onPressed: hasChanges && !_isLoading ? _applyStatusChanges : null,
    );
  }

  bool _hasChanges() {
    final visibilityState = ref.read(userVisibilityProvider);
    final currentStatus = visibilityState.visibilityModel.currentStatus;
    final currentLists = visibilityState.visibilityModel.selectedContactLists;

    return _selectedStatus != currentStatus ||
        !_listsEqual(_selectedContactLists, currentLists);
  }

  bool _listsEqual(List<String> list1, List<String> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (!list2.contains(list1[i])) return false;
    }
    return true;
  }

  Future<void> _applyStatusChanges() async {
    if (_selectedStatus == null) return;

    setState(() => _isLoading = true);
    LoadingIndicatorDialog(context).show();

    try {
      final selectedLists = _selectedStatus == VisibilityStatus.systemGenerated
          ? ['My Contacts'] // Default for system generated
          : _selectedContactLists;

      await ref.read(userVisibilityProvider.notifier).updateVisibilityStatus(
            status: _selectedStatus!,
            selectedContactLists: selectedLists,
            context: context,
          );

      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.statusUpdatedSuccessfully,
        isError: false,
      );

      Navigator.pop(context);
    } catch (e) {
      LoadingIndicatorDialog(context).hide();
      CustomSnackBar(context).show(
        message: AppLocalizations.of(context)!.failedToUpdateStatus,
        isError: true,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return AppLocalizations.of(context)!.justNow;
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} ${AppLocalizations.of(context)!.minutesAgo}';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} ${AppLocalizations.of(context)!.hoursAgo}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
