import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Temporary utility class to add canFind boolean fields to all users
class ContactLookupMigrationUtils {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Updates all users in the collection to have canFind fields for email and phone
  /// Set default values for:
  /// - email.canFind: true
  /// - phone.canFind: true
  /// Returns statistics about the migration - count of successful updates and failures
  Future<Map<String, dynamic>> migrateAllUsersCanFind(
      {bool defaultValue = true}) async {
    try {
      // Get all users from the 'Users' collection
      final QuerySnapshot usersSnapshot =
          await _firestore.collection('Users').get();

      int successCount = 0;
      int failureCount = 0;
      List<String> failedUserIds = [];

      // Batch updates for better performance
      List<Future<void>> updateFutures = [];

      // For each user document
      for (var docSnapshot in usersSnapshot.docs) {
        try {
          Map<String, dynamic> userData =
              docSnapshot.data() as Map<String, dynamic>;
          String userId = docSnapshot.id;

          // Check and update email.canFind if email field exists
          if (userData.containsKey('email')) {
            Map<String, dynamic> emailData =
                Map<String, dynamic>.from(userData['email']);

            // Only add if canFind doesn't exist
            if (!emailData.containsKey('canFind')) {
              emailData['canFind'] = defaultValue;

              // Create a future for this update
              updateFutures
                  .add(_firestore.collection('Users').doc(userId).update({
                'email': emailData,
              }));
            }
          }

          // Check and update phone.canFind if phone field exists
          if (userData.containsKey('phone')) {
            Map<String, dynamic> phoneData =
                Map<String, dynamic>.from(userData['phone']);

            // Only add if canFind doesn't exist
            if (!phoneData.containsKey('canFind')) {
              phoneData['canFind'] = defaultValue;

              // Create a future for this update
              updateFutures
                  .add(_firestore.collection('Users').doc(userId).update({
                'phone': phoneData,
              }));
            }
          }

          successCount++;
        } catch (e) {
          debugPrint('Error updating user ${docSnapshot.id}: $e');
          failureCount++;
          failedUserIds.add(docSnapshot.id);
        }
      }

      // Wait for all updates to complete
      await Future.wait(updateFutures);

      return {
        'totalUsers': usersSnapshot.docs.length,
        'successCount': successCount,
        'failureCount': failureCount,
        'failedUserIds': failedUserIds,
      };
    } catch (e) {
      debugPrint('Error during migration: $e');
      return {
        'error': e.toString(),
        'totalUsers': 0,
        'successCount': 0,
        'failureCount': 0,
      };
    }
  }

  /// This method checks database to see which users are missing canFind fields
  /// Returns statistics about how many users need updating
  Future<Map<String, dynamic>> checkUsersNeedingCanFindUpdate() async {
    try {
      final QuerySnapshot usersSnapshot =
          await _firestore.collection('Users').get();

      int totalUsers = usersSnapshot.docs.length;
      int missingEmailCanFind = 0;
      int missingPhoneCanFind = 0;
      List<String> usersNeedingUpdate = [];

      for (var docSnapshot in usersSnapshot.docs) {
        Map<String, dynamic> userData =
            docSnapshot.data() as Map<String, dynamic>;
        String userId = docSnapshot.id;
        bool needsUpdate = false;

        // Check email field
        if (userData.containsKey('email')) {
          Map<String, dynamic> emailData =
              Map<String, dynamic>.from(userData['email']);
          if (!emailData.containsKey('canFind')) {
            missingEmailCanFind++;
            needsUpdate = true;
          }
        }

        // Check phone field
        if (userData.containsKey('phone')) {
          Map<String, dynamic> phoneData =
              Map<String, dynamic>.from(userData['phone']);
          if (!phoneData.containsKey('canFind')) {
            missingPhoneCanFind++;
            needsUpdate = true;
          }
        }

        if (needsUpdate) {
          usersNeedingUpdate.add(userId);
        }
      }

      return {
        'totalUsers': totalUsers,
        'missingEmailCanFind': missingEmailCanFind,
        'missingPhoneCanFind': missingPhoneCanFind,
        'usersNeedingUpdate': usersNeedingUpdate.length,
        'userIds': usersNeedingUpdate,
      };
    } catch (e) {
      debugPrint('Error checking users: $e');
      return {
        'error': e.toString(),
        'totalUsers': 0,
        'missingEmailCanFind': 0,
        'missingPhoneCanFind': 0,
        'usersNeedingUpdate': 0,
      };
    }
  }
}
