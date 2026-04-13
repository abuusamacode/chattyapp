import 'package:chattik/app_data/model/user_custom_variables.dart';
import 'package:chattik/screens/drawer/manage_contacts/model/contact_user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GroupChatModel {
  final String groupId;
  final String groupName;
  final List<ContactUserModel> members;
  final GroupImageModel? groupImage; // Changed to nullable
  final GroupCoverImageModel? groupCover;
  final List<String> groupAdmins;
  final String? groupDescription;
  final String? groupCreator; // New field for group creator
  final GroupPermissionsSettings permissions;
  final GroupSharedSettings sharedSettings;
  final CustomGroupSettings customSettings;
  final Timestamp createdAt;
  final String notification;

  GroupChatModel({
    required this.groupName,
    required this.members,
    required this.groupImage,
    required this.groupAdmins,
    required this.createdAt,
    required this.groupId,
    required this.groupCover,
    required this.groupDescription,
    required this.permissions,
    required this.sharedSettings,
    required this.customSettings,
    required this.notification,
    this.groupCreator, // Add to constructor
  });

  static GroupChatModel fromJson({
    required Map<String, dynamic> groupInfo,
    required List<ContactUserModel> members,
    required Map<String, dynamic> permissions,
    required Map<String, dynamic> sharedSettings,
    required Map<String, dynamic> customSettings,
  }) {
    // Safely handle groupImage casting
    GroupImageModel? groupImage;
    if (groupInfo['groupImage'] != null) {
      try {
        final imageData = groupInfo['groupImage'];
        Map<String, dynamic> imageMap;

        if (imageData is Map<String, dynamic>) {
          imageMap = imageData;
        } else if (imageData is Map) {
          // Convert Map<Object?, Object?> to Map<String, dynamic>
          imageMap = Map<String, dynamic>.from(imageData);
        } else {
          print('Unexpected groupImage data type: ${imageData.runtimeType}');
          imageMap = {};
        }

        if (imageMap.isNotEmpty) {
          groupImage = GroupImageModel.fromJson(
            json: imageMap,
            identifier: groupInfo['groupId'] as String,
          );
        }
      } catch (e) {
        print('Error creating GroupImageModel: $e');
        groupImage = null;
      }
    }

    // Safely handle groupCover casting
    GroupCoverImageModel? groupCover;
    if (groupInfo['groupCover'] != null) {
      try {
        final coverData = groupInfo['groupCover'];
        Map<String, dynamic> coverMap;

        if (coverData is Map<String, dynamic>) {
          coverMap = coverData;
        } else if (coverData is Map) {
          // Convert Map<Object?, Object?> to Map<String, dynamic>
          coverMap = Map<String, dynamic>.from(coverData);
        } else {
          print('Unexpected groupCover data type: ${coverData.runtimeType}');
          coverMap = {};
        }

        if (coverMap.isNotEmpty) {
          groupCover = GroupCoverImageModel.fromJson(
            json: coverMap,
            identifier: groupInfo['groupId'] as String,
          );
        }
      } catch (e) {
        print('Error creating GroupCoverImageModel: $e');
        groupCover = null;
      }
    }

    return GroupChatModel(
      groupId: groupInfo['groupId'] ?? '',
      groupName: groupInfo['groupName'] ?? '',
      members: members,
      groupImage: groupImage,
      groupCover: groupCover,
      groupAdmins: List<String>.from(groupInfo['groupAdmins'] ?? []),
      groupDescription: groupInfo['groupDescription'],
      permissions: GroupPermissionsSettings.fromJson(permissions),
      sharedSettings: GroupSharedSettings.fromJson(sharedSettings),
      customSettings: CustomGroupSettings.fromJson(customSettings),
      // Parse from groupInfo if null or empty give a default value
      createdAt: Timestamp.fromDate(
          DateTime.parse(groupInfo['createdAt'] ?? '1970-01-01T00:00:00Z')),
      notification: groupInfo['notification'] ?? 'invited',
      groupCreator: groupInfo['groupCreator'], // Parse from groupInfo
    );
  }
}

class GroupPermissionsSettings {
  final String allowMessages;
  final String allowAudioCalls;
  final String allowVideoCalls;
  final String fileSharing;
  final String allowLinks;
  final String deleteSeenMessages;
  final String deleteUnSendMessages;
  final String messageDisappearing;
  final bool clearMessageOnScreenOff;
  final String sendGroupInvitation;

  GroupPermissionsSettings({
    required this.allowMessages,
    required this.allowAudioCalls,
    required this.allowVideoCalls,
    required this.fileSharing,
    required this.allowLinks,
    required this.deleteSeenMessages,
    required this.deleteUnSendMessages,
    required this.messageDisappearing,
    required this.clearMessageOnScreenOff,
    required this.sendGroupInvitation,
  });

  static GroupPermissionsSettings fromJson(Map<String, dynamic> json) {
    return GroupPermissionsSettings(
      allowMessages: json['allowMessages'] ?? 'Admin',
      allowAudioCalls: json['allowAudioCalls'] ?? 'Admin',
      allowVideoCalls: json['allowVideoCalls'] ?? 'Admin',
      fileSharing: json['fileSharing'] ?? 'Admin',
      allowLinks: json['allowLinks'] ?? 'Admin',
      deleteSeenMessages: json['deleteSeenMessages'] ?? 'never',
      deleteUnSendMessages: json['deleteUnSendMessages'] ?? 'never',
      messageDisappearing: json['messageDisappearing'] ?? 'never',
      clearMessageOnScreenOff: json['clearMessageOnScreenOff'] ?? false,
      sendGroupInvitation: json['sendGroupInvitation'] ?? 'Admin',
    );
  }
}

class GroupSharedSettings {
  final bool screenShots;
  final bool messageCopy;
  final bool messageForwarding;
  final bool messageSharing;
  final bool messageExport;
  final bool messageDeliveryStatus;
  final bool saveMediaToGallery;
  final bool clearMessageOffscreen;

  GroupSharedSettings({
    required this.screenShots,
    required this.messageCopy,
    required this.messageForwarding,
    required this.messageSharing,
    required this.messageExport,
    required this.messageDeliveryStatus,
    required this.saveMediaToGallery,
    required this.clearMessageOffscreen,
  });

  static GroupSharedSettings fromJson(Map<String, dynamic> json) {
    return GroupSharedSettings(
      screenShots: json['screenShots'] ?? true,
      messageCopy: json['messageCopy'] ?? true,
      messageForwarding: json['messageForwarding'] ?? true,
      messageSharing: json['messageSharing'] ?? true,
      messageExport: json['messageExport'] ?? true,
      messageDeliveryStatus: json['messageDeliveryStatus'] ?? true,
      saveMediaToGallery: json['saveMediaToGallery'] ?? true,
      clearMessageOffscreen: json['clearMessageOffscreen'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'screenShots': screenShots,
      'messageCopy': messageCopy,
      'messageForwarding': messageForwarding,
      'messageSharing': messageSharing,
      'messageExport': messageExport,
      'messageDeliveryStatus': messageDeliveryStatus,
      'saveMediaToGallery': saveMediaToGallery,
      'clearMessageOffscreen': clearMessageOffscreen,
    };
  }

  /// Check if a specific shared action is allowed
  bool isActionAllowed(String action) {
    switch (action) {
      case 'screenshot':
        return screenShots;
      case 'copyMessage':
        return messageCopy;
      case 'forwardMessage':
        return messageForwarding;
      case 'shareMessage':
        return messageSharing;
      case 'exportMessage':
        return messageExport;
      case 'showDeliveryStatus':
        return messageDeliveryStatus;
      case 'saveMediaToGallery':
        return saveMediaToGallery;
      default:
        return true; // Allow unknown actions by default
    }
  }

  /// Get error message for disabled action
  String getDisabledActionMessage(String action) {
    switch (action) {
      case 'screenshot':
        return "Screenshots are disabled for this group";
      case 'copyMessage':
        return "Message copying is disabled for this group";
      case 'forwardMessage':
        return "Message forwarding is disabled for this group";
      case 'shareMessage':
        return "Message sharing is disabled for this group";
      case 'exportMessage':
        return "Message export is disabled for this group";
      case 'showDeliveryStatus':
        return "Message delivery status is disabled for this group";
      case 'saveMediaToGallery':
        return "Saving media to gallery is disabled for this group";
      default:
        return "This action is disabled for this group";
    }
  }
}

class CustomGroupSettings {
  final String wallpaper;
  final int fontSize;
  final bool muteVoiceCalls;
  final bool muteVideoCalls;
  final bool muteMessages;

  CustomGroupSettings({
    required this.wallpaper,
    required this.fontSize,
    required this.muteVoiceCalls,
    required this.muteVideoCalls,
    required this.muteMessages,
  });

  static CustomGroupSettings fromJson(Map<String, dynamic> json) {
    return CustomGroupSettings(
      wallpaper: json['wallpaper'] ?? '',
      fontSize: json['fontSize'] ?? 14,
      muteVoiceCalls: json['muteVoiceCalls'] ?? false,
      muteVideoCalls: json['muteVideoCalls'] ?? false,
      muteMessages: json['muteMessages'] ?? false,
    );
  }
}
