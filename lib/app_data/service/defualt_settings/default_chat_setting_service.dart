import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chattik/core/logging/app_logger.dart';
import '../../model/default_chat_room_settings_model.dart';

class DefaultChatSettingsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<DefaultChatRoomSettingsModel?> fetchDefaultChatSettings() async {
    final String defaultChatSettingsPath = 'AppData/defaultChatSettings';
    try {
      final doc = await _firestore.doc(defaultChatSettingsPath).get();

      if (doc.exists) {
        final data = doc.data()!;
        log('Fetched default chat settings: $data');
        final result = DefaultChatRoomSettingsModel.fromJson(data);
        AppLogger.instance.d(
            'Parsed default message deletion duration: ${result.chatSettings.defaultMessageDeletionDuration}');
        return result;
      } else {
        AppLogger.instance.w('Default chat settings document does not exist.');
        return null;
      }
    } catch (e) {
      AppLogger.instance.e('Error fetching default chat settings: $e');
      return null;
    }
  }
}
