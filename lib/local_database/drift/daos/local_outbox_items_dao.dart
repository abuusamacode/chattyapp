import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_outbox_items_dao.g.dart';

@DriftAccessor(tables: [LocalOutboxItems])
class LocalOutboxItemsDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalOutboxItemsDaoMixin {
  LocalOutboxItemsDao(super.db);

  Future<List<LocalOutboxItem>> getAllOutboxItems() =>
      select(localOutboxItems).get();

  Stream<List<LocalOutboxItem>> watchAllOutboxItems() =>
      select(localOutboxItems).watch();

  Future<List<LocalOutboxItem>> getPendingItems() async {
    final allItems = await select(localOutboxItems).get();
    // Filter items where attemptCount < maxAttempts
    return allItems
        .where((item) => item.attemptCount < item.maxAttempts)
        .toList();
  }

  Future<int> insertItem(LocalOutboxItemsCompanion item) =>
      into(localOutboxItems).insert(item);

  Future<int> updateAttemptCount(int id, int attemptCount) =>
      (update(localOutboxItems)..where((tbl) => tbl.isarId.equals(id)))
          .write(LocalOutboxItemsCompanion(attemptCount: Value(attemptCount)));

  Future<int> deleteItem(int id) =>
      (delete(localOutboxItems)..where((tbl) => tbl.isarId.equals(id))).go();

  Future<int> clearProcessedItems() async {
    // Delete items where attemptCount >= maxAttempts
    final allItems = await select(localOutboxItems).get();
    int deleted = 0;
    for (final item in allItems) {
      if (item.attemptCount >= item.maxAttempts) {
        await deleteItem(item.isarId);
        deleted++;
      }
    }
    return deleted;
  }

  Future<int> countPendingItems() async {
    final allItems = await select(localOutboxItems).get();
    return allItems
        .where((item) => item.attemptCount < item.maxAttempts)
        .length;
  }
}
