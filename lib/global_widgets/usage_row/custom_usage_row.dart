import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app_data/resources/resource.dart';
import '../../screens/auth/provider/user_provider.dart';
import '../../app_data/service/subscription/subscription_enforcer.dart';

class CustomUsageRow extends ConsumerWidget {
  const CustomUsageRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final user = ref.watch(userProvider);
    final enforcer = ref.watch(subscriptionEnforcerProvider);

    // Used values come from subscription usage (defaults to 0 until loaded)
    final int messagesUsed = enforcer.messagesUsed;
    final int totalMinutesUsed = enforcer.totalCallMinutesUsed;
    final int videoMinutesUsed = enforcer.videoMinutesUsed;
    final int audioMinutesUsed = enforcer.audioMinutesUsed;

    // Quotas from current plan - combined minutes for total display
    final int? maxMessages = enforcer.quotas.monthlyMessageLimit;
    final int? maxTotalMinutes = enforcer.quotas.monthlyCallMinutesLimit;

    // Calculate progress ratios
    final double messageUsage = maxMessages == null || maxMessages == 0
        ? 0.0
        : (messagesUsed / maxMessages).clamp(0.0, 1.0);
    final double minutesUsage = maxTotalMinutes == null || maxTotalMinutes == 0
        ? 0.0
        : (totalMinutesUsed / maxTotalMinutes).clamp(0.0, 1.0);

    final latestWarning = enforcer.latestWarning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (latestWarning != null)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: colorScheme.tertiary, size: 18.r),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    latestWarning,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.tertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildUsageBox(
                label: AppLocalizations.of(context)!.messages,
                used: messagesUsed,
                total: maxMessages ?? 0,
                progress: messageUsage,
                colorScheme: colorScheme,
                textTheme: textTheme,
                isUnlimited: maxMessages == null,
              ),
              SizedBox(width: 15.w),
              _buildUsageBox(
                label: AppLocalizations.of(context)!.totalMinutes,
                used: totalMinutesUsed,
                total: maxTotalMinutes ?? 0,
                progress: minutesUsage,
                colorScheme: colorScheme,
                textTheme: textTheme,
                isUnlimited: maxTotalMinutes == null,
                subtitle: '${AppLocalizations.of(context)!.audio} '
                    '${audioMinutesUsed}min\n'
                    '${AppLocalizations.of(context)!.videoCall}: '
                    '${videoMinutesUsed}min',
              ),
              SizedBox(width: 15.w),
              Expanded(
                child: Container(
                  height: 90.h,
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: Border.all(color: colorScheme.primary, width: 2),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ImageIcon(
                        AssetImage(R.images.points2),
                        color: colorScheme.primary,
                        size: 30.r,
                      ),
                      SizedBox(height: 4.h),
                      StreamBuilder(
                          stream: PointsLedgerService.instance.watchBalance(
                              AuthService().getCurrentUser()!.phoneNumber!),
                          builder: (context, snapshot) {
                            final bal = snapshot.data ??
                                const UserPointsBalance(
                                    earned: 0, purchased: 0);
                            return Text(
                              bal.total.toString(),
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 16.sp,
                                color: colorScheme.primary,
                              ),
                            );
                          }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUsageBox({
    required String label,
    required int used,
    required int total,
    required double progress,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    bool isUnlimited = false,
    String? subtitle,
  }) {
    return Expanded(
      child: Stack(
        children: [
          CustomPaint(
            painter: BorderProgressPainter(
              progress: progress,
              progressColor: colorScheme.primary,
              remainingColor: colorScheme.outline,
              strokeWidth: 2,
            ),
            child: SizedBox(
              height: 90.h,
              width: double.infinity,
            ),
          ),
          Container(
            margin: EdgeInsets.all(2),
            height: 86.h,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    used.toString(),
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 16.sp,
                      color: colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    label,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      color: colorScheme.primary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 8.sp,
                      ),
                    ),
                  ] else ...[
                    SizedBox(height: 2.h),
                    Text(
                      isUnlimited ? '∞' : total.toString(),
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 10.sp,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// CustomPainter to draw partial border based on progress
class BorderProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color remainingColor;
  final double strokeWidth;

  BorderProgressPainter({
    required this.progress,
    required this.progressColor,
    required this.remainingColor,
    this.strokeWidth = 2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    paint.color = remainingColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(10)),
      paint,
    );

    // Draw partial progress border
    final path = Path();
    path.addRRect(RRect.fromRectAndRadius(rect, Radius.circular(10)));
    final pathMetrics = path.computeMetrics().toList();

    for (final metric in pathMetrics) {
      final length = metric.length * progress;
      final extractPath = metric.extractPath(0, length);
      paint.color = progressColor;
      canvas.drawPath(extractPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BorderProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.remainingColor != remainingColor;
  }
}
