import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/global_widgets/empty_flow/empty_icon_text.dart';
import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/global_widgets/popup_menu/custom_popup_menu.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/dashboard/contest/provider/contest_filter_notifier.dart';
import 'package:chattik/screens/dashboard/contest/provider/contest_stream_provider.dart';
import 'package:chattik/screens/dashboard/contest/service/contest_service.dart';
import 'package:chattik/screens/dashboard/contest/widgets/contest_events_card.dart';

import 'package:chattik/screens/dashboard/contest/widgets/create_test_contest_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app_data/resources/resource.dart';
import '../../../app_data/service/analytics/analytics_integration_helper.dart';
import 'model/contest_model.dart';

class ContestScreen extends ConsumerStatefulWidget {
  const ContestScreen({super.key});

  @override
  ConsumerState<ContestScreen> createState() => _ContestScreenState();
}

class _ContestScreenState extends ConsumerState<ContestScreen> {
  bool _openSearch = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Track screen view for Contest
    try {
      AnalyticsIntegrationHelper.trackScreenView(
        'ContestScreen',
        screenClass: 'ContestScreen',
      );
    } catch (e, st) {
      AppLogger.instance.w('Failed to track ContestScreen view',
          {'error': e.toString(), 'stack': st.toString()});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedContest = ref.watch(selectedContestFilterNotifier);
    final selectedContestType = ref.watch(selectedContestTypeNotifier);

    // Use instance-based streams for upcoming contests
    // Use completed instances stream for previous results
    // Helper to merge multiple AsyncValue<List<ContestWithInstance>> into one
    AsyncValue<List<ContestWithInstance>> mergeLists(
        List<AsyncValue<List<ContestWithInstance>>> values) {
      if (values.any((v) => v.isLoading)) return const AsyncValue.loading();
      final firstError = values.firstWhere((v) => v.hasError,
          orElse: () => const AsyncValue.data([]));
      if (firstError.hasError) {
        final Object errObj = firstError.error ?? 'Unknown error';
        final StackTrace errSt = firstError.stackTrace ?? StackTrace.current;
        return AsyncValue.error(errObj, errSt);
      }
      final merged = <ContestWithInstance>[];
      for (final v in values) {
        merged.addAll(v.asData?.value ?? []);
      }
      return AsyncValue.data(merged);
    }

    // Watch providers based on selectedContestType. If 'All' is chosen, watch all types and merge.
    late final AsyncValue<List<ContestWithInstance>> currentAsync;
    late final AsyncValue<List<ContestWithInstance>> completedAsync;
    final typeLower = selectedContestType.toLowerCase();
    if (selectedContestType == 'All' || typeLower == 'all') {
      final currentDaily = ref.watch(currentInstancesStreamProvider('daily'));
      final currentWeekly = ref.watch(currentInstancesStreamProvider('weekly'));
      final currentMonthly =
          ref.watch(currentInstancesStreamProvider('monthly'));
      currentAsync = mergeLists([currentDaily, currentWeekly, currentMonthly]);

      final completedDaily =
          ref.watch(completedInstancesStreamProvider('daily'));
      final completedWeekly =
          ref.watch(completedInstancesStreamProvider('weekly'));
      final completedMonthly =
          ref.watch(completedInstancesStreamProvider('monthly'));
      completedAsync =
          mergeLists([completedDaily, completedWeekly, completedMonthly]);
    } else {
      currentAsync = ref.watch(currentInstancesStreamProvider(typeLower));
      completedAsync = ref.watch(completedInstancesStreamProvider(typeLower));
    }

    // If user selects "Previous Results" show completed, if "Upcoming" show current,
    // otherwise for "All" (or other) merge both lists into a single AsyncValue.
    final AsyncValue<List<ContestWithInstance>> contestAsync;
    if (selectedContest == AppLocalizations.of(context)!.previousResults) {
      contestAsync = completedAsync;
    } else if (selectedContest == AppLocalizations.of(context)!.upcoming) {
      contestAsync = currentAsync;
    } else {
      // Merge logic for 'All' selection: handle loading/error states conservatively.
      if (currentAsync.isLoading || completedAsync.isLoading) {
        contestAsync = const AsyncValue.loading();
      } else if (currentAsync.hasError || completedAsync.hasError) {
        final Object errObj = (currentAsync.hasError
                ? currentAsync.error
                : completedAsync.error) ??
            'Unknown error';
        final StackTrace errSt = (currentAsync.hasError
                ? currentAsync.stackTrace
                : completedAsync.stackTrace) ??
            StackTrace.current;
        contestAsync = AsyncValue.error(errObj, errSt);
      } else {
        final currentList = currentAsync.asData?.value ?? [];
        final completedList = completedAsync.asData?.value ?? [];
        contestAsync = AsyncValue.data([...currentList, ...completedList]);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.contest,
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 20.sp,
          ),
        ),
        actions: [
          if (kDebugMode)
            IconButton(
              icon: Icon(Icons.bug_report),
              onPressed: () async {
                // Debug button to check contest data
                await ContestService().debugContestData();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Check logs for debug info')),
                );
              },
            ),
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              setState(() {
                _searchController.clear();
                _openSearch = !_openSearch;
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            if (_openSearch) ...[
              SizedBox(
                height: 5.h,
              ),
              CustomFormField(
                hintText: AppLocalizations.of(context)!.searchContest,
                showSuffixIcon: true,
                autofocus: true,
                controller: _searchController,
                onChanged: (value) {
                  setState(() {});
                },
              ),
              SizedBox(
                height: 5.h,
              ),
            ],
            SizedBox(
              height: 15.h,
            ),
            Row(
              spacing: 10.w,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _buildHeaderTile(
                    context: context,
                    title: 'All',
                    isSelected: selectedContest == 'All',
                    onTap: () {
                      ref.read(selectedContestFilterNotifier.notifier).state =
                          'All';
                    }),

                _buildHeaderTile(
                    context: context,
                    title: AppLocalizations.of(context)!.upcoming,
                    isSelected: selectedContest ==
                        AppLocalizations.of(context)!.upcoming,
                    onTap: () {
                      ref.read(selectedContestFilterNotifier.notifier).state =
                          AppLocalizations.of(context)!.upcoming;
                    }),
                _buildHeaderTile(
                    context: context,
                    title: AppLocalizations.of(context)!.previousResults,
                    isSelected: selectedContest ==
                        AppLocalizations.of(context)!.previousResults,
                    onTap: () {
                      ref.read(selectedContestFilterNotifier.notifier).state =
                          AppLocalizations.of(context)!.previousResults;
                    }),
                // _buildHeaderTile(
                //     context: context,
                //     title: "Rankings",
                //     isSelected: selectedContest == "Rankings",
                //     onTap: () {
                //       ref.read(selectedContestFilterNotifier.notifier).state =
                //           "Rankings";
                //     }),
              ],
            ),
            SizedBox(
              height: 10.h,
            ),
            if (selectedContest != AppLocalizations.of(context)!.rankings) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedContest == AppLocalizations.of(context)!.upcoming
                        ? AppLocalizations.of(context)!.upcomingEvents
                        : selectedContest ==
                                AppLocalizations.of(context)!.previousResults
                            ? AppLocalizations.of(context)!.previousResults
                            : selectedContest,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 18.sp,
                    ),
                  ),
                  CustomPopupMenu(
                      onSelected: (value) {
                        ref.read(selectedContestTypeNotifier.notifier).state =
                            value;
                      },
                      icon: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 7.h, horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: Row(
                          children: [
                            Text(
                              selectedContestType,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14.sp,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Icon(
                              Icons.expand_more,
                              color: colorScheme.onSurface,
                              size: 20.sp,
                            ),
                          ],
                        ),
                      ),
                      choices: [
                        "All",
                        "Daily",
                        "Weekly",
                        "Monthly",
                      ])
                ],
              ),
              SizedBox(
                height: 15.h,
              ),
              Expanded(
                child: contestAsync.when(
                    data: (contestInstances) {
                      List<ContestWithInstance> filteredContests =
                          contestInstances.where((contestInstance) {
                        final contestPhase = contestInstance.getInstancePhase();
                        bool matchesContestPhase = false;

                        if (selectedContest ==
                            AppLocalizations.of(context)!.upcoming) {
                          matchesContestPhase =
                              contestPhase != ContestPhase.closed;
                        } else if (selectedContest ==
                            AppLocalizations.of(context)!.previousResults) {
                          matchesContestPhase =
                              contestPhase == ContestPhase.closed;
                        } else {
                          matchesContestPhase = true;
                        }

                        // Apply search filter only if _openSearch is true and _searchController is not empty
                        bool matchesSearch = false;
                        if (_openSearch &&
                            _searchController.text.trim().isNotEmpty) {
                          matchesSearch = contestInstance.contest.contestName
                              .toLowerCase()
                              .contains(
                                  _searchController.text.trim().toLowerCase());
                        } else {
                          matchesSearch = true;
                        }

                        return matchesContestPhase && matchesSearch;
                      }).toList();

                      if (filteredContests.isEmpty) {
                        if (selectedContest ==
                            AppLocalizations.of(context)!.previousResults) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              EmptyIconText(
                                icon: R.images.emptyResultIcon,
                                text: AppLocalizations.of(context)!
                                    .noPreviousResultsFound,
                              ),
                            ],
                          );
                        } else {
                          return Center(
                            child: Text(
                              AppLocalizations.of(context)!.noContestFound,
                              style: textTheme.bodyMedium
                                  ?.copyWith(fontSize: 16.sp),
                            ),
                          );
                        }
                      }

                      return ListView.builder(
                        itemCount: filteredContests.length,
                        padding: EdgeInsets.only(bottom: 25.h),
                        itemBuilder: (context, index) {
                          final contestWithInstance = filteredContests[index];
                          return ContestEventsCard(
                            contestWithInstance: contestWithInstance,
                          );
                        },
                      );
                    },
                    loading: () => Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) {
                      print(error);
                      return Center(
                          child: Text(AppLocalizations.of(context)!.error));
                    }),
              )
            ],
          ],
        ),
      ),
      floatingActionButton: kDebugMode
          ? FloatingActionButton.extended(
              onPressed: () => CreateTestContestDialog.show(context),
              icon: const Icon(Icons.science),
              label: const Text('Test Contest'),
            )
          : null,
    );
  }

  Widget _buildHeaderTile(
      {required BuildContext context,
      required String title,
      required bool isSelected,
      required Function()? onTap}) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
        decoration: BoxDecoration(
          color:
              isSelected ? colorScheme.primary : colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Center(
          child: Text(
            title,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.sp,
              color: isSelected ? colorScheme.onSurface : colorScheme.tertiary,
            ),
          ),
        ),
      ),
    );
  }
}
