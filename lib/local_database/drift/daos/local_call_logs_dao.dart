import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_call_logs_dao.g.dart';

@DriftAccessor(tables: [LocalCallLogModels])
class LocalCallLogsDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalCallLogsDaoMixin {
  LocalCallLogsDao(super.db);

  Future<List<LocalCallLogModel>> getAllCallLogs() =>
      select(localCallLogModels).get();

  Stream<List<LocalCallLogModel>> watchAllCallLogs() =>
      select(localCallLogModels).watch();

  Future<LocalCallLogModel?> getCallLogById(String callId) =>
      (select(localCallLogModels)..where((tbl) => tbl.callId.equals(callId)))
          .getSingleOrNull();

  Future<List<LocalCallLogModel>> getCallsByUser(String userId) =>
      (select(localCallLogModels)..where((tbl) => tbl.ownerId.equals(userId)))
          .get();

  Stream<List<LocalCallLogModel>> watchCallsByUser(String userId) =>
      (select(localCallLogModels)..where((tbl) => tbl.ownerId.equals(userId)))
          .watch();

  Future<int> insertCallLog(LocalCallLogModelsCompanion log) =>
      into(localCallLogModels).insert(log);

  Future<bool> updateCallLog(LocalCallLogModelsCompanion log) =>
      update(localCallLogModels).replace(log);

  Future<int> deleteCallLog(String callId) =>
      (delete(localCallLogModels)..where((tbl) => tbl.callId.equals(callId)))
          .go();

  Future<int> deleteCallLogsByOwner(String ownerId) =>
      (delete(localCallLogModels)..where((tbl) => tbl.ownerId.equals(ownerId)))
          .go();
}
