/// Local collection to track starred messages for offline-first access
/// Drift-compatible LocalStarredMessage (no Isar annotations)
class LocalStarredMessage {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  /// User ID who starred the message
  late String userId;

  /// Chat room or group ID
  late String chatRoomId;

  /// Message ID
  late String messageId;

  /// Whether this is a group message
  late bool isGroup;

  /// When the message was starred (timestamp in milliseconds)
  late int starredAt;

  /// Composite key for uniqueness: userId:chatRoomId:messageId
  late String compositeKey;

  LocalStarredMessage({
    required this.userId,
    required this.chatRoomId,
    required this.messageId,
    required this.isGroup,
    required this.starredAt,
  }) {
    compositeKey = '$userId:$chatRoomId:$messageId';
  }

  /// Create from Firebase data
  factory LocalStarredMessage.fromFirebase({
    required String userId,
    required Map<String, dynamic> data,
  }) {
    return LocalStarredMessage(
      userId: userId,
      chatRoomId: data['chatRoomId'] as String,
      messageId: data['messageId'] as String,
      isGroup: data['isGroup'] as bool,
      starredAt: data['starredAt'] as int,
    );
  }

  /// Convert to Firebase format
  Map<String, dynamic> toFirebase() {
    return {
      'chatRoomId': chatRoomId,
      'messageId': messageId,
      'isGroup': isGroup,
      'starredAt': starredAt,
    };
  }
}
