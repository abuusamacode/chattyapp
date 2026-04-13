// Drift-compatible LocalAppSettings (no Isar annotations)
class LocalAppSettings {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  late String userId;

  // Notifications
  bool notificationsEnabled = true;
  bool messagePreviews = true;
  bool callNotifications = true;

  // Privacy
  bool showLastSeen = true;
  bool showProfilePhoto = true;
  bool showStatus = true;

  // Chat defaults
  double chatFontSize = 14.0;
  String wallpaper = '';

  // Versioning & sync
  int version = 0;
  DateTime updatedAt = DateTime.now();
  DateTime? lastSyncedAt;
}
