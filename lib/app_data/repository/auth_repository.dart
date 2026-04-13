import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../local/isar_models/local_auth_user.dart';
import '../../local_database/local_database_helper.dart';
import '../../local_database/drift/app_drift_database.dart' as drift_db;

/// AuthRepository: Offline-first auth cache with Firebase as remote source
class AuthRepository {
  final FirebaseAuth _auth;
  final drift_db.AppDriftDatabase _db;

  AuthRepository({
    FirebaseAuth? auth,
    drift_db.AppDriftDatabase? db,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? LocalDatabaseHelper.database;

  /// Check if device appears to be online. Fail-open to true on error to avoid UI blocks.
  Future<bool> isOnline() async {
    try {
      // connectivity_plus ^6.x returns a List<ConnectivityResult>
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  /// Initialize: attempt to bind Firebase currentUser; if offline or null, load cached active user
  Future<LocalAuthUser?> initialize() async {
    final user = _auth.currentUser;
    if (user != null) {
      return await _cacheFromFirebaseUser(user);
    }
    // Offline fallback: return last active cached user
    final driftRow = await _db.localAuthUsersDao.getActiveAuthUser();
    if (driftRow == null) return null;
    return LocalAuthUser.fromDriftRow(driftRow);
  }

  /// Cache Firebase user and tokens to Isar
  Future<LocalAuthUser> _cacheFromFirebaseUser(User user) async {
    IdTokenResult? idTokenResult;
    String? idToken;
    try {
      idTokenResult = await user.getIdTokenResult(true);
    } catch (_) {
      idTokenResult = null;
    }
    try {
      idToken = await user.getIdToken();
    } catch (_) {
      idToken = null;
    }

    final cached = LocalAuthUser()
      ..uid = user.uid
      ..phoneNumber = user.phoneNumber
      ..email = user.email
      ..displayName = user.displayName
      ..photoURL = user.photoURL
      ..providerIds = user.providerData.map((e) => e.providerId).toList()
      ..idToken = idToken
      ..refreshToken = user.refreshToken
      ..tokenExpiry = idTokenResult?.expirationTime
      ..updatedAt = DateTime.now()
      ..lastSyncedAt = DateTime.now()
      ..isActive = true;

    // Mark existing users as inactive, then insert/update the new one
    final activeUsers = await _db.localAuthUsersDao.getActiveAuthUsers();
    for (final user in activeUsers) {
      if (user.uid != cached.uid) {
        final inactiveUser = LocalAuthUser.fromDriftRow(user)..isActive = false;
        await _db.localAuthUsersDao
            .updateAuthUser(inactiveUser.toDriftCompanion());
      }
    }

    // Insert or update the current user
    final existing = await _db.localAuthUsersDao.getAuthUserByUid(cached.uid);
    if (existing != null) {
      await _db.localAuthUsersDao.updateAuthUser(cached.toDriftCompanion());
    } else {
      await _db.localAuthUsersDao.insertAuthUser(cached.toDriftCompanion());
    }
    return cached;
  }

  /// Sign in with already obtained credential; caches user
  Future<LocalAuthUser> onSignedIn(UserCredential credential) async {
    final user = credential.user!;
    return _cacheFromFirebaseUser(user);
  }

  /// For UI: whether a sign-in attempt should proceed. If offline, the caller can
  /// simply disable the action and avoid showing a noisy "check internet" toast.
  Future<bool> canAttemptSignIn() async {
    return await isOnline();
  }

  /// Refresh tokens/profile when online and update cache
  Future<LocalAuthUser?> refreshIfOnline() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    // Optionally fetch profile document and update local profile repository in caller
    return _cacheFromFirebaseUser(user);
  }

  /// Sign out: keep cache for offline start, but mark as inactive
  Future<void> signOutLocalOnly() async {
    final activeUsers = await _db.localAuthUsersDao.getActiveAuthUsers();
    for (final user in activeUsers) {
      final inactiveUser = LocalAuthUser.fromDriftRow(user)..isActive = false;
      await _db.localAuthUsersDao
          .updateAuthUser(inactiveUser.toDriftCompanion());
    }
  }

  /// Attempt remote Firebase signOut if online with timeout, but always ensure a
  /// local sign-out so the user can exit the session while offline.
  Future<void> signOutGracefully(
      {Duration timeout = const Duration(seconds: 5)}) async {
    final online = await isOnline();
    if (online) {
      try {
        // Use centralized AuthService to ensure RTDB client shutdown
        await AuthService().signOut();
      } catch (_) {
        // Ignore remote failures; proceed to local sign-out
      }
    }
    await signOutLocalOnly();
  }
}
