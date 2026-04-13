import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:chattik/global_widgets/buttons/custom_outline_button.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/contest/dialog/contest_dialog.dart';
import 'package:chattik/screens/dashboard/contest/model/contest_model.dart';
import 'package:chattik/screens/dashboard/contest/service/contest_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../app_data/resources/resource.dart';
import '../provider/contest_profile_provider.dart';

class ContestEventsCard extends ConsumerWidget {
  final ContestWithInstance contestWithInstance;

  const ContestEventsCard({
    super.key,
    required this.contestWithInstance,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final contestPhase = contestWithInstance.getInstancePhase();
    final contestProfile = ref.watch(contestProfileProvider);

    final contest = contestWithInstance.contest;
    final instance = contestWithInstance.instance;

    // Check if minimum participants requirement is met
    final minParticipantsMet =
        instance.participants.length >= contest.minParticipants;

    final hasUserParticipated = contestProfile != null
        ? _hasUserParticipated(
            participants: instance.participants,
            hdid: contestProfile.HDID,
          )
        : false;

    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outline),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                R.images.toffee,
                width: 50.w,
                height: 50.h,
              ),
              SizedBox(width: 15.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            contestWithInstance.displayName,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: contestPhase == ContestPhase.active
                                ? Color(0xff0ED925)
                                : contestPhase == ContestPhase.closed
                                    ? colorScheme.error
                                    : contestPhase == ContestPhase.registering
                                        ? Color(0xff2D9CDB)
                                        : colorScheme.primary,
                            borderRadius: BorderRadius.circular(13.5.r),
                          ),
                          child: Center(
                            child: Text(
                              contestPhase.label,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12.sp,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    SizedBox(height: 13.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.winningPrize,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                          ),
                        ),
                        if (minParticipantsMet)
                          Row(
                            children: [
                              Image.asset(
                                R.images.points,
                                width: 16.w,
                                height: 16.h,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                "${contestPhase == ContestPhase.closed ? instance.actualWinningPrize : (instance.actualWinningPrize ?? contest.calculateActualWinningPrize(instance.participants.length))} ${AppLocalizations.of(context)!.points}",
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            "Based on entries",
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 12.sp,
                              fontStyle: FontStyle.italic,
                              color: colorScheme.outline,
                            ),
                          )
                      ],
                    ),
                    SizedBox(height: 13.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.entryPrice,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                          ),
                        ),
                        Row(
                          children: [
                            Image.asset(
                              R.images.points,
                              width: 16.w,
                              height: 16.h,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              "${contest.entryPrice} ${AppLocalizations.of(context)!.points}",
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
          Divider(
            height: 40.h,
            color: colorScheme.outline,
            thickness: 1,
          ),
          if (contestPhase != ContestPhase.closed) ...[
            if (contestPhase == ContestPhase.active) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.registrationStartTime,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 16.sp,
                    ),
                  ),
                  Text(
                    _formatTimestamp(contestWithInstance.instance.startDate),
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ] else ...[
              if (contestPhase == ContestPhase.registering) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.registrationEnd,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      ),
                    ),
                    Text(
                      _formatTimestamp(contestWithInstance.instance.endDate),
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Result Announe:',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      ),
                    ),
                    Text(
                      _formatTimestamp(
                        Timestamp.fromDate(
                          contestWithInstance.instance.endDate.toDate().add(
                                const Duration(minutes: 5),
                              ),
                        ),
                      ),
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.numberOfEntries,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 16.sp,
                    ),
                  ),
                  Text(
                    _calculateTotalEntries(
                            contestWithInstance.instance.participants)
                        .toString(),
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              // Show prize pool details for closed contests (results announced) or when minParticipants met
              if (contestPhase == ContestPhase.closed ||
                  minParticipantsMet) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.prizePool,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 16.sp,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Show actual prize pool (new system)
                        Text(
                          "${instance.actualPrizePool ?? contest.prizePool} ${AppLocalizations.of(context)!.points}",
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 18.sp,
                            color: colorScheme.primary,
                          ),
                        ),
                        // Show display pool if different (when fee is applied)
                        if (instance.displayPrizePool != null &&
                            instance.displayPrizePool !=
                                instance.actualPrizePool) ...[
                          SizedBox(height: 4.h),
                          Text(
                            'Before fee: ${instance.displayPrizePool}',
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12.sp,
                              color: colorScheme.outline,
                            ),
                          ),
                        ]
                      ],
                    ),
                  ],
                ),
              ],
              if (contestPhase == ContestPhase.registering) ...[
                SizedBox(height: 20.h),
                !hasUserParticipated
                    ? StreamBuilder<UserPointsBalance>(
                        stream: PointsLedgerService.instance.watchBalance(
                            AuthService().getCurrentUser()!.phoneNumber!),
                        builder: (context, snapshot) {
                          final bal = snapshot.data ??
                              const UserPointsBalance(earned: 0, purchased: 0);
                          final total = bal.total;
                          return CustomOutlineButton(
                            buttonText: AppLocalizations.of(context)!.join,
                            onTap: () async {
                              final contestProfileStatus =
                                  await ContestService()
                                      .getContestProfilerStatus();
                              if (contestProfile == null) {
                                ContestDialog(context).showContestProfile(
                                    contestProfile: contestProfile,
                                    contestModel: contestWithInstance);
                              } else if (contestProfileStatus?.toLowerCase() ==
                                  "approved") {
                                ContestDialog(context).enterContest(
                                    ref: ref,
                                    contest: contestWithInstance,
                                    availablePoints: total);
                              } else {
                                final isPending =
                                    contestProfileStatus?.toLowerCase() ==
                                        "pending";
                                CustomSnackBar(context).show(
                                    message: isPending
                                        ? AppLocalizations.of(context)!
                                            .pleaseWaiteYourAccountIsNotApprovedYet
                                        : AppLocalizations.of(context)!
                                            .youHaveBeenBannedPleaseContactCustomerSupport);
                              }
                            },
                          );
                        })
                    : Text(
                        AppLocalizations.of(context)!.participated,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 14.sp,
                          color: colorScheme.primary,
                        ),
                      ),
              ],
            ],
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.startDate,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 16.sp,
                  ),
                ),
                Text(
                  _formatTimestamp(contestWithInstance.instance.startDate),
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.endDate,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 16.sp,
                  ),
                ),
                Text(
                  _formatTimestamp(contest.endDate),
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 18.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    if (instance.winners.isNotEmpty) {
                      ContestDialog(context).showResult(
                        contest: contest,
                        instance: instance,
                      );
                    }
                  },
                  child: Text(
                    instance.winners.isNotEmpty
                        ? AppLocalizations.of(context)!.viewResult
                        : AppLocalizations.of(context)!.noResult,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14.sp,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  // calculate Total entries from the List of participant models
  int _calculateTotalEntries(List<ParticipantModel> participants) {
    return participants.fold(
        0, (total, participant) => total + participant.entries);
  }

  bool _hasUserParticipated({
    required List<ParticipantModel> participants,
    required String hdid,
  }) {
    return participants.any((participant) => participant.HDID == hdid);
  }

  String _formatTimestamp(Timestamp timestamp) {
    final dateTime = timestamp.toDate();
    final formatter = DateFormat('hh:mm a MMM dd, yyyy');
    return formatter.format(dateTime);
  }
}
