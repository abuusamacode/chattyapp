import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_subscription_plans_dao.g.dart';

@DriftAccessor(tables: [LocalSubscriptionPlans])
class LocalSubscriptionPlansDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalSubscriptionPlansDaoMixin {
  LocalSubscriptionPlansDao(super.db);

  Future<LocalSubscriptionPlan?> getPlanById(String planId) =>
      (select(localSubscriptionPlans)
            ..where((tbl) => tbl.planId.equals(planId)))
          .getSingleOrNull();

  Future<List<LocalSubscriptionPlan>> getAllPlans() =>
      select(localSubscriptionPlans).get();

  Stream<List<LocalSubscriptionPlan>> watchAllPlans() =>
      select(localSubscriptionPlans).watch();

  Future<int> insertPlan(LocalSubscriptionPlansCompanion plan) =>
      into(localSubscriptionPlans).insert(plan);

  Future<bool> updatePlan(LocalSubscriptionPlansCompanion plan) =>
      update(localSubscriptionPlans).replace(plan);

  Future<int> deletePlan(String planId) => (delete(localSubscriptionPlans)
        ..where((tbl) => tbl.planId.equals(planId)))
      .go();
}
