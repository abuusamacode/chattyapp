import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:chattik/app_data/service/call/monitoring/call_logger.dart';
import 'package:chattik/local_database/local_database_helper.dart';
import 'package:chattik/app_data/local/mappers/user_profile_mapper.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';

class ContactCache {
  static ContactCache? _instance;
  static ContactCache get instance => _instance ??= ContactCache._();
  ContactCache._();

  final _logger = CallLogger.instance;
  final Map<String, ContactUserModel?> _cache = {};

  /// CRITICAL FIX: Enhanced getContact to check local Drift database first,
  /// then Firebase, ensuring complete data is always available (similar to chat tiles)
  /// This prevents phone numbers from being displayed as names
  Future<ContactUserModel?> getContact(String? userId) async {
    if (userId == null || userId.isEmpty) return null;

    // Check memory cache first
    if (_cache.containsKey(userId)) {
      final cached = _cache[userId];
      // Verify cached data is complete (not using phone number as name)
      if (cached != null &&
          cached.name.name != userId &&
          cached.name.name.isNotEmpty) {
        return cached;
      }
      // If cached data is incomplete, continue to fetch fresh data
    }

    try {
      // Step 1: Try local Drift database first (offline-first approach)
      try {
        final db = LocalDatabaseHelper.database;
        final localProfile =
            await db.localUserProfileDao.getProfileById(userId);

        if (localProfile != null) {
          // Convert LocalUserProfile (Drift) to ContactUserModel
          final contact =
              toContactUserModelFromDrift(localProfile, identifier: userId);

          // Verify data is complete (not using phone number as name)
          if (contact.name.name != userId && contact.name.name.isNotEmpty) {
            _cache[userId] = contact;
            _logger.info(
                'ContactCache fetched from local DB for $userId: ${contact.name.name}');
            return contact;
          }
        }
      } catch (e) {
        _logger.warning('ContactCache local DB fetch failed for $userId: $e');
        // Continue to Firebase fallback
      }

      // Step 2: Fetch from Firebase if local data not found or incomplete
      try {
        final doc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(userId)
            .get();

        if (doc.exists && doc.data() != null) {
          final model = ContactUserModel.fromJson(
            json: doc.data()!,
            identifier: userId,
          );

          // Verify Firebase data is also complete
          if (model.name.name != userId && model.name.name.isNotEmpty) {
            _cache[userId] = model;
            _logger.info(
                'ContactCache fetched from Firebase for $userId: ${model.name.name}');
            return model;
          } else {
            // Firebase data is also incomplete, try AuthService as last resort
            _logger.warning(
                'ContactCache: Firebase data incomplete for $userId, trying AuthService');
            try {
              final completeContact =
                  await AuthService().getContactDetails(userId);
              if (completeContact.name.name != userId &&
                  completeContact.name.name.isNotEmpty) {
                _cache[userId] = completeContact;
                _logger.info(
                    'ContactCache fetched via AuthService for $userId: ${completeContact.name.name}');
                return completeContact;
              }
            } catch (e) {
              _logger.warning(
                  'ContactCache AuthService fetch failed for $userId: $e');
            }
          }
        }
      } catch (e) {
        _logger.warning('ContactCache Firebase fetch failed for $userId: $e');
      }

      // Step 3: If all else fails, cache null to prevent repeated failed lookups
      _cache[userId] = null;
      _logger.warning('ContactCache: No complete data found for $userId');
      return null;
    } catch (e) {
      _logger.warning('ContactCache fetch failed for $userId: $e');
      _cache[userId] = null;
      return null;
    }
  }

  /// Synchronous cache access
  ContactUserModel? getContactSync(String? userId) {
    if (userId == null || userId.isEmpty) return null;
    return _cache[userId];
  }

  Future<ProfileImageModel?> getProfile(String? userId) async {
    final contact = await getContact(userId);
    return contact?.profileImage;
  }

  Future<String?> getProfilePath(String? userId) async {
    final contact = await getContact(userId);
    try {
      return await contact?.profileImage?.downloadUrl;
    } catch (_) {
      return null;
    }
  }

  void put(ContactUserModel contact) {
    // Insert/refresh cache entry
    _cache[contact.phone.completePhoneNo] = contact;
  }

  void clear() => _cache.clear();
}
