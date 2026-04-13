import 'package:drift/drift.dart';
import '../tables/all_tables.dart';
import '../app_drift_database.dart';
import 'package:chattik/core/logging/app_logger.dart';

part 'local_chat_rooms_dao.g.dart';

@DriftAccessor(tables: [LocalChatRooms])
class LocalChatRoomsDao extends DatabaseAccessor<AppDriftDatabase>
    with _$LocalChatRoomsDaoMixin {
  LocalChatRoomsDao(super.db);

  Future<LocalChatRoom?> getChatRoomById(String chatRoomId) async {
    try {
      AppLogger.instance
          .d('[LocalChatRoomsDao] getChatRoomById - fetching: $chatRoomId');
      final result = await (select(localChatRooms)
            ..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
          .getSingleOrNull();
      AppLogger.instance
          .d('[LocalChatRoomsDao] getChatRoomById - found: ${result != null}');
      return result;
    } catch (e, s) {
      AppLogger.instance.e(
          '[LocalChatRoomsDao] getChatRoomById - error for $chatRoomId', e, s);
      rethrow;
    }
  }

  Future<List<LocalChatRoom>> getAllChatRooms() async {
    try {
      AppLogger.instance
          .d('[LocalChatRoomsDao] getAllChatRooms - fetching all chat rooms');
      final result = await select(localChatRooms).get();
      AppLogger.instance.d(
          '[LocalChatRoomsDao] getAllChatRooms - retrieved ${result.length} chat rooms');
      return result;
    } catch (e, s) {
      AppLogger.instance.e('[LocalChatRoomsDao] getAllChatRooms - error', e, s);
      rethrow;
    }
  }

  Stream<List<LocalChatRoom>> watchAllChatRooms() {
    AppLogger.instance.d(
        '[LocalChatRoomsDao] watchAllChatRooms - starting stream subscription');
    final stream = select(localChatRooms).watch();
    return stream.map((chatRooms) {
      AppLogger.instance.d(
          '[LocalChatRoomsDao] watchAllChatRooms - emitting ${chatRooms.length} chat rooms');
      return chatRooms;
    }).handleError((error) {
      AppLogger.instance
          .e('[LocalChatRoomsDao] watchAllChatRooms - stream error', error);
    });
  }

  Stream<LocalChatRoom?> watchChatRoomById(String chatRoomId) =>
      (select(localChatRooms)
            ..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
          .watchSingleOrNull();

  Future<int> insertChatRoom(LocalChatRoomsCompanion chatRoom) async {
    try {
      AppLogger.instance.d(
          '[LocalChatRoomsDao] insertChatRoom - inserting chat room: ${chatRoom.chatRoomId.value}');
      final result = await into(localChatRooms).insert(chatRoom);
      AppLogger.instance.d(
          '[LocalChatRoomsDao] insertChatRoom - success for: ${chatRoom.chatRoomId.value}');
      return result;
    } catch (e, s) {
      AppLogger.instance.e(
          '[LocalChatRoomsDao] insertChatRoom - error inserting chat room',
          e,
          s);
      rethrow;
    }
  }

  Future<bool> updateChatRoom(LocalChatRoomsCompanion chatRoom) =>
      update(localChatRooms).replace(chatRoom);

  Future<int> deleteChatRoom(String chatRoomId) => (delete(localChatRooms)
        ..where((tbl) => tbl.chatRoomId.equals(chatRoomId)))
      .go();

  Future<int> deleteAllChatRooms() => delete(localChatRooms).go();
}
