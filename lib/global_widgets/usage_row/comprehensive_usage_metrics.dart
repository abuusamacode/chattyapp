import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_data/service/subscription/subscription_enforcer.dart';

class ComprehensiveUsageMetrics extends ConsumerStatefulWidget {
  const ComprehensiveUsageMetrics({super.key});

  @override
  ConsumerState<ComprehensiveUsageMetrics> createState() =>
      _ComprehensiveUsageMetricsState();
}

class _ComprehensiveUsageMetricsState
    extends ConsumerState<ComprehensiveUsageMetrics> {
  bool _communicationExpanded = false;
  bool _storageExpanded = false;
  bool _engagementExpanded = false;
  bool _accountLimitsExpanded = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final enforcer = ref.watch(subscriptionEnforcerProvider);
    final latestWarning = enforcer.latestWarning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Warning banner if exists
        if (latestWarning != null) ...[
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: colorScheme.tertiary, size: 20.r),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    latestWarning,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.tertiary,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
        ],

        // Hero Metrics Section
        _buildHeroMetrics(context, ref, enforcer, colorScheme, textTheme),
        SizedBox(height: 20.h),

        // Communication Section
        _buildCollapsibleSection(
          context: context,
          title: 'Communication',
          icon: Icons.chat_bubble_outline,
          isExpanded: _communicationExpanded,
          onToggle: () {
            setState(() {
              _communicationExpanded = !_communicationExpanded;
            });
          },
          colorScheme: colorScheme,
          textTheme: textTheme,
          child: _buildCommunicationMetrics(
              context, enforcer, colorScheme, textTheme),
        ),
        SizedBox(height: 20.h),

        // Storage & Bandwidth Section
        _buildCollapsibleSection(
          context: context,
          title: 'Storage & Bandwidth',
          icon: Icons.storage_outlined,
          isExpanded: _storageExpanded,
          onToggle: () {
            setState(() {
              _storageExpanded = !_storageExpanded;
            });
          },
          colorScheme: colorScheme,
          textTheme: textTheme,
          child:
              _buildStorageMetrics(context, enforcer, colorScheme, textTheme),
        ),
        SizedBox(height: 20.h),

        // Engagement & Earnings Section
        if (enforcer.quotas.monthlyReferralLimit != null ||
            enforcer.quotas.monthlyEarningsCapUSD != null) ...[
          _buildCollapsibleSection(
            context: context,
            title: 'Engagement & Earnings',
            icon: Icons.insights_outlined,
            isExpanded: _engagementExpanded,
            onToggle: () {
              setState(() {
                _engagementExpanded = !_engagementExpanded;
              });
            },
            colorScheme: colorScheme,
            textTheme: textTheme,
            child: _buildEngagementMetrics(
                context, enforcer, colorScheme, textTheme),
          ),
          SizedBox(height: 20.h),
        ],

        // Account Limits Section
        _buildCollapsibleSection(
          context: context,
          title: 'Account Limits',
          icon: Icons.devices_outlined,
          isExpanded: _accountLimitsExpanded,
          onToggle: () {
            setState(() {
              _accountLimitsExpanded = !_accountLimitsExpanded;
            });
          },
          colorScheme: colorScheme,
          textTheme: textTheme,
          child: _buildAccountLimits(context, enforcer, colorScheme, textTheme),
        ),
      ],
    );
  }

  Widget _buildCollapsibleSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onToggle,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
            child: Row(
              children: [
                Icon(icon, size: 20.r, color: colorScheme.primary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    size: 24.r,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: isExpanded
              ? Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: child,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildHeroMetrics(
    BuildContext context,
    WidgetRef ref,
    EnforcerState enforcer,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildHeroCard(
            context: context,
            title: 'Messages',
            icon: Icons.message_outlined,
            used: enforcer.messagesUsed,
            total: enforcer.quotas.monthlyMessageLimit,
            colorScheme: colorScheme,
            textTheme: textTheme,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildHeroCard(
            context: context,
            title: 'Call Minutes',
            icon: Icons.call_outlined,
            used: enforcer.totalCallMinutesUsed,
            total: enforcer.quotas.monthlyCallMinutesLimit,
            colorScheme: colorScheme,
            textTheme: textTheme,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildHeroCard(
            context: context,
            title: 'Storage',
            icon: Icons.cloud_outlined,
            used: enforcer.storageUsedMB,
            total: enforcer.quotas.storageQuotaMB,
            unit: 'MB',
            colorScheme: colorScheme,
            textTheme: textTheme,
            formatter: _formatStorage,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required int used,
    required int? total,
    String unit = '',
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    String Function(int)? formatter,
  }) {
    final isUnlimited = total == null;
    final progress = isUnlimited ? 0.0 : (used / total).clamp(0.0, 1.0);
    final usageColor = _getUsageColor(progress, colorScheme);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: progress > 0.8
              ? usageColor
              : colorScheme.outline.withOpacity(0.3),
          width: progress > 0.8 ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18.r, color: colorScheme.primary),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11.sp,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            formatter != null ? formatter(used) : used.toString(),
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: usageColor,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Text(
                'of ',
                style: textTheme.bodySmall?.copyWith(fontSize: 10.sp),
              ),
              Text(
                isUnlimited
                    ? '∞'
                    : formatter != null
                        ? formatter(total)
                        : '$total$unit',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          if (!isUnlimited)
            LinearProgressIndicator(
              value: progress,
              backgroundColor: colorScheme.surfaceContainerLow,
              valueColor: AlwaysStoppedAnimation<Color>(usageColor),
              borderRadius: BorderRadius.circular(2.r),
            ),
        ],
      ),
    );
  }

  Widget _buildCommunicationMetrics(
    BuildContext context,
    EnforcerState enforcer,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      children: [
        _buildMetricRow(
          context: context,
          label: 'Messages Sent',
          icon: Icons.send_outlined,
          used: enforcer.messagesUsed,
          total: enforcer.quotas.monthlyMessageLimit,
          colorScheme: colorScheme,
          textTheme: textTheme,
        ),
        SizedBox(height: 10.h),
        _buildMetricRow(
          context: context,
          label: 'Total Call Minutes',
          icon: Icons.phone_in_talk_outlined,
          used: enforcer.totalCallMinutesUsed,
          total: enforcer.quotas.monthlyCallMinutesLimit,
          unit: 'min',
          colorScheme: colorScheme,
          textTheme: textTheme,
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.only(left: 40.w),
          child: Column(
            children: [
              _buildSubMetricRow(
                context: context,
                label: 'Audio Minutes',
                used: enforcer.audioMinutesUsed,
                total: enforcer.quotas.monthlyCallMinutesLimit,
                unit: 'min',
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
              SizedBox(height: 6.h),
              _buildSubMetricRow(
                context: context,
                label: 'Video Minutes',
                used: enforcer.videoMinutesUsed,
                total: enforcer.quotas.videoCallMinutesLimit,
                unit: 'min',
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStorageMetrics(
    BuildContext context,
    EnforcerState enforcer,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      children: [
        _buildMetricRow(
          context: context,
          label: 'Storage Used',
          icon: Icons.storage_outlined,
          used: enforcer.storageUsedMB,
          total: enforcer.quotas.storageQuotaMB,
          colorScheme: colorScheme,
          textTheme: textTheme,
          formatter: _formatStorage,
        ),
        SizedBox(height: 10.h),
        _buildMetricRow(
          context: context,
          label: 'Monthly Downloads',
          icon: Icons.download_outlined,
          used: enforcer.downloadsUsedMB,
          total: enforcer.quotas.monthlyDownloadQuotaMB,
          colorScheme: colorScheme,
          textTheme: textTheme,
          formatter: _formatStorage,
        ),
        SizedBox(height: 10.h),
        _buildInfoRow(
          context: context,
          label: 'Max File Size',
          value: _formatStorage(enforcer.quotas.maxFileSizeMB ?? 0),
          icon: Icons.attach_file_outlined,
          colorScheme: colorScheme,
          textTheme: textTheme,
        ),
      ],
    );
  }

  Widget _buildEngagementMetrics(
    BuildContext context,
    EnforcerState enforcer,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      children: [
        if (enforcer.quotas.monthlyReferralLimit != null) ...[
          _buildMetricRow(
            context: context,
            label: 'Referrals Sent',
            icon: Icons.person_add_outlined,
            used: enforcer.referralsUsed,
            total: enforcer.quotas.monthlyReferralLimit,
            colorScheme: colorScheme,
            textTheme: textTheme,
          ),
          SizedBox(height: 10.h),
        ],
        if (enforcer.quotas.monthlyEarningsCapUSD != null) ...[
          // Show earned points from user_points (not USD earnings)
          // Points earned through referral rewards
          _buildMetricRow(
            context: context,
            label: 'Earned Points',
            icon: Icons.star_outline,
            used: enforcer.earningsThisMonth.round(),
            total: null, // Points don't have a hard limit
            unit: ' Points',
            colorScheme: colorScheme,
            textTheme: textTheme,
          ),
          SizedBox(height: 10.h),
          _buildMetricRow(
            context: context,
            label: 'Withdrawals This Month',
            icon: Icons.account_balance_outlined,
            used: enforcer.withdrawalsThisMonth,
            total: enforcer.quotas.withdrawalMaxFrequencyPerMonth,
            colorScheme: colorScheme,
            textTheme: textTheme,
          ),
        ],
      ],
    );
  }

  Widget _buildAccountLimits(
    BuildContext context,
    EnforcerState enforcer,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      children: [
        _buildInfoRow(
          context: context,
          label: 'Devices Allowed',
          value: enforcer.quotas.devicesAllowed == null
              ? '∞'
              : enforcer.quotas.devicesAllowed.toString(),
          icon: Icons.devices_outlined,
          colorScheme: colorScheme,
          textTheme: textTheme,
        ),
      ],
    );
  }

  Widget _buildMetricRow({
    required BuildContext context,
    required String label,
    required IconData icon,
    required int used,
    required int? total,
    String unit = '',
    String prefix = '',
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    String Function(int)? formatter,
  }) {
    final isUnlimited = total == null;
    final progress = isUnlimited ? 0.0 : (used / total).clamp(0.0, 1.0);
    final usageColor = _getUsageColor(progress, colorScheme);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: colorScheme.outline.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20.r),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '$prefix${formatter != null ? formatter(used) : used}$unit',
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: usageColor,
                ),
              ),
              Text(
                ' / ',
                style: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
              ),
              Text(
                isUnlimited
                    ? '∞'
                    : '$prefix${formatter != null ? formatter(total) : total}$unit',
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
          if (!isUnlimited) ...[
            SizedBox(height: 8.h),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: colorScheme.surfaceContainerLow,
              valueColor: AlwaysStoppedAnimation<Color>(usageColor),
              borderRadius: BorderRadius.circular(2.r),
            ),
            SizedBox(height: 4.h),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 11.sp,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubMetricRow({
    required BuildContext context,
    required String label,
    required int used,
    required int? total,
    String unit = '',
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 20.h,
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.3),
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13.sp,
            ),
          ),
        ),
        Text(
          '$used$unit',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.r, color: colorScheme.primary),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getUsageColor(double progress, ColorScheme colorScheme) {
    if (progress < 0.7) {
      return colorScheme.primary;
    } else if (progress < 0.9) {
      return Colors.amber.shade700;
    } else {
      return colorScheme.error;
    }
  }

  String _formatStorage(int mb) {
    if (mb >= 1024) {
      final gb = mb / 1024;
      return '${gb.toStringAsFixed(gb >= 10 ? 0 : 1)} GB';
    }
    return '$mb MB';
  }
}
