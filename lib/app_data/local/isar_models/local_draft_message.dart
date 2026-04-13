/// Local collection to store draft messages per chat room (individual or group)
/// Drift-compatible LocalDraftMessage (no Isar annotations)
class LocalDraftMessage {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  /// Chat room id (or group id)
  late String chatRoomId;

  /// Whether this draft belongs to a group chat
  late bool isGroup;

  /// Draft text
  late String text;

  /// Last updated timestamp
  late DateTime updatedAt;

  LocalDraftMessage({
    required this.chatRoomId,
    required this.isGroup,
    required this.text,
    required this.updatedAt,
  });

  factory LocalDraftMessage.create({
    required String chatRoomId,
    required bool isGroup,
    required String text,
  }) {
    return LocalDraftMessage(
      chatRoomId: chatRoomId,
      isGroup: isGroup,
      text: text,
      updatedAt: DateTime.now(),
    );
  }
}
