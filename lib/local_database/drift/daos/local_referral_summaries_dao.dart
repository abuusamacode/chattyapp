import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_referral_summaries_dao.g.dart';

@DriftAccessor(tables: [LocalReferralSummaries])
class LocalReferralSummariesDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalReferralSummariesDaoMixin {
  LocalReferralSummariesDao(super.db);

  Future<LocalReferralSummary?> getSummaryByUserId(String userId) =>
      (select(localReferralSummaries)
            ..where((tbl) => tbl.userId.equals(userId)))
          .getSingleOrNull();

  Stream<LocalReferralSummary?> watchSummaryByUserId(String userId) =>
      (select(localReferralSummaries)
            ..where((tbl) => tbl.userId.equals(userId)))
          .watchSingleOrNull();

  Future<int> insertSummary(LocalReferralSummariesCompanion summary) =>
      into(localReferralSummaries).insert(summary);

  Future<bool> updateSummary(LocalReferralSummariesCompanion summary) =>
      update(localReferralSummaries).replace(summary);

  Future<int> deleteSummary(String userId) => (delete(localReferralSummaries)
        ..where((tbl) => tbl.userId.equals(userId)))
      .go();
}
