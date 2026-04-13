import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_reward_ledgers_dao.g.dart';

@DriftAccessor(tables: [LocalRewardLedgers])
class LocalRewardLedgersDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalRewardLedgersDaoMixin {
  LocalRewardLedgersDao(super.db);

  Future<List<LocalRewardLedger>> getLedgersByUser(String userId) =>
      (select(localRewardLedgers)..where((tbl) => tbl.userId.equals(userId)))
          .get();

  Stream<List<LocalRewardLedger>> watchLedgersByUser(String userId) =>
      (select(localRewardLedgers)..where((tbl) => tbl.userId.equals(userId)))
          .watch();

  Future<int> insertEntry(LocalRewardLedgersCompanion entry) =>
      into(localRewardLedgers).insert(entry);

  Future<int> deleteEntriesForUser(String userId) =>
      (delete(localRewardLedgers)..where((tbl) => tbl.userId.equals(userId)))
          .go();
}
