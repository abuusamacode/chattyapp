// Drift-compatible LocalOutboxItem (no Isar annotations)
class LocalOutboxItem {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  late String entityType; // message/profile/settings/participant

  String? entityId; // optional logical id for dedupe

  // JSON payload string to be pushed to Firebase
  late String payloadJson;

  int attemptCount = 0;
  DateTime createdAt = DateTime.now();
  DateTime? lastAttemptAt;
  String? lastError;

  // Optional snapshot of the local entity before this outbox change was applied.
  // Used to deterministically revert local state if remote push ultimately fails.
  String? preChangeSnapshotJson;

  // Priority for processing this outbox item. Higher numbers are processed first.
  // 2 = HIGH (urgent — e.g. call events, read receipts),
  // 1 = MEDIUM (default — message sends, normal updates),
  // 0 = LOW (analytics, non-urgent work).
  // Default to 1 (MEDIUM) to preserve existing behaviour for older items.
  int priority = 1;

  // Maximum attempts before we consider this operation failed permanently
  // and perform a deterministic revert. Default is 5.
  int maxAttempts = 5;

  // Optional deadline after which we give up and revert regardless of attempts.
  DateTime? giveUpAt;
}
