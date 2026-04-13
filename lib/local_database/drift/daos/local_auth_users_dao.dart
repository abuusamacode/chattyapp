import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';

part 'local_auth_users_dao.g.dart';

@DriftAccessor(tables: [LocalAuthUsers])
class LocalAuthUsersDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalAuthUsersDaoMixin {
  LocalAuthUsersDao(super.db);

  Future<LocalAuthUser?> getAuthUserByUid(String uid) =>
      (select(localAuthUsers)..where((tbl) => tbl.uid.equals(uid)))
          .getSingleOrNull();

  Future<int> insertAuthUser(LocalAuthUsersCompanion user) =>
      into(localAuthUsers).insert(user);

  Future<bool> updateAuthUser(LocalAuthUsersCompanion user) =>
      update(localAuthUsers).replace(user);

  Future<int> deleteAuthUser(String uid) =>
      (delete(localAuthUsers)..where((tbl) => tbl.uid.equals(uid))).go();

  Future<LocalAuthUser?> getActiveAuthUser() => (select(localAuthUsers)
        ..where((tbl) => tbl.isActive.equals(true))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .getSingleOrNull();

  Future<List<LocalAuthUser>> getActiveAuthUsers() => (select(localAuthUsers)
        ..where((tbl) => tbl.isActive.equals(true))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .get();
}
