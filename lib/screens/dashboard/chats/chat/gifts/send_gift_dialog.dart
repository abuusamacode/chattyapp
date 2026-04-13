import 'package:chattik/app_data/service/points/points_ledger_service.dart';
import 'package:chattik/core/logging/app_logger.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/auth/provider/user_provider.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/gifts/provider/gift_category_provider.dart';
import 'package:chattik/screens/dashboard/chats/chat/gifts/service/gift_service.dart';
import 'package:chattik/screens/dashboard/chats/chat/gifts/widgets/gift_card.dart';
import 'package:chattik/screens/payments/points/dialog/points_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../app_data/resources/resource.dart';
import '../../../../drawer/manage_contacts/model/contact_user_model.dart';

class SendGiftDialog {
  final BuildContext context;

  SendGiftDialog(this.context);

  void show({required ContactUserModel contactUser, required WidgetRef ref}) {
    String selectedGiftHeader = "All";
    AppLogger.instance.i("Show Send Gift Dialog");
    final myUser = ref.watch(userProvider);
    // giftCategoriesProvider returns AsyncValue<List<String>>; unwrap it where used
    final categoriesAsync = ref.watch(giftCategoriesProvider);

    // Cache the gifts future once per dialog instance to avoid multiple fetches on rebuilds
    final giftsFuture = GiftService().fetchGifts();

    showDialog(
        context: context,
        builder: (BuildContext context) {
          final colorScheme = Theme.of(context).colorScheme;
          final textTheme = Theme.of(context).textTheme;

          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20.w,
              ),
              child: Material(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12.r),
                child: StatefulBuilder(builder: (context, setDialogState) {
                  // Use setDialogState
                  return Container(
                    // height: 796.h,
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 90.h,
                          padding: EdgeInsets.only(
                            left: 20.w,
                            right: 20.w,
                            top: 25.h,
                            bottom: 15.h,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12.r),
                              topRight: Radius.circular(12.r),
                            ),
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!
                                          .availablePoints,
                                      style: textTheme.bodyMedium
                                          ?.copyWith(fontSize: 14.sp),
                                    ),
                                    Row(
                                      children: [
                                        Image.asset(
                                          R.images.points,
                                          width: 14.w,
                                          height: 14.h,
                                        ),
                                        SizedBox(
                                          width: 8.w,
                                        ),
                                        StreamBuilder<UserPointsBalance>(
                                          stream: PointsLedgerService.instance
                                              .watchBalance(AuthService()
                                                  .getCurrentUser()!
                                                  .phoneNumber!),
                                          builder: (context, snapshot) {
                                            final bal = snapshot.data ??
                                                const UserPointsBalance(
                                                    earned: 0, purchased: 0);
                                            final total = bal.total;
                                            return Text(
                                              "${AppLocalizations.of(context)!.points} $total",
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                      fontSize: 16.sp,
                                                      color: colorScheme
                                                          .primaryFixed),
                                            );
                                          },
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () {
                                    //  Navigator.pop(context);
                                    PointsDialog(context).buyPointsDialog();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20.w,
                                      vertical: 13.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.secondary,
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)!.buyPoints,
                                      style: textTheme.bodyLarge?.copyWith(
                                          fontSize: 16.sp,
                                          color: colorScheme.onSurface),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            left: 20.w,
                          ),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            SizedBox(
                              height: 13.h,
                            ),
                            SizedBox(
                              height: 30.h,
                              child: categoriesAsync.when(
                                data: (categoryList) {
                                  // add "All" to the start of the list if not present
                                  if (!categoryList.contains("All")) {
                                    categoryList.insert(0, "All");
                                  }
                                  return ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: categoryList.length,
                                    itemBuilder: (context, index) {
                                      final label = categoryList[index];
                                      return InkWell(
                                        onTap: () {
                                          setDialogState(() {
                                            selectedGiftHeader = label;
                                          });
                                        },
                                        child: Container(
                                          margin: EdgeInsets.only(
                                            left: 3.w,
                                            right: 3.w,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                            vertical: 6.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: selectedGiftHeader == label
                                                ? colorScheme.primary
                                                : colorScheme
                                                    .secondaryContainer,
                                            borderRadius:
                                                BorderRadius.circular(5.r),
                                          ),
                                          child: Text(
                                            label,
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              fontSize: 14.sp,
                                              color: selectedGiftHeader == label
                                                  ? colorScheme.onSurface
                                                  : colorScheme.tertiary,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                                loading: () => Center(
                                  child: SizedBox(
                                    width: 20.w,
                                    height: 20.h,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                                error: (err, st) => Center(
                                  child: Text(
                                    AppLocalizations.of(context)!.error,
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 15.h,
                            ),
                            FutureBuilder(
                                future:
                                    giftsFuture, // cached future avoids refetching
                                builder: (context, asyncSnapshot) {
                                  if (asyncSnapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return Center(
                                        child: CircularProgressIndicator());
                                  } else if (asyncSnapshot.hasError) {
                                    return Center(
                                        child: Text(
                                            AppLocalizations.of(context)!
                                                .error));
                                  } else if (!asyncSnapshot.hasData ||
                                      asyncSnapshot.data!.isEmpty) {
                                    return Center(
                                        child: Text(
                                            AppLocalizations.of(context)!
                                                .noGiftsAvailable));
                                  }
                                  // Filter gifts based on selected category
                                  final filteredGifts =
                                      selectedGiftHeader == "All"
                                          ? asyncSnapshot.data!
                                          : asyncSnapshot.data!
                                              .where((gift) =>
                                                  gift.category ==
                                                  selectedGiftHeader)
                                              .toList();

                                  return SizedBox(
                                      height: 600.h,
                                      child: filteredGifts.isEmpty
                                          ? Center(
                                              child: Text(
                                                AppLocalizations.of(context)!
                                                    .noGiftsAvailable,
                                                style: textTheme.bodySmall,
                                              ),
                                            )
                                          : GridView.builder(
                                              gridDelegate:
                                                  SliverGridDelegateWithMaxCrossAxisExtent(
                                                mainAxisSpacing: 10.h,
                                                crossAxisSpacing: 10.w,
                                                childAspectRatio: 0.68,
                                                maxCrossAxisExtent: 200.w,
                                              ),
                                              itemCount: filteredGifts.length,
                                              shrinkWrap: true,
                                              scrollDirection: Axis.vertical,
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              itemBuilder: (context, index) {
                                                return GiftCard(
                                                  contactDetails: contactUser,
                                                  userDetails: myUser!,
                                                  giftModel:
                                                      filteredGifts[index],
                                                );
                                              })
                                      // child: GridView.count(
                                      //   padding: EdgeInsets.only(
                                      //     right: 20.w,
                                      //   ),
                                      //   crossAxisCount: 2,
                                      //   // shrinkWrap: true,
                                      //   childAspectRatio: 0.58.w,
                                      //   mainAxisSpacing: 10.h,
                                      //   crossAxisSpacing: 10.w,
                                      //   children: List.generate(
                                      //       asyncSnapshot.data!.length, (index) {
                                      //     return GiftCard(
                                      //       contactDetails: contactUser,
                                      //       userDetails: myUser,
                                      //       giftModel: asyncSnapshot.data![index],
                                      //     );
                                      //   }),
                                      // ),
                                      );
                                }),
                          ]),
                        )
                      ],
                    ),
                  );
                }),
              ),
            ),
          );
        });
  }
}
