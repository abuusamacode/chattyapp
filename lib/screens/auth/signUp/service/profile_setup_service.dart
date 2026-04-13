import 'dart:io';
import 'package:chattik/app_data/service/encryption/strings_encryption_service.dart';
import 'package:chattik/screens/auth/service/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'dart:typed_data';
import '../../../../app_data/service/encryption/media_encryption_service.dart';

class ProfileSetupService {
  final auth = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<bool> _isEmailTaken(String email, String currentUserPhone) async {
    final users = await _firestore.collection('Users').get();
    for (final doc in users.docs) {
      if (doc.id == currentUserPhone) continue;
      final data = doc.data();
      if (data.containsKey('email')) {
        final emailData = data['email'];
        if (emailData is Map && emailData['email'] != null) {
          final decrypted = StringEncryptionService.decryptData(
            encryptedData: emailData['email'],
            identifier: doc.id,
          );
          if (decrypted.toLowerCase() == email.toLowerCase()) {
            return true;
          }
        }
      }
    }
    return false;
  }

  Stream<bool> isEmailTakenStream(String email, String currentUserPhone) {
    return _firestore.collection('Users').snapshots().map((snapshot) {
      for (final doc in snapshot.docs) {
        if (doc.id == currentUserPhone) continue;
        final data = doc.data();
        if (data.containsKey('email')) {
          final emailData = data['email'];
          if (emailData is Map && emailData['email'] != null) {
            final decrypted = StringEncryptionService.decryptData(
              encryptedData: emailData['email'],
              identifier: doc.id,
            );
            if (decrypted.toLowerCase() == email.toLowerCase()) {
              print("Email already in use: $email");
              return true;
            }
          }
        }
      }
      return false;
    });
  }

  Future<void> saveUserProfile({
    required String emailPrivacy,
    required String phonePrivacy,
    required Map<String, dynamic> address,
    required Map<String, dynamic> dob,
    required Map<String, dynamic> gender,
    required Map<String, dynamic> bio,
    required File? profileImage,
    String profilePrivacy = "Public",
    Map<String, dynamic>? name,
    Map<String, dynamic>? email,
    required Function() onSuccess,
    required Function(String error) onFailed,
  }) async {
    try {
      final user = auth.getCurrentUser();
      if (user == null) {
        onFailed("No user is currently logged in.");
        return;
      }

      // Check if we're updating the email
      if (email != null) {
        final newEmail = email["email"] as String;
        if (newEmail.isNotEmpty) {
          final taken = await _isEmailTaken(newEmail, user.phoneNumber!);
          if (taken) {
            onFailed("Email already in use by another account.");
            return;
          }
        }
      }

      Map<String, dynamic>? photoData;
      if (profileImage != null) {
        photoData = await _uploadProfileImage(profileImage);
      }

      final data = {
        if (address['address'].isNotEmpty)
          "address": {
            "address": StringEncryptionService.encryptData(
                data: address['address'], identifier: user.phoneNumber!),
            "privacy": address['privacy']
          },
        "dob": {
          "dob": StringEncryptionService.encryptData(
              data: dob['dob'], identifier: user.phoneNumber!),
          "privacy": dob['privacy']
        },
        "gender": {
          "gender": StringEncryptionService.encryptData(
              data: gender['gender'], identifier: user.phoneNumber!),
          "privacy": gender['privacy']
        },
        if (bio["bio"].isNotEmpty)
          "bio": {
            "bio": StringEncryptionService.encryptData(
                data: bio['bio'], identifier: user.phoneNumber!),
            "privacy": bio['privacy']
          },
        // Always update profile image privacy. If a new image is uploaded, include url & iv.
        if (photoData != null)
          "profileImage": {
            "url": photoData['url'],
            "iv": photoData['iv'],
            "privacy": profilePrivacy,
          }
        else
          "profileImage": {
            // Only update privacy while preserving existing url/iv via Firestore merge
            "privacy": profilePrivacy,
          },
        if (name?["name"] != null)
          "name": {
            "name": StringEncryptionService.encryptData(
                data: name!["name"], identifier: user.phoneNumber!),
            "privacy": name['privacy']
          },
        "email": email != null
            ? {
                "email": StringEncryptionService.encryptData(
                    data: email["email"], identifier: user.phoneNumber!),
                "privacy": email["privacy"],
                "isVerified": email["isVerified"],
                "canFind": email["canFind"],
              }
            : {"privacy": emailPrivacy},
        "phone": {"privacy": phonePrivacy},
      };

      await _firestore
          .collection('Users')
          .doc(user.uid)
          .set(data, SetOptions(merge: true));

      onSuccess();
    } catch (e) {
      onFailed(e.toString());
    }
  }

  Future<Map<String, String>> _uploadProfileImage(File file) async {
    final user = auth.getCurrentUser();
    final bytes = await file.readAsBytes();

    final encryptedResult = MediaEncryptionService.encryptMedia(
      mediaBytes: bytes,
      identifier: user!.phoneNumber!,
    );

    final ref = _storage.ref().child('user_profiles/${user.uid}.jpg');
    await ref.putData(
      Uint8List.fromList(encryptedResult['encryptedBytes']),
      SettableMetadata(contentType: 'application/octet-stream'),
    );

    final url = await ref.getDownloadURL();

    return {
      'url': url,
      'iv': encryptedResult['iv'],
    };
  }

  Future<bool> isEmailTaken(String email, String currentUserPhone) async {
    return await _isEmailTaken(email, currentUserPhone);
  }
}
