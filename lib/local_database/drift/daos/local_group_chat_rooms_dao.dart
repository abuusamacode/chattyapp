import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';
import 'package:chattik/core/logging/app_logger.dart';

part 'local_group_chat_rooms_dao.g.dart';

@DriftAccessor(tables: [LocalGroupChatRooms])
class LocalGroupChatRoomsDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalGroupChatRoomsDaoMixin {
  LocalGroupChatRoomsDao(super.db);

  Future<LocalGroupChatRoom?> getGroupById(String groupId) =>
      (select(localGroupChatRooms)..where((tbl) => tbl.groupId.equals(groupId)))
          .getSingleOrNull();

  Future<List<LocalGroupChatRoom>> getAllGroups() async {
    try {
      AppLogger.instance
          .d('[LocalGroupChatRoomsDao] getAllGroups - fetching all');
      final result = await select(localGroupChatRooms).get();
      AppLogger.instance.d(
          '[LocalGroupChatRoomsDao] getAllGroups - retrieved ${result.length} groups');
      return result;
    } catch (e, s) {
      AppLogger.instance
          .e('[LocalGroupChatRoomsDao] getAllGroups - error', e, s);
      rethrow;
    }
  }

  Stream<List<LocalGroupChatRoom>> watchAllGroups() {
    AppLogger.instance.d(
        '[LocalGroupChatRoomsDao] watchAllGroups - starting stream subscription');
    final stream = select(localGroupChatRooms).watch();
    return stream.map((groups) {
      AppLogger.instance.d(
          '[LocalGroupChatRoomsDao] watchAllGroups - emitting ${groups.length} groups');
      return groups;
    }).handleError((error) {
      AppLogger.instance
          .e('[LocalGroupChatRoomsDao] watchAllGroups - stream error', error);
    });
  }

  Stream<LocalGroupChatRoom?> watchGroupById(String groupId) =>
      (select(localGroupChatRooms)..where((tbl) => tbl.groupId.equals(groupId)))
          .watchSingleOrNull();

  Future<int> insertGroup(LocalGroupChatRoomsCompanion group) async {
    try {
      AppLogger.instance.d(
          '[LocalGroupChatRoomsDao] insertGroup - inserting group: ${group.groupId.value}');
      final result = await into(localGroupChatRooms).insert(group);
      AppLogger.instance.d(
          '[LocalGroupChatRoomsDao] insertGroup - success for: ${group.groupId.value}');
      return result;
    } catch (e, s) {
      AppLogger.instance
          .e('[LocalGroupChatRoomsDao] insertGroup - error', e, s);
      rethrow;
    }
  }

  Future<bool> updateGroup(LocalGroupChatRoomsCompanion group) =>
      update(localGroupChatRooms).replace(group);

  Future<int> deleteGroup(String groupId) =>
      (delete(localGroupChatRooms)..where((tbl) => tbl.groupId.equals(groupId)))
          .go();

  Future<int> deleteAllGroups() => delete(localGroupChatRooms).go();

  Future<int> pinGroup(String groupId) =>
      (update(localGroupChatRooms)..where((tbl) => tbl.groupId.equals(groupId)))
          .write(const LocalGroupChatRoomsCompanion(isPinned: Value(true)));

  Future<int> unpinGroup(String groupId) =>
      (update(localGroupChatRooms)..where((tbl) => tbl.groupId.equals(groupId)))
          .write(const LocalGroupChatRoomsCompanion(isPinned: Value(false)));

  Future<int> muteGroup(String groupId) =>
      (update(localGroupChatRooms)..where((tbl) => tbl.groupId.equals(groupId)))
          .write(const LocalGroupChatRoomsCompanion(isMuted: Value(true)));

  Future<int> unmuteGroup(String groupId) =>
      (update(localGroupChatRooms)..where((tbl) => tbl.groupId.equals(groupId)))
          .write(const LocalGroupChatRoomsCompanion(isMuted: Value(false)));
}
