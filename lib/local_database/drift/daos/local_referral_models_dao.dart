import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_referral_models_dao.g.dart';

@DriftAccessor(tables: [LocalReferralModels])
class LocalReferralModelsDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalReferralModelsDaoMixin {
  LocalReferralModelsDao(super.db);

  Future<LocalReferralModel?> getReferralById(String referralId) =>
      (select(localReferralModels)
            ..where((tbl) => tbl.referralId.equals(referralId)))
          .getSingleOrNull();

  Future<List<LocalReferralModel>> getReferralsByInviter(String inviterId) =>
      (select(localReferralModels)
            ..where((tbl) => tbl.inviterId.equals(inviterId)))
          .get();

  Future<int> insertReferral(LocalReferralModelsCompanion referral) =>
      into(localReferralModels).insert(referral);

  Future<bool> updateReferral(LocalReferralModelsCompanion referral) =>
      update(localReferralModels).replace(referral);

  Future<int> deleteReferral(String referralId) => (delete(localReferralModels)
        ..where((tbl) => tbl.referralId.equals(referralId)))
      .go();
}
