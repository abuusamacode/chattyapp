// Drift-compatible LocalChatParticipant (no Isar annotations)
class LocalChatParticipant {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  late String chatRoomId;
  late String userId;

  String role = 'member'; // admin/owner/member
  bool muted = false;
  String? customNickname;

  DateTime joinedAt = DateTime.now();
  DateTime updatedAt = DateTime.now();
  DateTime? lastSyncedAt;
}
