import 'dart:convert';
import 'package:drift/drift.dart' show Value;
import '../../../local_database/drift/app_drift_database.dart' as drift_db;

// Drift-compatible LocalAuthUser (no Isar annotations)
class LocalAuthUser {
  int? isarId; // Changed from Id isarId = Isar.autoIncrement

  late String uid;

  String? phoneNumber;
  String? email;
  String? displayName;
  String? photoURL;

  // Provider info
  List<String> providerIds = [];

  // Tokens
  String? idToken;
  String? refreshToken;
  DateTime? tokenExpiry;

  // Timestamps
  DateTime createdAt = DateTime.now();
  DateTime updatedAt = DateTime.now();
  DateTime? lastSyncedAt;

  // For multi-account support
  bool isActive = true;

  /// Convert from Drift row to Isar model (for backward compatibility)
  static LocalAuthUser fromDriftRow(drift_db.LocalAuthUser row) {
    final user = LocalAuthUser()
      ..isarId = row.isarId
      ..uid = row.uid
      ..phoneNumber = row.phoneNumber
      ..email = row.email
      ..displayName = row.displayName
      ..photoURL = row.photoURL
      ..idToken = row.idToken
      ..refreshToken = row.refreshToken
      ..tokenExpiry = row.tokenExpiry
      ..createdAt = row.createdAt
      ..updatedAt = row.updatedAt
      ..lastSyncedAt = row.lastSyncedAt
      ..isActive = row.isActive;

    // Parse providerIds from JSON
    if (row.providerIdsJson.isNotEmpty) {
      try {
        user.providerIds = (jsonDecode(row.providerIdsJson) as List<dynamic>)
            .map((e) => e.toString())
            .toList();
      } catch (_) {
        user.providerIds = [];
      }
    } else {
      user.providerIds = [];
    }

    return user;
  }

  /// Convert to Drift companion for insert/update
  drift_db.LocalAuthUsersCompanion toDriftCompanion() {
    return drift_db.LocalAuthUsersCompanion(
      isarId: isarId != null ? Value(isarId!) : const Value.absent(),
      uid: Value(uid),
      phoneNumber:
          phoneNumber != null ? Value(phoneNumber) : const Value.absent(),
      email: email != null ? Value(email) : const Value.absent(),
      displayName:
          displayName != null ? Value(displayName) : const Value.absent(),
      photoURL: photoURL != null ? Value(photoURL) : const Value.absent(),
      providerIdsJson: Value(jsonEncode(providerIds)),
      idToken: idToken != null ? Value(idToken) : const Value.absent(),
      refreshToken:
          refreshToken != null ? Value(refreshToken) : const Value.absent(),
      tokenExpiry:
          tokenExpiry != null ? Value(tokenExpiry) : const Value.absent(),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastSyncedAt:
          lastSyncedAt != null ? Value(lastSyncedAt) : const Value.absent(),
      isActive: Value(isActive),
    );
  }
}
