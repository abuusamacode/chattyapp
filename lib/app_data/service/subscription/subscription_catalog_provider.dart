// filepath: lib/app_data/service/subscription/subscription_catalog_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'catalog/plan_definition.dart';
import 'subscription_catalog_service.dart';

final subscriptionPlanDefinitionsStreamProvider =
    StreamProvider.autoDispose<List<SubscriptionPlanDefinition>>((ref) {
  return SubscriptionCatalogService.instance.watchPlanDefinitionsOnce();
});

final subscriptionPlanDefinitionsFutureProvider =
    FutureProvider.autoDispose<List<SubscriptionPlanDefinition>>((ref) async {
  return SubscriptionCatalogService.instance.fetchPlanDefinitions();
});

final subscriptionCatalogStreamProvider =
    StreamProvider.autoDispose<List<SubscriptionCatalogVariant>>((ref) {
  return SubscriptionCatalogService.instance.watchCatalogOnce();
});

final subscriptionCatalogFutureProvider =
    FutureProvider.autoDispose<List<SubscriptionCatalogVariant>>((ref) async {
  return SubscriptionCatalogService.instance.fetchSubscriptions();
});
