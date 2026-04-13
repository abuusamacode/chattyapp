import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:chattik/app_data/service/referral/referral_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:intl/intl.dart';

/// Provider for referral stats
final referralStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final service = ReferralService();
  return await service.getReferralStats();
});

/// Referral Dashboard Screen
/// Shows user's referral code, link, earnings, and list of referred users
class ReferralDashboardScreen extends ConsumerStatefulWidget {
  const ReferralDashboardScreen({super.key});

  @override
  ConsumerState<ReferralDashboardScreen> createState() =>
      _ReferralDashboardScreenState();
}

class _ReferralDashboardScreenState
    extends ConsumerState<ReferralDashboardScreen> {
  final _logger = AppLogger.instance;
  String? _referralCode;
  String? _referralLink;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _generateCodeIfNeeded();
  }

  Future<void> _generateCodeIfNeeded() async {
    setState(() => _isGenerating = true);
    try {
      final result = await ReferralService().getOrCreateReferralCode();
      if (result['success'] == true) {
        setState(() {
          _referralCode = result['referralCode'] as String?;
          _referralLink = result['referralLink'] as String?;
        });
      }
    } catch (e) {
      _logger.e('Error generating referral code: $e');
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  void _copyCode() {
    if (_referralCode != null) {
      Clipboard.setData(ClipboardData(text: _referralCode!));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.referralCodeCopied),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _shareLink() {
    if (_referralLink != null) {
      Share.share(
        'Join me on Chattick - secure, private messaging! '
        'Use my referral code: $_referralCode \n\nDirect link: $_referralLink',
        subject: 'Join Chattick',
        sharePositionOrigin: Rect.fromLTWH(0, 0, 100, 100),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(referralStatsProvider);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          color: colorScheme.tertiary,
        ),
        title: Text(AppLocalizations.of(context)!.referralProgram,
            style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp)),
        actions: [
          IconButton(
            color: colorScheme.tertiary,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(referralStatsProvider);
              _generateCodeIfNeeded();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(referralStatsProvider);
          await _generateCodeIfNeeded();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Referral Code Card
              _buildReferralCodeCard(),
              SizedBox(height: 20.h),

              // Earnings Summary
              statsAsync.when(
                data: (stats) => _buildEarningsSummary(stats),
                loading: () => _buildLoadingCard(),
                error: (error, stack) => _buildErrorCard(error.toString()),
              ),
              SizedBox(height: 20.h),

              // How it Works
              _buildHowItWorks(),
              SizedBox(height: 20.h),

              // Referrals List
              statsAsync.when(
                data: (stats) => _buildReferralsList(stats),
                loading: () => _buildLoadingCard(),
                error: (error, stack) => Container(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReferralCodeCard() {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colorScheme.primary, colorScheme.secondary],
          ),
        ),
        child: _isGenerating
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : Column(
                children: [
                  Icon(Icons.card_giftcard,
                      size: 48.sp, color: colorScheme.tertiary),
                  SizedBox(height: 12.h),
                  Text(
                    AppLocalizations.of(context)!.yourReferralCode,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 16.sp,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(_referralCode ?? AppLocalizations.of(context)!.loading,
                      style: textTheme.bodyLarge
                          ?.copyWith(fontSize: 32.sp, letterSpacing: 1.5)),
                  SizedBox(height: 20.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _copyCode,
                        icon: Icon(Icons.copy, color: colorScheme.primary),
                        label: Text(AppLocalizations.of(context)!.copyCode,
                            style: TextStyle(color: colorScheme.primary)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: colorScheme.primary,
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _shareLink,
                        icon: Icon(Icons.share, color: colorScheme.secondary),
                        label: Text(AppLocalizations.of(context)!.shareLink,
                            style: TextStyle(color: colorScheme.secondary)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: colorScheme.secondary,
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildEarningsSummary(Map<String, dynamic> stats) {
    final totalPointsEarned =
        (stats['totalPointsEarned'] as num?)?.toDouble() ?? 0.0;
    final referralCount = stats['referralCount'] as int? ?? 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              icon: Icons.stars,
              label: AppLocalizations.of(context)!.totalEarnings,
              value: totalPointsEarned.toStringAsFixed(0),
              color: Colors.amber,
            ),
            Container(
              height: 40.h,
              width: 1,
              color: Colors.grey.shade300,
            ),
            _buildStatItem(
              icon: Icons.people,
              label: AppLocalizations.of(context)!.referrals,
              value: '$referralCount',
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(icon, color: color, size: 32.sp),
        SizedBox(height: 8.h),
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
        ),
        SizedBox(height: 4.h),
        Text(value,
            style: textTheme.bodyMedium
                ?.copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildHowItWorks() {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.howItWorks,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 18.sp,
                )),
            SizedBox(height: 12.h),
            _buildStep(
              number: '1',
              title: AppLocalizations.of(context)!.shareYourLink,
              description: AppLocalizations.of(context)!
                  .sendYourUniqueReferralLinkToFriends,
            ),
            _buildStep(
              number: '2',
              title: AppLocalizations.of(context)!.theySignUp,
              description: AppLocalizations.of(context)!
                  .yourFriendsDownloadAndRegisterUsingYourLink,
            ),
            _buildStep(
              number: '3',
              title: AppLocalizations.of(context)!.earnRewards,
              description: AppLocalizations.of(context)!
                  .getPointsRewardedWheneverYourFriendsSubscribeRenewSubscription,
            ),
            _buildStep(
              number: '4',
              title: AppLocalizations.of(context)!.earnRewards,
              description: AppLocalizations.of(context)!
                  .usePointsForInAppPurchasesContestsParticipationOrWithdrawal,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep({
    required String number,
    required String title,
    required String description,
  }) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(number,
                  style: textTheme.bodyLarge?.copyWith(
                    fontSize: 16.sp,
                  )),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferralsList(Map<String, dynamic> stats) {
    final referrals = stats['referrals'] as List<dynamic>? ?? [];
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    if (referrals.isEmpty) {
      return Card(
        elevation: 2,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        child: Padding(
          padding: EdgeInsets.all(32.w),
          child: Column(
            children: [
              Icon(
                Icons.people_outline,
                size: 64.sp,
                color: Colors.grey.shade400,
              ),
              SizedBox(height: 16.h),
              Text(AppLocalizations.of(context)!.noReferralsYet,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 20.sp,
                  )),
              SizedBox(height: 8.h),
              Text(
                  AppLocalizations.of(context)!
                      .shareYourReferralLinkToStartEarning,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 14.sp,
                    color: Colors.grey.shade600,
                  )),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              AppLocalizations.of(context)!.yourReferrals,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: referrals.length,
            separatorBuilder: (_, __) => Divider(height: 1.h),
            itemBuilder: (context, index) {
              final referral = _castToStringDynamic(referrals[index] as Map);
              return _buildReferralItem(referral);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReferralItem(Map<String, dynamic> referral) {
    final inviteeUsername = referral['inviteeUsername'] as String? ?? 'Unknown';
    final pointsEarned = (referral['pointsEarned'] as num?)?.toDouble() ?? 0.0;

    // Handle Firestore Timestamp object: {_seconds: X, _nanoseconds: Y}
    int? createdAtMs;
    final createdAtValue = referral['createdAt'];
    if (createdAtValue is int) {
      createdAtMs = createdAtValue;
    } else if (createdAtValue is Map) {
      final seconds = createdAtValue['_seconds'] as int?;
      if (seconds != null) {
        createdAtMs = seconds * 1000;
      }
    }

    final purchaseType = referral['purchaseType'] as String? ?? 'unknown';
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    String formattedDate = AppLocalizations.of(context)!.unknownDate;
    if (createdAtMs != null) {
      final date = DateTime.fromMillisecondsSinceEpoch(createdAtMs);
      formattedDate = DateFormat('MMM d, yyyy').format(date);
    }

    // Format purchase type for display
    String displayPurchaseType = purchaseType;
    if (purchaseType.startsWith('subscription_')) {
      displayPurchaseType =
          purchaseType.replaceFirst('subscription_', '').toUpperCase();
    } else if (purchaseType == 'purchase_points') {
      displayPurchaseType = 'Points';
    }

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorScheme.primary.withOpacity(0.1),
        child: Text(
          inviteeUsername.substring(0, 1).toUpperCase(),
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        inviteeUsername,
        style: textTheme.bodyMedium?.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        '${AppLocalizations.of(context)!.joined}: $formattedDate',
        style: TextStyle(
          fontSize: 12.sp,
          color: Colors.grey.shade600,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '+${pointsEarned.toStringAsFixed(0)}',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
            ),
          ),
          Text(
            'points',
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 64.sp, color: Colors.red.shade300),
            SizedBox(height: 16.h),
            Text(
              AppLocalizations.of(context)!.failedToLoadStats,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Convert Map<Object?, Object?> to Map<String, dynamic>
  /// This is needed because Firebase responses come as Map<Object?, Object?>
  Map<String, dynamic> _castToStringDynamic(Map map) {
    final result = <String, dynamic>{};
    map.forEach((key, value) {
      result[key.toString()] = value;
    });
    return result;
  }
}
