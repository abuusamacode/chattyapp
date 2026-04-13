import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_app_settings_dao.g.dart';

@DriftAccessor(tables: [LocalAppSettingsTables])
class LocalAppSettingsDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalAppSettingsDaoMixin {
  LocalAppSettingsDao(super.db);

  Future<LocalAppSettingsTable?> getSettingsByUserId(String userId) =>
      (select(localAppSettingsTables)
            ..where((tbl) => tbl.userId.equals(userId)))
          .getSingleOrNull();

  Stream<LocalAppSettingsTable?> watchSettingsByUserId(String userId) =>
      (select(localAppSettingsTables)
            ..where((tbl) => tbl.userId.equals(userId)))
          .watchSingleOrNull();

  Future<int> insertSettings(LocalAppSettingsTablesCompanion settings) =>
      into(localAppSettingsTables).insert(settings);

  Future<bool> updateSettings(LocalAppSettingsTablesCompanion settings) =>
      update(localAppSettingsTables).replace(settings);

  Future<int> deleteSettings(String userId) => (delete(localAppSettingsTables)
        ..where((tbl) => tbl.userId.equals(userId)))
      .go();
}
