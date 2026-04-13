import 'package:chattik/global_widgets/dialog_box/custom_dialog_box.dart';
import 'package:chattik/global_widgets/loading_indicator/loading_indicator_dialog.dart';
import 'package:chattik/global_widgets/snack_bar/custom_snack_bar.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/payments/points/service/points_service.dart';
import 'package:chattik/screens/payments/points/widgets/points_plan_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:chattik/core/logging/app_logger.dart';

import '../../../../app_data/resources/resource.dart';
import '../../../../global_widgets/dialog_box/Image_button_dialog.dart';
import '../../../../app_data/service/subscription/revenuecat_provider.dart';
import '../model/points_plan_model.dart';

class PointsDialog {
  final BuildContext context;

  PointsDialog(this.context);

  void buyPointsDialog({Function()? onSuccess}) {
    CustomDialogBox(context).show(
      height: 510,
      title: AppLocalizations.of(context)!.buyPoints,
      child: Consumer(
        builder: (context, ref, _) {
          final rc = ref.watch(revenueCatProvider);
          return rc.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, st) => Center(
              child: Text(
                AppLocalizations.of(context)!
                    .unableToLoadPointsPleaseTryAgainLater,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            data: (state) {
              // Take only consumable packages from offerings.
              final packages = state.consumablePackages;

              // Map to displayable models, skipping items we can't parse points from.
              final models = <({PointsPlanModel model, Package pkg})>[];
              for (final pkg in packages) {
                final sp = pkg.storeProduct;
                final pts = _parsePoints(sp);
                if (pts == null || pts <= 0) continue;
                // Use numeric points as internal planName key for matching.
                final planKey = pts.toString();
                final displayName =
                    '$pts ${AppLocalizations.of(context)!.points}';
                final m = PointsPlanModel(
                  planName: planKey,
                  points: pts,
                  price: sp.price.toDouble(),
                  priceLabel: sp.priceString, // localized
                  displayName: displayName,
                );
                AppLogger.instance.d('Points pack mapped', {
                  'productId': sp.identifier,
                  'planKey': planKey,
                  'points': pts,
                  'priceLabel': sp.priceString,
                });
                models.add((model: m, pkg: pkg));
              }

              if (models.isEmpty) {
                return Center(
                  child: Text(
                    AppLocalizations.of(context)!.noPointsPackagesAvailable,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                );
              }

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: models.length,
                itemBuilder: (BuildContext context, int index) {
                  final item = models[index];
                  return PointsPlanCard(
                    pointsPlan: item.model,
                    buyNow: () {
                      _showPaymentDialog(
                        onSuccess: onSuccess,
                        pointsToAdd: item.model.points,
                        planName: item.model.planName, // numeric key
                        priceLabel: item.model.priceLabel,
                        displayName: item.model.displayName,
                        widgetRef: ref,
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showPaymentDialog({
    required int pointsToAdd,
    required String planName,
    required Function()? onSuccess,
    required String priceLabel,
    required String displayName,
    WidgetRef? widgetRef,
  }) {
    ImageButtonDialog(context).show(
        text:
            "${AppLocalizations.of(context)!.purchase} $displayName ${AppLocalizations.of(context)!.tfor}$priceLabel?",
        image: R.images.time,
        buttonText: AppLocalizations.of(context)!.confirm,
        onPressed: () async {
          LoadingIndicatorDialog(context).show();
          await PointsService().addPoints(
              pointsToAdd: pointsToAdd,
              description:
                  "${AppLocalizations.of(context)!.purchased} $displayName",
              planName: planName,
              type: "purchased",
              widgetRef: widgetRef,
              onSuccess: (msg) {
                LoadingIndicatorDialog(context).hide();
                CustomSnackBar(context).show(message: msg, isError: false);
                Navigator.pop(context); // dialog
                Navigator.pop(context); // parent
                onSuccess?.call();
              },
              onFailed: (error) {
                LoadingIndicatorDialog(context).hide();
                CustomSnackBar(context).show(message: error, isError: true);
                Navigator.pop(context);
              });
        });
  }
}

int? _parsePoints(StoreProduct sp) {
  final candidates = <String?>[
    sp.identifier,
    sp.title,
    sp.description,
  ];
  for (final s in candidates) {
    if (s == null) continue;
    final match = RegExp(r'(\d{1,4})').firstMatch(s);
    if (match != null) {
      final val = int.tryParse(match.group(1)!);
      if (val != null) return val;
    }
  }
  return null;
}
