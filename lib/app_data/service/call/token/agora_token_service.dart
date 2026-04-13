import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgoraTokenService {
  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;

  AgoraTokenService({FirebaseFunctions? functions, FirebaseAuth? auth})
      : _functions = functions ?? FirebaseFunctions.instance,
        _auth = auth ?? FirebaseAuth.instance;

  /// Fetch an Agora RTC token for the provided channel and uid from Cloud Functions
  Future<String> fetchToken(
      {required String channelId, required int uid}) async {
    final user = _auth.currentUser;
    final phone = user?.phoneNumber;
    if (user == null || phone == null || phone.isEmpty) {
      throw Exception('User not authenticated with a phone number');
    }

    final callable = _functions.httpsCallable('generateAgoraToken');
    final result = await callable.call(<String, dynamic>{
      'channelName': channelId,
      'uid': uid,
      'userPhoneNumber': phone,
      'expirationTimeInSeconds': 3600,
      'role': 'publisher',
    });

    final data = result.data as Map<dynamic, dynamic>;
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw Exception('Token service returned empty token');
    }
    return token;
  }
}
