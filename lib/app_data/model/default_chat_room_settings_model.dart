import 'package:chattik/app_data/model/chat_room_custom_variable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DefaultChatRoomSettingsModel {
  final ChatSettingsModel chatSettings;
  final SharedChatSettingsModel sharedChatSettings;
  final Timestamp updatedAt;
  DefaultChatRoomSettingsModel({
    required this.chatSettings,
    required this.sharedChatSettings,
    required this.updatedAt,
  });
  factory DefaultChatRoomSettingsModel.fromJson(Map<String, dynamic> json) {
    // Read defaultMessageDeletionDuration from root level
    final defaultMessageDeletionDuration =
        json['defaultMessageDeletionDuration'] as int?;

    // Parse chatSettings and inject the defaultMessageDeletionDuration
    final chatSettingsJson = json['chatSettings'] as Map<String, dynamic>;
    final chatSettings = ChatSettingsModel.fromJson({
      ...chatSettingsJson,
      'defaultMessageDeletionDuration': defaultMessageDeletionDuration,
    });

    return DefaultChatRoomSettingsModel(
      updatedAt: json['updatedAt'] as Timestamp,
      chatSettings: chatSettings,
      sharedChatSettings: SharedChatSettingsModel.fromJson(
          json['sharedChatSettings'] as Map<String, dynamic>),
    );
  }
}
