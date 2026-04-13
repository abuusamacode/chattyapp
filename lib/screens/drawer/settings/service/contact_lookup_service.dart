import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ContactLookupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // Update email canFind setting
  Future<void> updateEmailCanFind({required bool canFind}) async {
    final String? uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return;

    try {
      // Get the current email document
      DocumentSnapshot userDoc =
          await _firestore.collection('Users').doc(uid).get();

      if (!userDoc.exists) return;

      Map<String, dynamic> emailData = (userDoc.data()
          as Map<String, dynamic>)['email'] as Map<String, dynamic>;

      // Update only the canFind field
      await _firestore.collection('Users').doc(uid).update({
        'email': {
          ...emailData,
          'canFind': canFind,
        }
      });
    } catch (e) {
      print('Error updating email canFind: $e');
      rethrow;
    }
  }

  // Update phone canFind setting
  Future<void> updatePhoneCanFind({required bool canFind}) async {
    final String? uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return;

    try {
      // Get the current phone document
      DocumentSnapshot userDoc =
          await _firestore.collection('Users').doc(uid).get();

      if (!userDoc.exists) return;

      Map<String, dynamic> phoneData = (userDoc.data()
          as Map<String, dynamic>)['phone'] as Map<String, dynamic>;

      // Update only the canFind field
      await _firestore.collection('Users').doc(uid).update({
        'phone': {
          ...phoneData,
          'canFind': canFind,
        }
      });
    } catch (e) {
      print('Error updating phone canFind: $e');
      rethrow;
    }
  }

  // Update contact request permission setting
  Future<void> updateContactRequestPermission({required ContactRequestPermission permission}) async {
    final String? uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return;

    try {
      await _firestore.collection('Users').doc(uid).update({
        'contactRequestPermission': contactRequestPermissionToString(permission),
      });
    } catch (e) {
      print('Error updating contact request permission: $e');
      rethrow;
    }
  }

  // Stream for email canFind setting
  Stream<bool> emailCanFindStream() {
    final String? uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return Stream.value(true);

    return _firestore
        .collection('Users')
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return true;
      final data = snapshot.data();
      if (data == null || !data.containsKey('email')) return true;

      final emailData = data['email'] as Map<String, dynamic>;
      return emailData['canFind'] as bool;
    });
  }

  // Stream for phone canFind setting
  Stream<bool> phoneCanFindStream() {
    final String? uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return Stream.value(true);

    return _firestore
        .collection('Users')
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return true;
      final data = snapshot.data();
      if (data == null || !data.containsKey('phone')) return true;

      final phoneData = data['phone'] as Map<String, dynamic>;
      return phoneData['canFind'] as bool;
    });
  }

  // Stream for contact request permission setting
  Stream<ContactRequestPermission> contactRequestPermissionStream() {
    final String? uid = _authService.getCurrentUser()?.uid;
    if (uid == null) return Stream.value(ContactRequestPermission.all);

    return _firestore
        .collection('Users')
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return ContactRequestPermission.all;
      final data = snapshot.data();
      if (data == null || !data.containsKey('contactRequestPermission')) {
        return ContactRequestPermission.all;
      }

      return contactRequestPermissionFromString(data['contactRequestPermission'] as String);
    });
  }
}
